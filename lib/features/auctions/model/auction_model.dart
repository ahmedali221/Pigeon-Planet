import 'auction_entry_deposit_model.dart';
import 'auction_event_model.dart';
import 'auction_item_model.dart';
import 'seller_term_model.dart';

class AuctionModel {
  final int id;
  final String title;
  final String description;
  final String auctionType;
  final String auctionTypeDisplay;
  final String status;
  final String statusDisplay;
  final String sellerNickname;
  final DateTime startTime;
  final DateTime endTime;
  final int? timeRemaining;
  final bool isActive;
  final bool isEnded;
  final double minBidIncrement;
  final double currentPrice;
  final String currency;
  final int itemCount;
  final List<AuctionItemModel> items;
  final bool isOwner;
  final String? thumbnailUrl;
  final String? tags;
  final bool depositRequired;
  final int? paymentDeadlineDays;
  final bool autoExtendEnabled;
  final int? autoExtendMinutes;
  final int? owner;
  final int? sellerId;
  final bool isVisible;
  final List<AuctionEventModel> events;
  final bool isConditional;
  final String conditions;
  final Map<String, String> paymentMethods;
  final String? depositDeadline;
  final List<SellerTermModel> sellerTerms;
  final DateTime? created;
  final int biddersCount;

  /// Pre-bid entry-deposit gate — independent from [isConditional] (which is
  /// the post-win deposit). If true, a customer must have an approved
  /// [myEntryDeposit] before they can place any bid on this auction.
  final bool requiresEntryDeposit;
  final double? entryDepositAmount;
  final Map<String, String> entryDepositPaymentMethods;
  final DateTime? entryDepositDeadline;

  /// The requesting customer's own entry-deposit submission, if any.
  final AuctionEntryDepositModel? myEntryDeposit;

  /// Owner-only: pending entry-deposit requests awaiting review.
  final int? entryDepositPendingCount;

  const AuctionModel({
    required this.id,
    required this.title,
    required this.description,
    required this.auctionType,
    required this.auctionTypeDisplay,
    required this.status,
    this.statusDisplay = '',
    required this.sellerNickname,
    required this.startTime,
    required this.endTime,
    this.timeRemaining,
    required this.isActive,
    required this.isEnded,
    required this.minBidIncrement,
    this.currentPrice = 0.0,
    this.currency = 'EGP',
    this.itemCount = 0,
    this.items = const [],
    this.isOwner = false,
    this.thumbnailUrl,
    this.tags,
    this.depositRequired = false,
    this.paymentDeadlineDays,
    this.autoExtendEnabled = false,
    this.autoExtendMinutes,
    this.owner,
    this.sellerId,
    this.isVisible = true,
    this.events = const [],
    this.isConditional = false,
    this.conditions = '',
    this.paymentMethods = const {},
    this.depositDeadline,
    this.sellerTerms = const [],
    this.created,
    this.biddersCount = 0,
    this.requiresEntryDeposit = false,
    this.entryDepositAmount,
    this.entryDepositPaymentMethods = const {},
    this.entryDepositDeadline,
    this.myEntryDeposit,
    this.entryDepositPendingCount,
  });

