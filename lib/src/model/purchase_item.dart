class PurchaseItem {
  final String productId;

  final String title;

  final String description;

  final String price;

  final String currency;

  final bool available;

  const PurchaseItem({
    required this.productId,

    required this.title,

    required this.description,

    required this.price,

    required this.currency,

    required this.available,
  });
}
