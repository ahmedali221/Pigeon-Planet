import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/failures.dart';
import '../model/seller_product_model.dart';
import '../model/seller_product_payload.dart';
import '../model/seller_products_repository.dart';

part 'seller_products_event.dart';
part 'seller_products_state.dart';

class SellerProductsBloc
    extends Bloc<SellerProductsEvent, SellerProductsState> {
  final SellerProductsRepository _repository;

  SellerProductsBloc({required SellerProductsRepository repository})
      : _repository = repository,
        super(const SellerProductsState()) {
    on<SellerProductsStarted>(_onStarted);
    on<SellerProductsRefreshRequested>(_onRefresh);
    on<SellerProductCategoryFiltered>(_onCategoryFiltered);
    on<SellerProductCreateRequested>(_onCreate);
    on<SellerProductUpdateRequested>(_onUpdate);
    on<SellerProductDeleteRequested>(_onDelete);
  }

  Future<void> _onStarted(
    SellerProductsStarted event,
    Emitter<SellerProductsState> emit,
  ) =>
      _load(emit);

  Future<void> _onRefresh(
    SellerProductsRefreshRequested event,
    Emitter<SellerProductsState> emit,
  ) =>
      _load(emit);

  Future<void> _load(Emitter<SellerProductsState> emit) async {
    emit(state.copyWith(status: SellerProductsStatus.loading, clearError: true));
    final result = await _repository.getMyProducts();
    result.fold(
      (f) => emit(state.copyWith(
        status: SellerProductsStatus.error,
        errorMessage: f.message,
      )),
      (products) => emit(state.copyWith(
        status: SellerProductsStatus.loaded,
        products: products,
      )),
    );
  }

  void _onCategoryFiltered(
    SellerProductCategoryFiltered event,
    Emitter<SellerProductsState> emit,
  ) {
    emit(state.copyWith(
      selectedCategory: event.category,
      clearSelectedCategory: event.category == null,
    ));
  }

  Future<void> _onCreate(
    SellerProductCreateRequested event,
    Emitter<SellerProductsState> emit,
  ) async {
    emit(state.copyWith(
        mutationStatus: SellerMutationStatus.creating,
        clearMutationError: true));
    final result = await _repository.createProduct(event.payload);
    result.fold(
      (f) => emit(state.copyWith(
        mutationStatus: SellerMutationStatus.failure,
        mutationError: f.message,
      )),
      (product) => emit(state.copyWith(
        mutationStatus: SellerMutationStatus.success,
        products: [...state.products, product],
      )),
    );
  }

  Future<void> _onUpdate(
    SellerProductUpdateRequested event,
    Emitter<SellerProductsState> emit,
  ) async {
    emit(state.copyWith(
        mutationStatus: SellerMutationStatus.updating,
        clearMutationError: true));
    final result =
        await _repository.updateProduct(event.category, event.id, event.payload);
    result.fold(
      (f) => emit(state.copyWith(
        mutationStatus: SellerMutationStatus.failure,
        mutationError: f.message,
      )),
      (updated) => emit(state.copyWith(
        mutationStatus: SellerMutationStatus.success,
        products: state.products
            .map((p) => p.id == updated.id ? updated : p)
            .toList(),
      )),
    );
  }

  Future<void> _onDelete(
    SellerProductDeleteRequested event,
    Emitter<SellerProductsState> emit,
  ) async {
    emit(state.copyWith(
        mutationStatus: SellerMutationStatus.deleting,
        mutatingId: event.id,
        clearMutationError: true));
    final result = await _repository.deleteProduct(event.category, event.id);
    result.fold(
      (f) => emit(state.copyWith(
        mutationStatus: f is ValidationFailure || f is ForbiddenFailure
            ? SellerMutationStatus.deleteBlocked
            : SellerMutationStatus.failure,
        mutationError: f.message,
        clearMutatingId: true,
      )),
      (_) => emit(state.copyWith(
        mutationStatus: SellerMutationStatus.success,
        products: state.products.where((p) => p.id != event.id).toList(),
        clearMutatingId: true,
      )),
    );
  }
}
