class ClockImageModel {
  final int id;
  final String url;
  final int order;

  const ClockImageModel({required this.id, required this.url, required this.order});

  factory ClockImageModel.fromJson(Map<String, dynamic> json) => ClockImageModel(
        id: json['id'] as int,
        url: json['url'] as String,
        order: json['order'] as int? ?? 0,
      );
}

class ClockAgentModel {
  final int id;
  final String name;
  final String? imageUrl;
  final String phoneNumber;
  final String whatsappNumber;
  final String email;
  final String country;
  final String clubName;
  final String governorate;

  const ClockAgentModel({
    required this.id,
    required this.name,
    this.imageUrl,
    required this.phoneNumber,
    required this.whatsappNumber,
    required this.email,
    required this.country,
    required this.clubName,
    required this.governorate,
  });

  factory ClockAgentModel.fromJson(Map<String, dynamic> json) => ClockAgentModel(
        id: json['id'] as int,
        name: json['name'] as String,
        imageUrl: json['image_url'] as String?,
        phoneNumber: json['phone_number'] as String,
        whatsappNumber: json['whatsapp_number'] as String? ?? '',
        email: json['email'] as String? ?? '',
        country: json['country'] as String? ?? '',
        clubName: json['club_name'] as String? ?? '',
        governorate: json['governorate'] as String,
      );
}

class ClockPaymentMethodModel {
  final int id;
  final String methodType; // instapay | wallet_cash | bank_account
  final String details;
  final int order;

  const ClockPaymentMethodModel({
    required this.id,
    required this.methodType,
    required this.details,
    required this.order,
  });

  factory ClockPaymentMethodModel.fromJson(Map<String, dynamic> json) =>
      ClockPaymentMethodModel(
        id: json['id'] as int,
        methodType: json['method_type'] as String? ?? '',
        details: json['details'] as String? ?? '',
        order: json['order'] as int? ?? 0,
      );
}

class ElectronicClockModel {
  final int id;
  final String name;
  final String brand;
  final String description;
  final double price;
  final List<ClockImageModel> images;
  final double rating;
  final int reviewCount;
  final bool inStock;
  final List<String> features;
  final String status;
  final String? videoUrl;
  final List<ClockPaymentMethodModel> paymentMethods;
  final int stockQuantity;

  const ElectronicClockModel({
    required this.id,
    required this.name,
    required this.brand,
    required this.description,
    required this.price,
    required this.images,
    required this.rating,
    required this.reviewCount,
    required this.inStock,
    required this.features,
    required this.status,
    this.videoUrl,
    this.paymentMethods = const [],
    this.stockQuantity = 0,
  });

  String? get firstImageUrl => images.isNotEmpty ? images.first.url : null;

  factory ElectronicClockModel.fromJson(Map<String, dynamic> json) {
    final rawImages = json['images'] as List<dynamic>? ?? [];
    final rawFeatures = json['features'] as List<dynamic>? ?? [];
    final rawPaymentMethods = json['payment_methods'] as List<dynamic>? ?? [];

    return ElectronicClockModel(
      id: json['id'] as int,
      name: json['name'] as String,
      brand: json['brand'] as String,
      description: json['description'] as String? ?? '',
      price: double.parse((json['price'] ?? '0').toString()),
      images: rawImages
          .map((e) => ClockImageModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      rating: double.parse((json['rating'] ?? '0').toString()),
      reviewCount: json['review_count'] as int? ?? 0,
      inStock: json['in_stock'] as bool? ?? false,
      features: rawFeatures
          .map((e) => e is Map ? (e['text'] as String? ?? '') : e.toString())
          .where((s) => s.isNotEmpty)
          .toList(),
      status: json['status'] as String? ?? 'available',
      videoUrl: json['video_url'] as String?,
      paymentMethods: rawPaymentMethods
          .map((e) =>
              ClockPaymentMethodModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      stockQuantity: json['stock_quantity'] as int? ?? 0,
    );
  }
}

// ── Order models ──────────────────────────────────────────────────────────────

class ClockPaymentRequestModel {
  final int id;
  final String paymentProof;
  final String note;
  final String status; // pending | approved | rejected
  final String adminNote;
  final DateTime createdAt;
  final ClockPaymentMethodModel? paymentMethod;

  const ClockPaymentRequestModel({
    required this.id,
    required this.paymentProof,
    required this.note,
    required this.status,
    required this.adminNote,
    required this.createdAt,
    this.paymentMethod,
  });

  factory ClockPaymentRequestModel.fromJson(Map<String, dynamic> json) =>
      ClockPaymentRequestModel(
        id: json['id'] as int,
        paymentProof: json['payment_proof'] as String,
        note: json['note'] as String? ?? '',
        status: json['status'] as String,
        adminNote: json['admin_note'] as String? ?? '',
        createdAt: DateTime.parse(json['created_at'] as String),
        paymentMethod: json['payment_method'] != null &&
                json['payment_method'] is Map
            ? ClockPaymentMethodModel.fromJson(
                json['payment_method'] as Map<String, dynamic>)
            : null,
      );
}

class ClockOrderModel {
  final int id;
  final int clockId;
  final String clockName;
  final String? clockFirstImageUrl;
  final int quantity;
  final double unitPrice;
  final double totalPrice;
  final String status; // pending | awaiting_payment | completed | cancelled
  final String buyerNote;
  final ClockPaymentRequestModel? paymentRequest;
  final DateTime createdAt;
  final List<ClockPaymentMethodModel> clockPaymentMethods;

  const ClockOrderModel({
    required this.id,
    required this.clockId,
    required this.clockName,
    this.clockFirstImageUrl,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
    required this.status,
    required this.buyerNote,
    this.paymentRequest,
    required this.createdAt,
    this.clockPaymentMethods = const [],
  });

  bool get isPending => status == 'pending';
  bool get isAwaitingPayment => status == 'awaiting_payment';
  bool get isCompleted => status == 'completed';
  bool get isCancelled => status == 'cancelled';

  factory ClockOrderModel.fromJson(Map<String, dynamic> json) {
    final clockJson = json['clock'] as Map<String, dynamic>? ?? {};
    final rawImages = clockJson['images'] as List<dynamic>? ?? [];
    final firstImageUrl = rawImages.isNotEmpty
        ? (rawImages.first as Map<String, dynamic>)['url'] as String?
        : null;
    final rawClockPaymentMethods =
        clockJson['payment_methods'] as List<dynamic>? ?? [];

    return ClockOrderModel(
      id: json['id'] as int,
      clockId: clockJson['id'] as int? ?? 0,
      clockName: clockJson['name'] as String? ?? '',
      clockFirstImageUrl: firstImageUrl,
      quantity: json['quantity'] as int? ?? 1,
      unitPrice: double.parse((json['unit_price'] ?? '0').toString()),
      totalPrice: double.parse((json['total_price'] ?? '0').toString()),
      status: json['status'] as String? ?? 'pending',
      buyerNote: json['buyer_note'] as String? ?? '',
      paymentRequest: json['payment_request'] != null && json['payment_request'] is Map
          ? ClockPaymentRequestModel.fromJson(
              json['payment_request'] as Map<String, dynamic>)
          : null,
      createdAt: DateTime.parse(json['created_at'] as String),
      clockPaymentMethods: rawClockPaymentMethods
          .map((e) =>
              ClockPaymentMethodModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
