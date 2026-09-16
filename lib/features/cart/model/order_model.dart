import 'package:equatable/equatable.dart';

import '../../../core/currency/currency_amount.dart';
import 'order_item_model.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';

class OrderModel extends Equatable {
  final int id;
  final String status;
  final double totalPrice;
  final String? totalAmount;
  final List<CurrencyAmount> totalByCurrency;
  final int? customerId;
  final String? customerName;
  final String? customerUsername;
  final String? customerPhone;
  final List<int> sellersInvolved;
  final List<OrderItemModel> items;
  // item_count from list endpoint (OrderListSerializer has no items[])
  final int? itemCount;
  // True when any item needs the buyer's action: pay (approved) or confirm
  // receipt of a bird (ready_handoff). Computed server-side since the list
  // endpoint doesn't return items[].
  final bool needsCustomerAction;
  final DateTime? created;
  final DateTime? modified;

  const OrderModel({
    required this.id,
    required this.status,
    required this.totalPrice,
    this.totalAmount,
    required this.totalByCurrency,
    this.customerId,
    this.customerName,
    this.customerUsername,
    this.customerPhone,
    required this.sellersInvolved,
    required this.items,
    this.itemCount,
    this.needsCustomerAction = false,
    this.created,
    this.modified,
  });

  // Use itemCount (list endpoint) if items[] wasn't returned
  int get displayItemCount => itemCount ?? items.length;

  factory OrderModel.fromJson(Map<String, dynamic> json) => OrderModel(
        id: json['id'] as int,
        status: json['status'] as String? ?? 'pending',
        totalPrice:
            double.tryParse(json['total_price']?.toString() ?? '') ?? 0.0,
        totalAmount: json['total_amount'] as String?,
        totalByCurrency: CurrencyAmount.listFromJson(json['total_by_currency']),
        customerId: json['customer_id'] as int?,
        customerName: json['customer_name'] as String?,
        customerUsername: json['customer_username'] as String?,
        customerPhone: json['customer_phone'] as String?,
        sellersInvolved: (json['sellers_involved'] as List<dynamic>? ?? [])
            .map((e) => e as int)
            .toList(),
        items: (json['items'] as List<dynamic>? ?? [])
            .map((e) => OrderItemModel.fromJson(e as Map<String, dynamic>))
            .toList(),
        itemCount: json['item_count'] as int?,
        needsCustomerAction: json['needs_customer_action'] as bool? ?? false,
        created: DateTime.tryParse(json['created'] as String? ?? ''),
        modified: DateTime.tryParse(json['modified'] as String? ?? ''),
      );

  String get statusLabel {
    switch (status) {
      case 'pending':
        return localizedText(ar: 'قيد الانتظار', en: 'On hold');
      case 'processing':
        return localizedText(ar: 'جارٍ التنفيذ', en: 'Implementation underway');
      case 'completed':
        return localizedText(ar: 'مكتمل', en: 'complete');
      case 'cancelled':
        return localizedText(ar: 'ملغى', en: 'Canceled');
      case 'partial_rejected':
        return localizedText(ar: 'مقبول جزئياً', en: 'Partially acceptable');
      default:
        return status;
    }
  }

  @override
  List<Object?> get props =>
      [
        id,
        status,
        totalPrice,
        totalAmount,
        totalByCurrency,
        customerId,
        customerName,
        customerUsername,
        customerPhone,
        sellersInvolved,
        items,
        itemCount,
        needsCustomerAction,
        created,
        modified,
      ];
}
