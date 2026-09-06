import 'package:file_picker/file_picker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pigeon_planet/features/subscription/model/datasources/subscription_packages_remote_datasource.dart';
import 'package:pigeon_planet/features/subscription/model/subscription_package_model.dart';
import 'package:pigeon_planet/features/subscription/viewmodel/packages_bloc.dart';
import 'package:pigeon_planet/features/subscription/viewmodel/packages_event.dart';
import 'package:pigeon_planet/features/subscription/viewmodel/packages_state.dart';

class _FakePackagesDataSource implements SubscriptionPackagesRemoteDataSource {
  List<PackageModel> packages = [];
  List<ActiveSellerPackageModel> activePackages = [];
  PendingSellerPackageModel? pendingPackage;
  bool throwOnLoad = false;

  Map<String, dynamic>? lastRequestCall;
  Object? requestError;

  int? lastCancelId;
  Object? cancelError;

  @override
  Future<List<PackageModel>> fetchPackages() async {
    if (throwOnLoad) throw Exception('network down');
    return packages;
  }

  @override
  Future<List<ActiveSellerPackageModel>> fetchActivePackages() async {
    if (throwOnLoad) throw Exception('network down');
    return activePackages;
  }

  @override
  Future<PendingSellerPackageModel?> fetchPendingPackage() async {
    if (throwOnLoad) throw Exception('network down');
    return pendingPackage;
  }

  @override
  Future<void> requestPackage(
    int packageId, {
    PlatformFile? proofFile,
    bool usePoints = false,
  }) async {
    lastRequestCall = {
      'packageId': packageId,
      'hasProofFile': proofFile != null,
      'usePoints': usePoints,
    };
    if (requestError != null) throw requestError!;
  }

  @override
  Future<void> cancelPackage(int id) async {
    lastCancelId = id;
    if (cancelError != null) throw cancelError!;
  }
}

PackageModel _package({int id = 1, int? pointCost}) => PackageModel(
  id: id,
  name: 'Package $id',
  description: 'desc',
  points: 100,
  price: '50.00',
  activationPeriodDays: 30,
  auctionCost: 10,
  productCost: 5,
  isAvailable: true,
  pointCost: pointCost,
);

