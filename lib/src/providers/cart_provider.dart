// lib/src/providers/cart_provider.dart
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../models/cart_item.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CartProvider extends ChangeNotifier {
  final Map<String, CartItem> _items = {};

  List<CartItem> get items => _items.values.toList();
  double get total => _items.values.fold(0.0, (s, i) => s + i.subtotal);

  void addItem(CartItem item) {
    final key = item.listingId;
    if (_items.containsKey(key)) {
      _items[key]!.qty += item.qty;
    } else {
      _items[key] = item;
    }
    notifyListeners();
  }

  void removeItem(String listingId) {
    _items.remove(listingId);
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }

  void updateQty(String listingId, int qty) {
    if (_items.containsKey(listingId)) {
      _items[listingId]!.qty = qty;
      notifyListeners();
    }
  }

  /// Checkout: create one order per vendor.
  /// Uses Firestore transactions to ensure stock cannot go negative.
  /// Returns list of created orderIds or null on failure.
  Future<List<String>?> checkout() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return null;
    if (_items.isEmpty) return null;

    // Group items by vendorId
    final Map<String, List<CartItem>> byVendor = {};
    for (final item in items) {
      byVendor.putIfAbsent(item.vendorId, () => []).add(item);
    }

    final firestore = FirebaseFirestore.instance;
    final createdOrderIds = <String>[];

    try {
      // For each vendor, run a transaction that:
      // 1) reads all listing docs involved
      // 2) verifies stock >= requested qty
      // 3) updates each listing stock
      // 4) creates an order doc
      for (final entry in byVendor.entries) {
        final vendorId = entry.key;
        final vendorItems = entry.value;

        final orderRef = firestore.collection('orders').doc();

        // transaction
        await firestore.runTransaction((tx) async {
          // read and verify stock for each listing
          final Map<String, DocumentSnapshot> listingSnapshots = {};
          for (final item in vendorItems) {
            final listingRef = firestore.collection('listings').doc(item.listingId);
            final snap = await tx.get(listingRef);
            if (!snap.exists) {
              throw Exception('Listing ${item.listingId} no longer exists');
            }
            listingSnapshots[item.listingId] = snap;
          }

          // validate stocks
          for (final item in vendorItems) {
            final snap = listingSnapshots[item.listingId]!;
            final data = snap.data() as Map<String, dynamic>? ?? {};
            final stockVal = (data['stockKg'] as num?)?.toDouble() ?? 0.0;
            if (stockVal < item.qty) {
              throw Exception('Insufficient stock for ${item.listingId} (requested ${item.qty}, available $stockVal)');
            }
          }

          // perform updates
          final itemsList = vendorItems.map((i) => i.toMap()).toList();
          final totalPrice = vendorItems.fold(0.0, (s, i) => s + i.subtotal);

          // set order doc
          tx.set(orderRef, {
            'orderId': orderRef.id,
            'buyerId': user.uid,
            'vendorId': vendorId,
            'items': itemsList,
            'totalPrice': totalPrice,
            'status': 'pending',
            'createdAt': FieldValue.serverTimestamp(),
          });

          // decrement stock
          for (final item in vendorItems) {
            final listingRef = firestore.collection('listings').doc(item.listingId);
            final snap = listingSnapshots[item.listingId]!;
            final data = snap.data() as Map<String, dynamic>? ?? {};
            final stockVal = (data['stockKg'] as num?)?.toDouble() ?? 0.0;
            final newStock = stockVal - item.qty;
            tx.update(listingRef, {
              'stockKg': newStock,
              'lastUpdated': FieldValue.serverTimestamp(),
            });
          }
        });

        // If we reach here, transaction succeeded for this vendor
        createdOrderIds.add(orderRef.id);
      }

      // Clear cart after all vendor transactions succeed
      clear();
      return createdOrderIds;
    } catch (e, st) {
      debugPrint('Checkout failed: $e\n$st');
      return null;
    }
  }
}
