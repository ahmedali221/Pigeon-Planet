import 'package:dartz/dartz.dart';
import '../../../core/error/exceptions.dart';
import '../../../core/error/failures.dart';
import 'datasources/seller_products_datasource.dart';
import 'seller_product_model.dart';
import 'seller_product_payload.dart';
import 'seller_products_repository.dart';

class SellerProductsRepositoryImpl implements SellerProductsRepository {
  final SellerProductsDataSource _dataSource;

  SellerProductsRepositoryImpl(this._dataSource);

  // Deliberately not cached: this repository is a lazy singleton (DI), so a
  // cached profile id would silently keep pointing at whichever room was
  // active when it was first resolved — even after the user switches to a
  // different room via the room switcher. Always resolving fresh keeps "my
  // products" scoped to whichever room is active *right now*.
  Future<Either<Failure, int>> _getProfileId() =>
      _wrap(() => _dataSource.getSellerProfileId());

  @override
  Future<Either<Failure, SellerProductsPageResult>> getMyProducts({
    String? category,
    int page = 1,
  }) async {
    final profileResult = await _getProfileId();
    return profileResult.fold(
      Left.new,
      (profileId) => _wrap(() => _dataSource.getProducts(
            profileId: profileId,
            category: category,
            page: page,
          )),
    );
  }

  @override
  Future<Either<Failure, SellerProductModel>> createProduct(
          SellerProductPayload payload) =>
      _wrap(() => _dataSource.createProduct(payload.category, payload.toJson()));

  @override
  Future<Either<Failure, SellerProductModel>> updateProduct(
          String category, int id, SellerProductUpdatePayload payload) =>
      _wrap(() => _dataSource.updateProduct(category, id, payload.toJson()));

  @override
  Future<Either<Failure, void>> deleteProduct(String category, int id) =>
      _wrap(() => _dataSource.deleteProduct(category, id));

  Future<Either<Failure, T>> _wrap<T>(Future<T> Function() call) async {
    try {
      return Right(await call());
    } on ApiException catch (e) {
      return Left(_map(e));
    } catch (_) {
      return const Left(ServerFailure());
    }
  }

  Failure _map(ApiException e) {
    if (e is UnauthorizedException) return UnauthorizedFailure(e.message);
    if (e is NetworkException) return NetworkFailure(e.message);
    if (e is NotFoundException) return NotFoundFailure(e.message);
    if (e is ValidationException) return ValidationFailure(e.message);
    if (e is ForbiddenException) return ForbiddenFailure(e.message);
    return ServerFailure(e.message);
  }
}