void main() {
  late _FakePackagesDataSource datasource;
  late PackagesBloc bloc;

  setUp(() {
    datasource = _FakePackagesDataSource();
    bloc = PackagesBloc(datasource: datasource);
  });

  tearDown(() => bloc.close());

  group('PackageModel', () {
    test('fromJson parses backend fields', () {
      final pkg = PackageModel.fromJson({
        'id': 1,
        'name': 'Gold',
        'description': '  great package  ',
        'points': 200,
        'price': '99.99',
        'activation_period_days': 30,
        'auction_cost': 10,
        'product_cost': 5,
        'is_available': true,
        'point_cost': 500,
      });

      expect(pkg.description, 'great package');
      expect(pkg.points, 200);
      expect(pkg.isRedeemableWithPoints, isTrue);
    });

    test('isRedeemableWithPoints is false without a positive point_cost', () {
      expect(_package(pointCost: null).isRedeemableWithPoints, isFalse);
      expect(_package(pointCost: 0).isRedeemableWithPoints, isFalse);
    });
  });

  group('ActiveSellerPackageModel', () {
    test('fromJson parses the nested package and remaining points', () {
      final active = ActiveSellerPackageModel.fromJson({
        'id': 9,
        'package': {
          'id': 1, 'name': 'Gold', 'description': '', 'points': 100,
          'price': '50', 'activation_period_days': 30, 'auction_cost': 10,
          'product_cost': 5, 'is_available': true,
        },
        'remaining_points': 8,
        'expires_at': '2026-02-01T00:00:00Z',
        'auction_cost': 10,
        'product_cost': 5,
      });

      expect(active.package.name, 'Gold');
      expect(active.remainingPoints, 8);
    });

    test('hasEnoughForAuction/Product are inclusive at exactly the cost', () {
      final active = ActiveSellerPackageModel(
        id: 1,
        package: _package(),
        remainingPoints: 10,
        auctionCost: 10,
        productCost: 5,
      );
      expect(active.hasEnoughForAuction, isTrue);
      expect(active.hasEnoughForProduct, isTrue);
    });

    test('hasEnoughForAuction is false when short by one point', () {
      final active = ActiveSellerPackageModel(
        id: 1,
        package: _package(),
        remainingPoints: 9,
        auctionCost: 10,
        productCost: 5,
      );
      expect(active.hasEnoughForAuction, isFalse);
    });
  });

  group('PendingSellerPackageModel', () {
    test('extracts packageName from the nested package map', () {
      final pending = PendingSellerPackageModel.fromJson({
        'id': 1,
        'package': {'name': 'Gold'},
        'status': 'pending',
        'created': '2026-01-01T00:00:00Z',
        'payment_proof': null,
        'paid_with_points': false,
      });
      expect(pending.packageName, 'Gold');
    });

    test('falls back from created to created_at', () {
      final pending = PendingSellerPackageModel.fromJson({
        'id': 1,
        'package': {'name': 'Gold'},
        'status': 'pending',
        'created_at': '2026-01-02T00:00:00Z',
      });
      expect(pending.createdAt, '2026-01-02T00:00:00Z');
    });
  });

  test('load populates packages, active packages and pending package', () async {
    datasource.packages = [_package(id: 1)];
    datasource.activePackages = [
      ActiveSellerPackageModel(
        id: 1,
        package: _package(id: 1),
        remainingPoints: 5,
        auctionCost: 10,
        productCost: 5,
      ),
    ];
    datasource.pendingPackage = const PendingSellerPackageModel(
      id: 2,
      packageName: 'Silver',
      status: 'pending',
      createdAt: '',
    );

    bloc.add(PackagesLoadRequested());
    await bloc.stream.firstWhere((s) => s.status == PackagesStatus.loaded);

    expect(bloc.state.packages, hasLength(1));
    expect(bloc.state.activePackages, hasLength(1));
    expect(bloc.state.pendingPackage!.packageName, 'Silver');
  });

  test('load failure surfaces an error state', () async {
    datasource.throwOnLoad = true;

    bloc.add(PackagesLoadRequested());
    await bloc.stream.firstWhere((s) => s.status == PackagesStatus.error);

    expect(bloc.state.errorMessage, isNotNull);
  });

  test('request with usePoints forwards the flag and refreshes the pending package', () async {
    datasource.pendingPackage = const PendingSellerPackageModel(
      id: 3,
      packageName: 'Gold',
      status: 'pending',
      createdAt: '',
      paidWithPoints: true,
    );

    bloc.add(PackageRequestSubmitted(1, usePoints: true));
    await bloc.stream.firstWhere((s) => s.requestSuccess);

    expect(datasource.lastRequestCall, {
      'packageId': 1,
      'hasProofFile': false,
      'usePoints': true,
    });
    expect(bloc.state.pendingPackage!.paidWithPoints, isTrue);
    expect(bloc.state.status, PackagesStatus.loaded);
  });

  test('request failure surfaces requestError without requestSuccess', () async {
    datasource.requestError = Exception('insufficient points');

    bloc.add(PackageRequestSubmitted(1, usePoints: true));
    await bloc.stream.firstWhere((s) => s.requestError != null);

    expect(bloc.state.requestSuccess, isFalse);
    expect(bloc.state.status, PackagesStatus.loaded);
  });

  test('cancel clears the pending package on success', () async {
    bloc.add(PackageCancelRequested(3));
    await bloc.stream.firstWhere((s) => !s.cancelling);

    expect(datasource.lastCancelId, 3);
    expect(bloc.state.pendingPackage, isNull);
  });

  test('cancel failure surfaces cancelError and stops cancelling', () async {
    datasource.cancelError = Exception('cannot cancel');

    bloc.add(PackageCancelRequested(3));
    await bloc.stream.firstWhere((s) => s.cancelError != null);

    expect(bloc.state.cancelling, isFalse);
  });
}
