class SellerProductPayload {
  final String category;
  final String title;
  final String description;
  final String price;
  final int count;
  final bool isMarketListed;
  final List<String> imageUrls;
  final int? sellerPackageId;
  final Map<String, String> paymentMethods;

  const SellerProductPayload({
    required this.category,
    required this.title,
    required this.description,
    required this.price,
    required this.count,
    this.isMarketListed = true,
    this.imageUrls = const [],
    this.sellerPackageId,
    this.paymentMethods = const {},
  });

  Map<String, dynamic> toJson() => {
        'title': title,
        'description': description,
        'price': price,
        'count': count,
        'is_market_listed': isMarketListed,
        'payment_methods': paymentMethods,
        if (sellerPackageId != null) 'seller_package_id': sellerPackageId,
        if (imageUrls.isNotEmpty)
          'media': imageUrls.asMap().entries
              .map((e) => {
                    'media_url': e.value,
                    'media_type': 'image',
                    'is_primary': e.key == 0,
                    'order': e.key,
                  })
              .toList(),
      };
}

class SellerProductUpdatePayload {
  final String? title;
  final String? description;
  final String? price;
  final int? count;
  final bool? isMarketListed;
  final String? status;
  final List<String>? imageUrls;
  final Map<String, String>? paymentMethods;

  const SellerProductUpdatePayload({
    this.title,
    this.description,
    this.price,
    this.count,
    this.isMarketListed,
    this.status,
    this.imageUrls,
    this.paymentMethods,
  });

  Map<String, dynamic> toJson() => {
        if (title != null) 'title': title,
        if (description != null) 'description': description,
        if (price != null) 'price': price,
        if (count != null) 'count': count,
        if (isMarketListed != null) 'is_market_listed': isMarketListed,
        if (status != null) 'status': status,
        if (paymentMethods != null) 'payment_methods': paymentMethods,
        if (imageUrls != null)
          'media': imageUrls!.asMap().entries
              .map((e) => {
                    'media_url': e.value,
                    'media_type': 'image',
                    'is_primary': e.key == 0,
                    'order': e.key,
                  })
              .toList(),
      };
}
