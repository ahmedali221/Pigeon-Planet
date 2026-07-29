import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

import '../pedigree_document_model.dart';
import '../pedigree_review_node.dart';
import '../pedigree_review_result.dart';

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
  Future<dynamic> fetchReportTemplates();

  /// Generates a certificate PDF and returns its bytes.
  Future<Uint8List> generateReport(Map<String, dynamic> payload);
}
