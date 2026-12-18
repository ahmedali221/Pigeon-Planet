import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/error/failures.dart';
import 'pedigree_document_model.dart';
import 'pedigree_generated_certificate_model.dart';
import 'pedigree_report_background.dart';
import 'pedigree_report_template.dart';
import 'pedigree_review_node.dart';
import 'pedigree_review_result.dart';
import 'pedigree_style_parameter.dart';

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

  Future<Either<Failure, List<PedigreeReportTemplate>>> fetchReportTemplates({
    bool forSubscription = false,
  });

  Future<Either<Failure, Uint8List>> generateReport(
    Map<String, dynamic> payload,
  );

  Future<Either<Failure, Uint8List>> previewReportTemplate({
    required int pdfId,
    int generationDepth,
  });

  Future<Either<Failure, PedigreeStyleCatalog>> fetchStyleParameters({
    required int shape,
    required int generation,
  });

  Future<Either<Failure, Map<String, String>>> fetchBirdReportStyle(int birdId);

  Future<Either<Failure, Map<String, String>>> saveBirdReportStyle(
    int birdId,
    Map<String, String> style,
  );

  Future<Either<Failure, PedigreeReportBackground>> fetchBirdReportBackground(
    int birdId,
  );

  Future<Either<Failure, PedigreeReportBackground>> uploadBirdReportBackground(
    int birdId,
    XFile file,
  );

  Future<Either<Failure, PedigreeReportBackground>> deleteBirdReportBackground(
    int birdId,
  );

  Future<Either<Failure, Map<int, Map<String, String>>>> fetchBirdCardStyles(
    List<int> birdIds,
  );

  Future<Either<Failure, Map<String, String>>> saveBirdCardStyle(
    int birdId,
    Map<String, String> style,
  );

  Future<Either<Failure, List<PedigreeGeneratedCertificateModel>>>
  fetchGeneratedCertificates({int? birdId});

  Future<Either<Failure, Uint8List>> replayCertificate({
    required int birdId,
    int? certificateId,
  });
}
