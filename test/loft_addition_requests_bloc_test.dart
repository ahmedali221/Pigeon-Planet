import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pigeon_planet/core/error/failures.dart';
import 'package:pigeon_planet/features/home/model/seller_model.dart';
import 'package:pigeon_planet/features/transfers/model/loft_addition_request_model.dart';
import 'package:pigeon_planet/features/transfers/model/ownership_transfer_model.dart';
import 'package:pigeon_planet/features/transfers/model/transfers_repository.dart';
import 'package:pigeon_planet/features/transfers/viewmodel/loft_addition_requests_bloc.dart';

LoftRequestProfileModel _profile(int id, {String type = 'customer'}) =>
    LoftRequestProfileModel(id: id, type: type, displayName: 'P$id');

LoftRequestBirdModel _reqBird(int id) => LoftRequestBirdModel(
      id: id,
      publicId: 'pub-$id',
      ringNumber: 'EG-$id',
      name: 'Bird $id',
      gender: 'male',
      colour: 'blue',
    );

LoftAdditionRequestModel _request(
  int id, {
  required int requesterId,
  required int ownerId,
  LoftAdditionRequestStatus status = LoftAdditionRequestStatus.pending,
}) =>
    LoftAdditionRequestModel(
      id: id,
      bird: _reqBird(id),
      requester: _profile(requesterId),
      owner: _profile(ownerId),
      status: status,
      ownerNote: '',
      createdAt: DateTime(2026, 1, id),
    );

class _FakeTransfersRepository implements TransfersRepository {
  List<LoftAdditionRequestModel> requests;
  Failure? loadFailure;
  Failure? createFailure;
  Failure? decisionFailure;
  String? lastRoleRequested;

  _FakeTransfersRepository({List<LoftAdditionRequestModel>? requests})
      : requests = requests ?? [];

  @override
  Future<Either<Failure, List<LoftAdditionRequestModel>>>
      getLoftAdditionRequests({
    String? role,
    String? birdPublicId,
    String? status,
  }) async {
    lastRoleRequested = role;
    if (loadFailure != null) return Left(loadFailure!);
    if (role == null) return Right(requests);
    // Mirrors the backend's incoming/sent split by requester vs owner id —
    // fake keeps it simple via a marker on the profile `type` field.
    return Right(
      requests.where((r) {
        if (role == 'incoming') return r.owner.type == 'me';
        if (role == 'sent') return r.requester.type == 'me';
        return true;
      }).toList(),
    );
  }

  @override
  Future<Either<Failure, LoftAdditionRequestModel>> createLoftAdditionRequest(
    String birdPublicId,
  ) async {
    if (createFailure != null) return Left(createFailure!);
    final created = _request(999, requesterId: 1, ownerId: 2);
    requests = [created, ...requests];
    return Right(created);
  }

  @override
  Future<Either<Failure, LoftAdditionRequestModel>>
      approveLoftAdditionRequest(int id) async {
    if (decisionFailure != null) return Left(decisionFailure!);
    final target = requests.firstWhere((r) => r.id == id);
    final updated = _request(
      target.id,
      requesterId: target.requester.id,
      ownerId: target.owner.id,
      status: LoftAdditionRequestStatus.approved,
    );
    requests = requests.map((r) => r.id == id ? updated : r).toList();
    return Right(updated);
  }

  @override
  Future<Either<Failure, LoftAdditionRequestModel>> rejectLoftAdditionRequest(
    int id, {
    String? ownerNote,
  }) async {
    if (decisionFailure != null) return Left(decisionFailure!);
    final target = requests.firstWhere((r) => r.id == id);
    final updated = _request(
      target.id,
      requesterId: target.requester.id,
      ownerId: target.owner.id,
      status: LoftAdditionRequestStatus.rejected,
    );
    requests = requests.map((r) => r.id == id ? updated : r).toList();
    return Right(updated);
  }

  @override
  Future<Either<Failure, OwnershipTransferModel>> createTransfer({
    required int assetId,
    required int toProfileId,
    String? note,
  }) {
    throw UnimplementedError('not used by LoftAdditionRequestsBloc');
  }

  @override
  Future<Either<Failure, List<OwnershipTransferModel>>> getTransfers({
    int? assetId,
  }) {
    throw UnimplementedError('not used by LoftAdditionRequestsBloc');
  }

  @override
  Future<Either<Failure, List<SellerModel>>> searchSellers(String query) {
    throw UnimplementedError('not used by LoftAdditionRequestsBloc');
  }
}

