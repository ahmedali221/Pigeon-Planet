import 'package:dartz/dartz.dart';

import '../../../core/error/failures.dart';
import 'datasources/ratings_remote_datasource.dart';

abstract class RatingsRepository {
  Future<Either<Failure, RatingPageResult>> getAssetRatings(
    int assetId, {
    int page = 1,
  });
  Future<Either<Failure, void>> createAssetRating({
    required int assetId,
    required int stars,
    String? commentText,
  });
  Future<Either<Failure, RatingPageResult>> getSellerRatings(
    int sellerId, {
    int page = 1,
  });
  Future<Either<Failure, void>> createSellerRating({
    required int sellerId,
    required int stars,
    String? commentText,
  });
  Future<Either<Failure, RatingPageResult>> getSellerProductRatings(
    int sellerId, {
    int page = 1,
  });
  Future<Either<Failure, CommentPageResult>> getSellerProductComments(
    int sellerId, {
    int page = 1,
  });
  Future<Either<Failure, CommentPageResult>> getAssetComments(
    int assetId, {
    int page = 1,
  });
  Future<Either<Failure, void>> createAssetComment({
    required int assetId,
    required String text,
  });
  Future<Either<Failure, void>> deleteAssetComment(int commentId);
  Future<Either<Failure, CommentPageResult>> getSellerComments(
    int sellerId, {
    int page = 1,
  });
  Future<Either<Failure, void>> createSellerComment({
    required int sellerId,
    required String text,
  });
  Future<Either<Failure, void>> deleteSellerComment(int commentId);
  Future<Either<Failure, RatingPageResult>> getCustomerRatings(
    int customerId, {
    int page = 1,
  });
  Future<Either<Failure, void>> createCustomerRating({
    required int customerId,
    required int stars,
    String? commentText,
  });
  Future<Either<Failure, CommentPageResult>> getCustomerComments(
    int customerId, {
    int page = 1,
  });
  Future<Either<Failure, void>> createCustomerComment({
    required int customerId,
    required String text,
  });
}
