import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

import '../pedigree_document_model.dart';
import '../pedigree_generated_certificate_model.dart';
import '../pedigree_report_template.dart';
import '../pedigree_review_node.dart';
import '../pedigree_review_result.dart';
import '../pedigree_style_parameter.dart';

abstract class PedigreesRemoteDataSource {
  Future<List<PedigreeDocumentModel>> listDocuments({int? birdId});
  Future<PedigreeDocumentModel> uploadDocument(XFile file, {int? birdId});
  Future<PedigreeDocumentModel> createTextDocument(
    String ringNumber, {
    String description,
    int? birdId,
  });
  Future<PedigreeDocumentModel> getDocument(int id);
  Future<PedigreeDocumentModel> reviewDocument(
    int id, {
    required String ringNumber,
    required String description,
  });

  /// New multi-generation review: submits the full F/M-path tree and returns
  /// the created bird graph mapping.
  Future<PedigreeReviewResult> reviewPedigree(
    int id,
    List<PedigreeReviewNode> nodes,
  );

  /// Lists external FastReport certificate templates (proxied by PPW).
  Future<List<PedigreeReportTemplate>> fetchReportTemplates({
    bool forSubscription = false,
  });

  /// Generates a certificate PDF and returns its bytes.
  Future<Uint8List> generateReport(Map<String, dynamic> payload);

  /// Renders [pdfId] with blank/sample data so the user can see what it
  /// looks like — not subscription-gated, no real bird involved.
  Future<Uint8List> previewReportTemplate({
    required int pdfId,
    int generationDepth,
  });

  /// The external provider's stylable color/shape parameters for one
  /// shape/generation combo (proxied verbatim by PPW).
  Future<PedigreeStyleCatalog> fetchStyleParameters({
    required int shape,
    required int generation,
  });

  /// History of successfully generated certificates (metadata only, no PDF
  /// bytes), optionally scoped to one bird.
  Future<List<PedigreeGeneratedCertificateModel>> fetchGeneratedCertificates({
    int? birdId,
  });
}
