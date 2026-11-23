part of 'ratings_bloc.dart';

abstract class RatingsEvent extends Equatable {
  const RatingsEvent();
  @override
  List<Object?> get props => [];
}

class AssetRatingsLoadRequested extends RatingsEvent {
  final int assetId;
  const AssetRatingsLoadRequested(this.assetId);
  @override
  List<Object?> get props => [assetId];
}

class SellerRatingsLoadRequested extends RatingsEvent {
  final int sellerId;
  const SellerRatingsLoadRequested(this.sellerId);
  @override
  List<Object?> get props => [sellerId];
}

/// Ratings left on any of [sellerId]'s products (read-only seller view).
class SellerProductRatingsLoadRequested extends RatingsEvent {
  final int sellerId;
  const SellerProductRatingsLoadRequested(this.sellerId);
  @override
  List<Object?> get props => [sellerId];
}

class SellerProductRatingsLoadMoreRequested extends RatingsEvent {
  final int sellerId;
  const SellerProductRatingsLoadMoreRequested(this.sellerId);
  @override
  List<Object?> get props => [sellerId];
}

class AssetRatingsLoadMoreRequested extends RatingsEvent {
  final int assetId;
  const AssetRatingsLoadMoreRequested(this.assetId);
  @override
  List<Object?> get props => [assetId];
}

class SellerRatingsLoadMoreRequested extends RatingsEvent {
  final int sellerId;
  const SellerRatingsLoadMoreRequested(this.sellerId);
  @override
  List<Object?> get props => [sellerId];
}

class AssetRatingSubmitted extends RatingsEvent {
  final int assetId;
  final int stars;
  final String? commentText;
  const AssetRatingSubmitted({required this.assetId, required this.stars, this.commentText});
  @override
  List<Object?> get props => [assetId, stars, commentText];
}

class SellerRatingSubmitted extends RatingsEvent {
  final int sellerId;
  final int stars;
  final String? commentText;
  const SellerRatingSubmitted({required this.sellerId, required this.stars, this.commentText});
  @override
  List<Object?> get props => [sellerId, stars, commentText];
}

class AssetCommentSubmitted extends RatingsEvent {
  final int assetId;
  final String text;
  const AssetCommentSubmitted({required this.assetId, required this.text});
  @override
  List<Object?> get props => [assetId, text];
}

class SellerCommentSubmitted extends RatingsEvent {
  final int sellerId;
  final String text;
  const SellerCommentSubmitted({required this.sellerId, required this.text});
  @override
  List<Object?> get props => [sellerId, text];
}

class CustomerRatingsLoadRequested extends RatingsEvent {
  final int customerId;
  const CustomerRatingsLoadRequested(this.customerId);
  @override
  List<Object?> get props => [customerId];
}

class CustomerRatingsLoadMoreRequested extends RatingsEvent {
  final int customerId;
  const CustomerRatingsLoadMoreRequested(this.customerId);
  @override
  List<Object?> get props => [customerId];
}

class CustomerRatingSubmitted extends RatingsEvent {
  final int customerId;
  final int stars;
  final String? commentText;
  const CustomerRatingSubmitted({
    required this.customerId,
    required this.stars,
    this.commentText,
  });
  @override
  List<Object?> get props => [customerId, stars, commentText];
}

class CustomerCommentSubmitted extends RatingsEvent {
  final int customerId;
  final String text;
  const CustomerCommentSubmitted({required this.customerId, required this.text});
  @override
  List<Object?> get props => [customerId, text];
}

/// Deletes the caller's own comment — the backend only accepts this when
/// the requesting profile is the comment's owner (CUSTOMER_COMMENT deletion
/// isn't offered here since customers can't own one: only sellers rate
/// customers).
class AssetCommentDeleteRequested extends RatingsEvent {
  final int commentId;
  const AssetCommentDeleteRequested(this.commentId);
  @override
  List<Object?> get props => [commentId];
}

class SellerCommentDeleteRequested extends RatingsEvent {
  final int commentId;
  const SellerCommentDeleteRequested(this.commentId);
  @override
  List<Object?> get props => [commentId];
}
