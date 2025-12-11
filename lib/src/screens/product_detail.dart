// lib/src/screens/product_detail.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../models/cart_item.dart';

class ProductDetail extends StatelessWidget {
  final String listingId;
  const ProductDetail({super.key, required this.listingId});

  @override
  Widget build(BuildContext context) {
    final ref = FirebaseFirestore.instance.collection('listings').doc(listingId);

    return Scaffold(
      appBar: AppBar(title: const Text('Product')),
      body: FutureBuilder<DocumentSnapshot>(
        future: ref.get(),
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) return const Center(child: CircularProgressIndicator());
          if (!snap.hasData || !snap.data!.exists) return const Center(child: Text('Not found'));
          final data = snap.data!.data()! as Map<String, dynamic>;
          final title = data['title'] ?? data['vendorName'] ?? 'Pineapple';
          final price = (data['pricePerKg'] as num?)?.toDouble() ?? 0;
          final stock = (data['stockKg'] as num?)?.toDouble() ?? 0;
          final desc = data['description'] ?? '';
          final vendorId = (data['vendorId'] as String?) ?? '';

          return Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                Container(
                  height: 180,
                  color: Colors.grey[200],
                  child: const Center(child: Icon(Icons.local_grocery_store, size: 80)),
                ),
                const SizedBox(height: 8),
                Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Text('RM ${price.toStringAsFixed(2)} / kg', style: const TextStyle(fontSize: 16)),
                const SizedBox(height: 6),
                Text('Stock: ${stock.toString()} kg'),
                const SizedBox(height: 12),
                Expanded(child: SingleChildScrollView(child: Text(desc))),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: stock <= 0
                            ? null
                            : () {
                                final item = CartItem(
                                  listingId: listingId,
                                  vendorId: vendorId,
                                  title: title,
                                  price: price,
                                  qty: 1,
                                );
                                Provider.of<CartProvider>(context, listen: false).addItem(item);
                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Added to cart')));
                              },
                        child: const Text('Add to cart'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
