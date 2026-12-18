import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

import '../pedigree_document_model.dart';
import '../pedigree_generated_certificate_model.dart';
import '../pedigree_report_background.dart';
import '../pedigree_report_template.dart';
import '../pedigree_review_node.dart';
import '../pedigree_review_result.dart';
import '../pedigree_style_parameter.dart';

abstract class PedigreesRemoteDataSource {
  Future<List<PedigreeDocumentModel>> listDocuments({int? birdId});

  /// Whether the active profile is currently allowed to upload/AI-scan a
  /// pedigree document — true once either the `ai_scan` subscription add-on
  /// or an active free-scan credit (e.g. a Lucky Wheel/welcome-prize win)
  /// covers it. Checked before opening the file picker so a user who only
  /// has the credit isn't blocked by a stale client-side addon-only check.
  Future<bool> hasAiScanAccess();

  /// Whether the active profile is currently allowed to add a pedigree bird
  /// manually — true once either the active subscription still has bird
  /// quota (or is unlimited) or an active free-upload credit (e.g. a Lucky
  /// Wheel/welcome-prize/points-prize win) covers it. Checked before opening
  /// the add-bird form so a user who only has the credit isn't blocked by a
  /// subscription-only client-side check.
  Future<bool> hasBirdUploadAccess();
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

  /// The bird's saved certificate card styles (`<field>_<Role>` → value).
  Future<Map<String, String>> fetchBirdReportStyle(int birdId);

  /// Replaces the bird's saved certificate card styles; `{}` clears them.
  Future<Map<String, String>> saveBirdReportStyle(
    int birdId,
    Map<String, String> style,
  );

  /// The bird's certificate page background (image URL and opacity).
  Future<PedigreeReportBackground> fetchBirdReportBackground(int birdId);

  /// Replaces the bird's certificate page background with [file].
  Future<PedigreeReportBackground> uploadBirdReportBackground(
    int birdId,
    XFile file,
  );

  /// Removes the bird's certificate page background.
  Future<PedigreeReportBackground> deleteBirdReportBackground(int birdId);

  /// Each bird's own card colors (`<part>_<Role>` → `#RRGGBB`), by bird id.
  Future<Map<int, Map<String, String>>> fetchBirdCardStyles(List<int> birdIds);

  /// Replaces one bird's own card colors; `{}` clears them.
  Future<Map<String, String>> saveBirdCardStyle(
    int birdId,
    Map<String, String> style,
  );

  /// History of successfully generated certificates (metadata only, no PDF
  /// bytes), optionally scoped to one bird.
  Future<List<PedigreeGeneratedCertificateModel>> fetchGeneratedCertificates({
    int? birdId,
  });

  /// Re-renders [birdId]'s certificate [certificateId] (or its most recent
  /// one, if omitted) using the owner/style it was originally generated
  /// with. Free — does not consume the subscription's smart-draw quota.
  Future<Uint8List> replayCertificate({
    required int birdId,
    int? certificateId,
  });
}
