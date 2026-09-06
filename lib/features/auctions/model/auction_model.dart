import 'auction_event_model.dart';
import 'auction_item_model.dart';
import 'auction_raffle_win_model.dart';
import 'seller_term_model.dart';

class AuctionModel {
  final int id;
  final String title;
  final String description;
  final String auctionType;
  final String auctionTypeDisplay;

  /// المزاد الصامت: 'open' (default) or 'silent'.
  final String biddingMode;
  final String status;
  final String statusDisplay;
  final String sellerNickname;
  final DateTime startTime;
  final DateTime endTime;
  final int? timeRemaining;
  final bool isActive;
  final bool isEnded;
  final double minBidIncrement;
  /// Null means the aggregate price is hidden for an active silent auction.
  final double? currentPrice;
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

  /// خصوصية الغرف (Room Privacy): 'public' or 'followers_only'.
  final String visibility;
  final List<AuctionEventModel> events;
  final bool isConditional;
  final String conditions;
  final Map<String, String> paymentMethods;
  final String? depositDeadline;
  final List<SellerTermModel> sellerTerms;
  final DateTime? created;
  /// Null means bidder count is intentionally hidden by the API.
  final int? biddersCount;

  /// Admin Target (spec §3.4 مستهدف الإدارة) — manager-configured, public.
  final double? targetAmount;
  final String? targetPrizeType; // '' | 'badge' | 'discount' | 'amount'
  final DateTime? targetReachedAt;

  /// السحب الإلكتروني بعد المزاد (spec §3.5) — opt-in, locked after creation.
  final bool raffleEnabled;
  final String
  rafflePrizeType; // '' | 'free_shipping' | 'discount_next_auction'
  final AuctionRaffleWinModel? raffleWin;

  const AuctionModel({
    required this.id,
    required this.title,
    required this.description,
    required this.auctionType,
    required this.auctionTypeDisplay,
    this.biddingMode = 'open',
    required this.status,
    this.statusDisplay = '',
    required this.sellerNickname,
    required this.startTime,
    required this.endTime,
    this.timeRemaining,
    required this.isActive,
    required this.isEnded,
    required this.minBidIncrement,
    this.currentPrice,
    required this.currency,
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
    this.visibility = 'public',
    this.events = const [],
    this.isConditional = false,
    this.conditions = '',
    this.paymentMethods = const {},
    this.depositDeadline,
    this.sellerTerms = const [],
    this.created,
    this.biddersCount,
    this.targetAmount,
    this.targetPrizeType,
    this.targetReachedAt,
    this.raffleEnabled = false,
    this.rafflePrizeType = '',
    this.raffleWin,
  });

  factory AuctionModel.fromJson(Map<String, dynamic> json) {
    final now = DateTime.now();
    final endTime = DateTime.parse(json['end_time'] as String);
    final status = json['status'] as String? ?? '';
    final isActive =
        json['is_active'] as bool? ??
        (status == 'active' && endTime.isAfter(now));
    final isEnded =
        json['is_ended'] as bool? ??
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
            rawMethods.map((k, v) => MapEntry(k.toString(), v.toString())),
          )
        : {};
    final ownerId = _readId(json['owner']);

    return AuctionModel(
      id: json['id'] as int,
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      auctionType: json['auction_type'] as String? ?? '',
      auctionTypeDisplay: json['auction_type_display'] as String? ?? '',
      biddingMode: json['bidding_mode'] as String? ?? 'open',
      status: status,
      statusDisplay: json['status_display'] as String? ?? '',
      sellerNickname: json['seller_nickname'] as String? ?? '',
      startTime: DateTime.parse(json['start_time'] as String),
      endTime: endTime,
      timeRemaining: json['time_remaining'] as int?,
      isActive: isActive,
      isEnded: isEnded,
      minBidIncrement: double.parse(
        (json['min_bid_increment'] ?? '1.00').toString(),
      ),
      currentPrice: json['current_price'] == null
          ? null
          : double.tryParse(json['current_price'].toString()),
      currency: json['currency'] as String,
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
      sellerId:
          _readId(json['seller_id']) ??
          _readId(json['seller']) ??
          _readId(json['seller_profile']) ??
          _readId(json['seller_profile_id']) ??
          _readSellerPackageOwnerId(json['seller_package']) ??
          ownerId,
      isVisible: json['is_visible'] as bool? ?? true,
      visibility: json['visibility'] as String? ?? 'public',
      events: events,
      isConditional: json['is_conditional'] as bool? ?? false,
      conditions: json['conditions'] as String? ?? '',
      paymentMethods: paymentMethods,
      depositDeadline: json['deposit_deadline'] as String?,
      sellerTerms: sellerTerms,
      created: json['created'] != null
          ? DateTime.tryParse(json['created'] as String)
          : null,
      biddersCount: (json['bidders_count'] as num?)?.toInt(),
      targetAmount: json['target_amount'] != null
          ? double.tryParse(json['target_amount'].toString())
          : null,
      targetPrizeType: json['target_prize_type'] as String?,
      targetReachedAt: json['target_reached_at'] != null
          ? DateTime.tryParse(json['target_reached_at'].toString())
          : null,
      raffleEnabled: json['raffle_enabled'] as bool? ?? false,
      rafflePrizeType: json['raffle_prize_type'] as String? ?? '',
      raffleWin: json['raffle_win'] != null
          ? AuctionRaffleWinModel.fromJson(
              json['raffle_win'] as Map<String, dynamic>,
            )
          : null,
    );
  }

  bool get isSilent => biddingMode == 'silent';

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