void main() {
  group('LoftAdditionRequestsBloc', () {
    test('loading with role: incoming only returns requests the viewer owns', () async {
      final repo = _FakeTransfersRepository(requests: [
        LoftAdditionRequestModel(
          id: 1,
          bird: _reqBird(1),
          requester: _profile(10),
          owner: const LoftRequestProfileModel(id: 99, type: 'me', displayName: 'Me'),
          status: LoftAdditionRequestStatus.pending,
          ownerNote: '',
          createdAt: DateTime(2026, 1, 1),
        ),
        LoftAdditionRequestModel(
          id: 2,
          bird: _reqBird(2),
          requester: const LoftRequestProfileModel(id: 99, type: 'me', displayName: 'Me'),
          owner: _profile(20),
          status: LoftAdditionRequestStatus.pending,
          ownerNote: '',
          createdAt: DateTime(2026, 1, 2),
        ),
      ]);
      final bloc = LoftAdditionRequestsBloc(repository: repo);

      bloc.add(const LoftAdditionRequestsLoadRequested(role: 'incoming'));
      await bloc.stream.firstWhere(
        (s) => s.status == LoftAdditionRequestsStatus.loaded,
      );

      expect(repo.lastRoleRequested, 'incoming');
      expect(bloc.state.requests.map((r) => r.id), [1]);

      await bloc.close();
    });

    test('loading with role: sent only returns requests the viewer sent', () async {
      final repo = _FakeTransfersRepository(requests: [
        LoftAdditionRequestModel(
          id: 1,
          bird: _reqBird(1),
          requester: const LoftRequestProfileModel(id: 99, type: 'me', displayName: 'Me'),
          owner: _profile(20),
          status: LoftAdditionRequestStatus.pending,
          ownerNote: '',
          createdAt: DateTime(2026, 1, 1),
        ),
        LoftAdditionRequestModel(
          id: 2,
          bird: _reqBird(2),
          requester: _profile(10),
          owner: const LoftRequestProfileModel(id: 99, type: 'me', displayName: 'Me'),
          status: LoftAdditionRequestStatus.pending,
          ownerNote: '',
          createdAt: DateTime(2026, 1, 2),
        ),
      ]);
      final bloc = LoftAdditionRequestsBloc(repository: repo);

      bloc.add(const LoftAdditionRequestsLoadRequested(role: 'sent'));
      await bloc.stream.firstWhere(
        (s) => s.status == LoftAdditionRequestsStatus.loaded,
      );

      expect(repo.lastRoleRequested, 'sent');
      expect(bloc.state.requests.map((r) => r.id), [1]);

      await bloc.close();
    });

    test('a failed load surfaces an error state', () async {
      final repo = _FakeTransfersRepository()
        ..loadFailure = const ServerFailure('down');
      final bloc = LoftAdditionRequestsBloc(repository: repo);

      bloc.add(const LoftAdditionRequestsLoadRequested());
      await bloc.stream.firstWhere(
        (s) => s.status == LoftAdditionRequestsStatus.error,
      );

      expect(bloc.state.errorMessage, 'down');

      await bloc.close();
    });

    test('approving a request transitions its status in place', () async {
      final repo = _FakeTransfersRepository(
        requests: [_request(1, requesterId: 10, ownerId: 20)],
      );
      final bloc = LoftAdditionRequestsBloc(repository: repo);
      bloc.add(const LoftAdditionRequestsLoadRequested());
      await bloc.stream.firstWhere(
        (s) => s.status == LoftAdditionRequestsStatus.loaded,
      );

      bloc.add(const LoftAdditionRequestApproveRequested(1));
      await bloc.stream.firstWhere((s) => s.decidingRequestId == null);

      expect(bloc.state.requests.single.status, LoftAdditionRequestStatus.approved);
      expect(bloc.state.requests.single.isPending, isFalse);
      expect(bloc.state.decisionError, isNull);

      await bloc.close();
    });

    test('rejecting a request transitions its status and keeps the error slot clean', () async {
      final repo = _FakeTransfersRepository(
        requests: [_request(1, requesterId: 10, ownerId: 20)],
      );
      final bloc = LoftAdditionRequestsBloc(repository: repo);
      bloc.add(const LoftAdditionRequestsLoadRequested());
      await bloc.stream.firstWhere(
        (s) => s.status == LoftAdditionRequestsStatus.loaded,
      );

      bloc.add(
        const LoftAdditionRequestRejectRequested(1, ownerNote: 'not mine'),
      );
      await bloc.stream.firstWhere((s) => s.decidingRequestId == null);

      expect(bloc.state.requests.single.status, LoftAdditionRequestStatus.rejected);

      await bloc.close();
    });

    test('a failed decision reports decisionError and leaves the request unchanged', () async {
      final repo = _FakeTransfersRepository(
        requests: [_request(1, requesterId: 10, ownerId: 20)],
      );
      final bloc = LoftAdditionRequestsBloc(repository: repo);
      bloc.add(const LoftAdditionRequestsLoadRequested());
      await bloc.stream.firstWhere(
        (s) => s.status == LoftAdditionRequestsStatus.loaded,
      );

      repo.decisionFailure = const ForbiddenFailure('not your bird');
      bloc.add(const LoftAdditionRequestApproveRequested(1));
      await bloc.stream.firstWhere((s) => s.decisionError != null);

      expect(bloc.state.decisionError, 'not your bird');
      expect(bloc.state.requests.single.isPending, isTrue);

      await bloc.close();
    });
  });
}
