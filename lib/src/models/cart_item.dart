// lib/src/models/cart_item.dart
class CartItem {
  final String listingId;
  final String vendorId;
  final String title;
  final double price;
  int qty;

  CartItem({
    required this.listingId,
    required this.vendorId,
    required this.title,
    required this.price,
    required this.qty,
  });

  double get subtotal => price * qty;

  Map<String, dynamic> toMap() => {
        'listingId': listingId,
        'vendorId': vendorId,
        'title': title,
        'price': price,
        'qty': qty,
      };
}