  factory AuctionModel.fromJson(Map<String, dynamic> json) {
    final now = DateTime.now();
    final endTime = DateTime.parse(json['end_time'] as String);
    final status = json['status'] as String? ?? '';
    final isActive = json['is_active'] as bool? ??
        (status == 'active' && endTime.isAfter(now));
    final isEnded = json['is_ended'] as bool? ??
        (status == 'ended' || endTime.isBefore(now));

    final items = (json['items'] as List<dynamic>? ?? [])
        .map((i) => AuctionItemModel.fromJson(i as Map<String, dynamic>))
        .toList();
    final events = (json['events'] as List<dynamic>? ?? [])
        .map((e) => AuctionEventModel.fromJson(e as Map<String, dynamic>))
        .toList();
    final sellerTerms = (json['seller_terms'] as List<dynamic>? ?? [])
        .map((t) => SellerTermModel.fromJson(t as Map<String, dynamic>))
        .toList();

    final rawMethods = json['payment_methods'];
    final Map<String, String> paymentMethods = rawMethods is Map
        ? Map<String, String>.from(
            rawMethods.map((k, v) => MapEntry(k.toString(), v.toString())))
        : {};
    final rawEntryDepositMethods = json['entry_deposit_payment_methods'];
    final Map<String, String> entryDepositPaymentMethods =
        rawEntryDepositMethods is Map
            ? Map<String, String>.from(rawEntryDepositMethods
                .map((k, v) => MapEntry(k.toString(), v.toString())))
            : {};
    final ownerId = _readId(json['owner']);

    return AuctionModel(
      id: json['id'] as int,
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      auctionType: json['auction_type'] as String? ?? '',
      auctionTypeDisplay: json['auction_type_display'] as String? ?? '',
      status: status,
      statusDisplay: json['status_display'] as String? ?? '',
      sellerNickname: json['seller_nickname'] as String? ?? '',
      startTime: DateTime.parse(json['start_time'] as String),
      endTime: endTime,
      timeRemaining: json['time_remaining'] as int?,
      isActive: isActive,
      isEnded: isEnded,
      minBidIncrement:
          double.parse((json['min_bid_increment'] ?? '1.00').toString()),
      currentPrice: double.tryParse(json['current_price']?.toString() ?? '') ??
          (items.isNotEmpty ? items.first.currentPrice : 0.0),
      currency: json['currency'] as String? ??
          (items.isNotEmpty ? items.first.currency : 'EGP'),
      itemCount: json['item_count'] as int? ?? 0,
      items: items,
      isOwner: json['is_owner'] as bool? ?? false,
      thumbnailUrl: json['thumbnail_url'] as String?,
      tags: json['tags'] as String?,
      depositRequired: json['deposit_required'] as bool? ?? false,
      paymentDeadlineDays: json['payment_deadline_days'] as int?,
      autoExtendEnabled: json['auto_extend_enabled'] as bool? ?? false,
      autoExtendMinutes: json['auto_extend_minutes'] as int?,
      owner: ownerId,
      sellerId: _readId(json['seller_id']) ??
          _readId(json['seller']) ??
          _readId(json['seller_profile']) ??
          _readId(json['seller_profile_id']) ??
          _readSellerPackageOwnerId(json['seller_package']) ??
          ownerId,
      isVisible: json['is_visible'] as bool? ?? true,
      events: events,
      isConditional: json['is_conditional'] as bool? ?? false,
      conditions: json['conditions'] as String? ?? '',
      paymentMethods: paymentMethods,
      depositDeadline: json['deposit_deadline'] as String?,
      sellerTerms: sellerTerms,
      created: json['created'] != null
          ? DateTime.tryParse(json['created'] as String)
          : null,
      biddersCount: json['bidders_count'] as int? ?? 0,
      requiresEntryDeposit: json['requires_entry_deposit'] as bool? ?? false,
      entryDepositAmount: json['entry_deposit_amount'] != null
          ? double.tryParse(json['entry_deposit_amount'].toString())
          : null,
      entryDepositPaymentMethods: entryDepositPaymentMethods,
      entryDepositDeadline: json['entry_deposit_deadline'] != null
          ? DateTime.tryParse(json['entry_deposit_deadline'].toString())
          : null,
      myEntryDeposit: json['my_entry_deposit'] != null
          ? AuctionEntryDepositModel.fromJson(
              json['my_entry_deposit'] as Map<String, dynamic>)
          : null,
      entryDepositPendingCount:
          (json['entry_deposit_pending_count'] as num?)?.toInt(),
    );
  }

  static int? _readId(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    if (value is Map<String, dynamic>) {
      return _readId(value['id']) ?? _readId(value['pk']);
    }
    return null;
  }

  static int? _readSellerPackageOwnerId(dynamic value) {
    if (value is! Map<String, dynamic>) return null;
    return _readId(value['owner_id']) ??
        _readId(value['owner']) ??
        _readId(value['seller_id']);
  }
}
