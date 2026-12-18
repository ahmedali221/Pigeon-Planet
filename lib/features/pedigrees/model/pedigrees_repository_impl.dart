import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/error/exceptions.dart';
import '../../../core/error/failures.dart';
import 'datasources/pedigrees_remote_datasource.dart';
import 'pedigree_document_model.dart';
import 'pedigree_generated_certificate_model.dart';
import 'pedigree_report_background.dart';
import 'pedigree_report_template.dart';
import 'pedigree_review_node.dart';
import 'pedigree_review_result.dart';
import 'pedigree_style_parameter.dart';
import 'pedigrees_repository.dart';

class PedigreesRepositoryImpl implements PedigreesRepository {
  final PedigreesRemoteDataSource _dataSource;

  const PedigreesRepositoryImpl(this._dataSource);

  Failure _map(ApiException e) {
    if (e is UnauthorizedException) return UnauthorizedFailure(e.message);
    if (e is NetworkException) return NetworkFailure(e.message);
    if (e is NotFoundException) return NotFoundFailure(e.message);
    if (e is ValidationException) return ValidationFailure(e.message);
    if (e is ForbiddenException) return ForbiddenFailure(e.message);
    return ServerFailure(e.message);
  }

  @override
  Future<Either<Failure, List<PedigreeDocumentModel>>> listDocuments({
    int? birdId,
  }) async {
    try {
      return Right(await _dataSource.listDocuments(birdId: birdId));
    } on ApiException catch (e) {
      return Left(_map(e));
    } catch (_) {
      return const Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, PedigreeDocumentModel>> uploadDocument(
    XFile file, {
    int? birdId,
  }) async {
    try {
      return Right(await _dataSource.uploadDocument(file, birdId: birdId));
    } on ApiException catch (e) {
      return Left(_map(e));
    } catch (_) {
      return const Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, PedigreeDocumentModel>> createTextDocument(
    String ringNumber, {
    String description = '',
    int? birdId,
  }) async {
    try {
      return Right(
        await _dataSource.createTextDocument(
          ringNumber,
          description: description,
          birdId: birdId,
        ),
      );
    } on ApiException catch (e) {
      return Left(_map(e));
    } catch (_) {
      return const Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, PedigreeDocumentModel>> getDocument(int id) async {
    try {
      return Right(await _dataSource.getDocument(id));
    } on ApiException catch (e) {
      return Left(_map(e));
    } catch (_) {
      return const Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, PedigreeDocumentModel>> reviewDocument(
    int id, {
    required String ringNumber,
    required String description,
  }) async {
    try {
      return Right(
        await _dataSource.reviewDocument(
          id,
          ringNumber: ringNumber,
          description: description,
        ),
      );
    } on ApiException catch (e) {
      return Left(_map(e));
    } catch (_) {
      return const Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, PedigreeReviewResult>> reviewPedigree(
    int id,
    List<PedigreeReviewNode> nodes,
  ) async {
    try {
      return Right(await _dataSource.reviewPedigree(id, nodes));
    } on ApiException catch (e) {
      return Left(_map(e));
    } catch (_) {
      return const Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, List<PedigreeReportTemplate>>> fetchReportTemplates({
    bool forSubscription = false,
  }) async {
    try {
      return Right(
        await _dataSource.fetchReportTemplates(
          forSubscription: forSubscription,
        ),
      );
    } on ApiException catch (e) {
      return Left(_map(e));
    } catch (_) {
      return const Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, Uint8List>> generateReport(
    Map<String, dynamic> payload,
  ) async {
    try {
      return Right(await _dataSource.generateReport(payload));
    } on ApiException catch (e) {
      return Left(_map(e));
    } catch (_) {
      return const Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, Uint8List>> previewReportTemplate({
    required int pdfId,
    int generationDepth = 2,
  }) async {
    try {
      return Right(
        await _dataSource.previewReportTemplate(
          pdfId: pdfId,
          generationDepth: generationDepth,
        ),
      );
    } on ApiException catch (e) {
      return Left(_map(e));
    } catch (_) {
      return const Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, PedigreeStyleCatalog>> fetchStyleParameters({
    required int shape,
    required int generation,
  }) async {
    try {
      return Right(
        await _dataSource.fetchStyleParameters(
          shape: shape,
          generation: generation,
        ),
      );
    } on ApiException catch (e) {
      return Left(_map(e));
    } catch (_) {
      return const Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, Map<String, String>>> fetchBirdReportStyle(
    int birdId,
  ) async {
    try {
      return Right(await _dataSource.fetchBirdReportStyle(birdId));
    } on ApiException catch (e) {
      return Left(_map(e));
    } catch (_) {
      return const Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, Map<String, String>>> saveBirdReportStyle(
    int birdId,
    Map<String, String> style,
  ) async {
    try {
      return Right(await _dataSource.saveBirdReportStyle(birdId, style));
    } on ApiException catch (e) {
      return Left(_map(e));
    } catch (_) {
      return const Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, PedigreeReportBackground>> fetchBirdReportBackground(
    int birdId,
  ) async {
    try {
      return Right(await _dataSource.fetchBirdReportBackground(birdId));
    } on ApiException catch (e) {
      return Left(_map(e));
    } catch (_) {
      return const Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, PedigreeReportBackground>> uploadBirdReportBackground(
    int birdId,
    XFile file,
  ) async {
    try {
      return Right(await _dataSource.uploadBirdReportBackground(birdId, file));
    } on ApiException catch (e) {
      return Left(_map(e));
    } catch (_) {
      return const Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, PedigreeReportBackground>> deleteBirdReportBackground(
    int birdId,
  ) async {
    try {
      return Right(await _dataSource.deleteBirdReportBackground(birdId));
    } on ApiException catch (e) {
      return Left(_map(e));
    } catch (_) {
      return const Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, Map<int, Map<String, String>>>> fetchBirdCardStyles(
    List<int> birdIds,
  ) async {
    try {
      return Right(await _dataSource.fetchBirdCardStyles(birdIds));
    } on ApiException catch (e) {
      return Left(_map(e));
    } catch (_) {
      return const Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, Map<String, String>>> saveBirdCardStyle(
    int birdId,
    Map<String, String> style,
  ) async {
    try {
      return Right(await _dataSource.saveBirdCardStyle(birdId, style));
    } on ApiException catch (e) {
      return Left(_map(e));
    } catch (_) {
      return const Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, List<PedigreeGeneratedCertificateModel>>>
  fetchGeneratedCertificates({int? birdId}) async {
    try {
      return Right(
        await _dataSource.fetchGeneratedCertificates(birdId: birdId),
      );
    } on ApiException catch (e) {
      return Left(_map(e));
    } catch (_) {
      return const Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, Uint8List>> replayCertificate({
    required int birdId,
    int? certificateId,
  }) async {
    try {
      return Right(
        await _dataSource.replayCertificate(
          birdId: birdId,
          certificateId: certificateId,
        ),
      );
    } on ApiException catch (e) {
      return Left(_map(e));
    } catch (_) {
      return const Left(ServerFailure());
    }
  }
}
