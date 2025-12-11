// lib/src/screens/vendor_orders_screen.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class VendorOrdersScreen extends StatelessWidget {
  const VendorOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      return Scaffold(
  appBar: AppBar(title: const Text('Vendor Orders')),
  body: const Center(child: Text('Not signed in')),
);
    }

    final ordersRef = FirebaseFirestore.instance
        .collection('orders')
        .where('vendorId', isEqualTo: uid)
        .orderBy('createdAt', descending: true);

    return Scaffold(
      appBar: AppBar(title: const Text('Vendor Orders')),
      body: StreamBuilder<QuerySnapshot>(
        stream: ordersRef.snapshots(),
        builder: (context, snap) {
          if (snap.hasError) return Center(child: Text('Error: ${snap.error}'));
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final docs = snap.data!.docs;
          if (docs.isEmpty) return const Center(child: Text('No orders yet'));
          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, i) {
              final doc = docs[i];
              final data = doc.data()! as Map<String, dynamic>;
              final status = (data['status'] as String?) ?? 'pending';
              final total = (data['totalPrice'] as num?)?.toDouble() ?? 0.0;
              final items = (data['items'] as List<dynamic>?) ?? [];

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: ExpansionTile(
                  title: Text('Order ${data['orderId'] ?? doc.id} — RM ${total.toStringAsFixed(2)}'),
                  subtitle: Text('Status: $status'),
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        children: [
                          // list order items
                          ...items.map((it) {
                            final map = Map<String, dynamic>.from(it as Map);
                            return ListTile(
                              title: Text(map['title'] ?? ''),
                              subtitle: Text('Qty: ${map['qty']}, RM ${map['price']}'),
                            );
                          }),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              DropdownButton<String>(
                                value: status,
                                items: const [
                                  DropdownMenuItem(value: 'pending', child: Text('pending')),
                                  DropdownMenuItem(value: 'accepted', child: Text('accepted')),
                                  DropdownMenuItem(value: 'shipped', child: Text('shipped')),
                                  DropdownMenuItem(value: 'completed', child: Text('completed')),
                                  DropdownMenuItem(value: 'cancelled', child: Text('cancelled')),
                                ],
                                onChanged: (v) async {
  if (v == null) return;

  // capture messenger BEFORE awaiting
  final messenger = ScaffoldMessenger.of(context);

  try {
    await FirebaseFirestore.instance
        .collection('orders')
        .doc(doc.id)
        .update({'status': v});

    messenger.showSnackBar(
      SnackBar(content: Text('Status updated to $v')),
    );
  } catch (e) {
    messenger.showSnackBar(
      SnackBar(content: Text('Failed to update status: $e')),
    );
  }
},

                              ),
                              const SizedBox(width: 8),
                            ],
                          )
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
