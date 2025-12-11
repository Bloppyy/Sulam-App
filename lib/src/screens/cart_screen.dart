// lib/src/screens/cart_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  bool _checkingOut = false;

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Cart')),
      body: Column(
        children: [
          Expanded(
            child: cart.items.isEmpty
                ? const Center(child: Text('Your cart is empty'))
                : ListView.builder(
                    itemCount: cart.items.length,
                    itemBuilder: (context, i) {
                      final item = cart.items[i];
                      return ListTile(
                        title: Text(item.title),
                        subtitle: Text('RM ${item.price.toStringAsFixed(2)} x ${item.qty} = RM ${item.subtotal.toStringAsFixed(2)}'),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete),
                          onPressed: () => cart.removeItem(item.listingId),
                        ),
                      );
                    },
                  ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  const Text('Total:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  Text('RM ${cart.total.toStringAsFixed(2)}', style: const TextStyle(fontSize: 18)),
                ]),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: cart.items.isEmpty || _checkingOut
                      ? null
                      : () async {
                          // Capture the things we need from the BuildContext BEFORE any await.
                          final messenger = ScaffoldMessenger.of(context);
                          final navigator = Navigator.of(context);

                          setState(() => _checkingOut = true);

                          // Perform checkout (async)
                          final orderId = await cart.checkout();

                          // After the awaited work, ensure widget is still mounted.
                          if (!mounted) return;

                          setState(() => _checkingOut = false);

                          if (orderId != null) {
                            messenger.showSnackBar(SnackBar(content: Text('Order placed: $orderId')));
                            navigator.pop();
                          } else {
                            messenger.showSnackBar(const SnackBar(content: Text('Checkout failed')));
                          }
                        },
                  child: _checkingOut
                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Text('Checkout'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
