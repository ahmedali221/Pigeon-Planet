import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/error/failures.dart';
import 'pedigree_document_model.dart';
import 'pedigree_review_node.dart';
import 'pedigree_review_result.dart';

abstract class PedigreesRepository {
  Future<Either<Failure, List<PedigreeDocumentModel>>> listDocuments({
    int? birdId,
  });

  Future<Either<Failure, PedigreeDocumentModel>> uploadDocument(
    XFile file, {
    int? birdId,
  });

  Future<Either<Failure, PedigreeDocumentModel>> createTextDocument(
    String ringNumber, {
    String description,
    int? birdId,
  });

  Future<Either<Failure, PedigreeDocumentModel>> getDocument(int id);

  Future<Either<Failure, PedigreeDocumentModel>> reviewDocument(
    int id, {
    required String ringNumber,
    required String description,
  });

  Future<Either<Failure, PedigreeReviewResult>> reviewPedigree(
    int id,
    List<PedigreeReviewNode> nodes,
  );

  Future<Either<Failure, dynamic>> fetchReportTemplates();

  Future<Either<Failure, Uint8List>> generateReport(
    Map<String, dynamic> payload,
  );
}
