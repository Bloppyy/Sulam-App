// lib/src/screens/listings_screen.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'add_listing_dialog.dart';
import 'package:intl/intl.dart';
import '../services/auth_service.dart';
import 'product_detail.dart';
import 'cart_screen.dart';
import 'vendor_orders_screen.dart';
import 'order_history.dart';

class ListingsScreen extends StatelessWidget {
  const ListingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final listingsRef = FirebaseFirestore.instance.collection('listings').orderBy('lastUpdated', descending: true);

    return Scaffold(
      appBar: AppBar(
  title: const Text("Pineapple Market"),
  actions: [
    IconButton(
      icon: const Icon(Icons.shopping_cart),
      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CartScreen())),
    ),
    // show vendor orders button only for vendors
    FutureBuilder<String?>(
      future: AuthService.getCurrentUserRole(),
      builder: (context, snapRole) {
        final role = snapRole.data;
        if (snapRole.connectionState != ConnectionState.done) {
          return const SizedBox.shrink();
        }
        return Row(
          children: [
            if (role == 'vendor')
              IconButton(
                icon: const Icon(Icons.receipt_long),
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const VendorOrdersScreen())),
              ),
              IconButton(
  icon: const Icon(Icons.history),
  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const OrderHistoryScreen())),
),

            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () async {
                await AuthService.signOut();
              },
            ),
          ],
        );
      },
    ),
  ],
  
),

      body: StreamBuilder<QuerySnapshot>(
        stream: listingsRef.snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return Center(child: Text('Error: ${snapshot.error}'));
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final docs = snapshot.data!.docs;
          if (docs.isEmpty) return const Center(child: Text('No listings yet'));
          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final doc = docs[index];
              final data = doc.data()! as Map<String, dynamic>;
              final vendor = data['vendorName'] ?? 'Unknown';
              final price = data['pricePerKg']?.toString() ?? '-';
              final stock = data['stockKg']?.toString() ?? '-';
              final updated = data['lastUpdated'] != null
                  ? DateFormat.yMd().add_jm().format((data['lastUpdated'] as Timestamp).toDate())
                  : '—';
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: ListTile(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProductDetail(listingId: doc.id))),
                  title: Text('$vendor — RM $price / kg'),
                  subtitle: Text('Stock: $stock kg\nUpdated: $updated'),
                  isThreeLine: true,
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FutureBuilder<String?>(
        future: AuthService.getCurrentUserRole(),
        builder: (context, snap) {
          final role = snap.data;
          if (snap.connectionState != ConnectionState.done) return const SizedBox.shrink();
          if (role == 'vendor') {
            return FloatingActionButton(
              child: const Icon(Icons.add),
              onPressed: () => showDialog(context: context, builder: (_) => const AddListingDialog()),
            );
          } else {
            return const SizedBox.shrink();
          }
        },
      ),
    );
  }
}
