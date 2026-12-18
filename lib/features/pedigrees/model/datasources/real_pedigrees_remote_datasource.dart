import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../pedigree_document_model.dart';
import '../pedigree_generated_certificate_model.dart';
import '../pedigree_report_background.dart';
import '../pedigree_report_template.dart';
import '../pedigree_review_node.dart';
import '../pedigree_review_result.dart';
import '../pedigree_style_parameter.dart';
import 'pedigrees_remote_datasource.dart';

class RealPedigreesRemoteDataSource implements PedigreesRemoteDataSource {
  final DioClient _dio;

  const RealPedigreesRemoteDataSource(this._dio);

  @override
  Future<List<PedigreeDocumentModel>> listDocuments({int? birdId}) async {
    final response = await _dio.get(ApiConstants.pedigreeDocuments);
    final raw = response.data;
    final items = raw is Map ? raw['results'] : raw;
    if (items is! List) return const [];
    final documents = items
        .whereType<Map>()
        .map(
          (e) => PedigreeDocumentModel.fromJson(Map<String, dynamic>.from(e)),
        )
        .toList();
    // The backend queryset only filters by `?status=`, not by bird — filter
    // here so birdId-scoped callers (a bird's own pedigree tab) still only
    // see that bird's documents, not every document this profile has ever
    // scanned.
    if (birdId == null) return documents;
    return documents.where((doc) => doc.birdId == birdId).toList();
  }

  @override
  Future<bool> hasAiScanAccess() async {
    final response = await _dio.get(ApiConstants.pedigreeDocumentAiScanAccess);
    final data = response.data;
    return data is Map && data['has_access'] == true;
  }

  @override
  Future<bool> hasBirdUploadAccess() async {
    final response = await _dio.get(ApiConstants.pedigreeBirdUploadAccess);
    final data = response.data;
    return data is Map && data['has_access'] == true;
  }

  @override
  Future<PedigreeDocumentModel> uploadDocument(
    XFile file, {
    int? birdId,
  }) async {
    final formData = FormData.fromMap({
      'original_file': await MultipartFile.fromFile(
        file.path,
        filename: file.name,
      ),
      'bird_id': ?birdId,
    });
    final response = await _dio.post(
      ApiConstants.pedigreeDocuments,
      data: formData,
      options: Options(contentType: 'multipart/form-data'),
    );
    return PedigreeDocumentModel.fromJson(
      response.data as Map<String, dynamic>,
    );
  }

  @override
  Future<PedigreeDocumentModel> createTextDocument(
    String ringNumber, {
    String description = '',
    int? birdId,
  }) async {
    final response = await _dio.post(
      ApiConstants.pedigreeDocuments,
      data: {
        'bird_ring_number': ringNumber,
        'description': description,
        'bird_id': birdId,
      },
    );
    return PedigreeDocumentModel.fromJson(
      response.data as Map<String, dynamic>,
    );
  }

  @override
  Future<PedigreeDocumentModel> getDocument(int id) async {
    final response = await _dio.get(ApiConstants.pedigreeDocumentDetail(id));
    return PedigreeDocumentModel.fromJson(
      response.data as Map<String, dynamic>,
    );
  }

  @override
  Future<PedigreeDocumentModel> reviewDocument(
    int id, {
    required String ringNumber,
    required String description,
  }) async {
    // New contract: the review endpoint takes a multi-generation `birds` array
    // (path '' = subject) and returns a wrapper
    // {document, subject_bird_id, path_to_bird_id, created_count, ...}.
    // The UI reviews the single subject bird, so we submit path '' only.
    final subject = <String, dynamic>{'path': '', 'ring_number': ringNumber};
    if (description.trim().isNotEmpty) {
      subject['description'] = description.trim();
    }
    final response = await _dio.patch(
      ApiConstants.pedigreeDocumentReview(id),
      data: {
        'birds': [subject],
      },
    );
    final data = response.data as Map<String, dynamic>;
    final documentJson = (data['document'] as Map<String, dynamic>?) ?? data;
    return PedigreeDocumentModel.fromJson(documentJson);
  }

  @override
  Future<PedigreeReviewResult> reviewPedigree(
    int id,
    List<PedigreeReviewNode> nodes,
  ) async {
    final response = await _dio.patch(
      ApiConstants.pedigreeDocumentReview(id),
      data: {'birds': nodes.map((n) => n.toJson()).toList()},
    );
    return PedigreeReviewResult.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<List<PedigreeReportTemplate>> fetchReportTemplates({
    bool forSubscription = false,
  }) async {
    final response = await _dio.get(
      ApiConstants.pedigreeTemplates,
      queryParameters: forSubscription ? {'for_subscription': 'true'} : null,
    );
    return PedigreeReportTemplate.listFromJson(response.data);
  }

  @override
  Future<Uint8List> generateReport(Map<String, dynamic> payload) async {
    final response = await _dio.post(
      ApiConstants.pedigreeGenerate,
      data: payload,
      options: Options(responseType: ResponseType.bytes),
    );
    final data = response.data;
    if (data is Uint8List) return data;
    if (data is List<int>) return Uint8List.fromList(data);
    return Uint8List(0);
  }

  @override
  Future<Uint8List> previewReportTemplate({
    required int pdfId,
    int generationDepth = 2,
  }) async {
    final response = await _dio.post(
      ApiConstants.pedigreeTemplatePreview,
      data: {'pdf_id': pdfId, 'generation_depth': generationDepth},
      options: Options(responseType: ResponseType.bytes),
    );
    final data = response.data;
    if (data is Uint8List) return data;
    if (data is List<int>) return Uint8List.fromList(data);
    return Uint8List(0);
  }

  @override
  Future<PedigreeStyleCatalog> fetchStyleParameters({
    required int shape,
    required int generation,
  }) async {
    final response = await _dio.get(
      ApiConstants.pedigreeTemplateStyleParameters(shape),
      queryParameters: {'generation': generation},
    );
    return PedigreeStyleCatalog.fromJson(response.data);
  }

  @override
  Future<Map<String, String>> fetchBirdReportStyle(int birdId) async {
    final response = await _dio.get(
      ApiConstants.pedigreeBirdReportStyle(birdId),
    );
    return _parseReportStyle(response.data);
  }

  @override
  Future<Map<String, String>> saveBirdReportStyle(
    int birdId,
    Map<String, String> style,
  ) async {
    final response = await _dio.put(
      ApiConstants.pedigreeBirdReportStyle(birdId),
      data: {'report_style': style},
    );
    return _parseReportStyle(response.data);
  }

  @override
  Future<PedigreeReportBackground> fetchBirdReportBackground(int birdId) async {
    final response = await _dio.get(
      ApiConstants.pedigreeBirdReportBackground(birdId),
    );
    return PedigreeReportBackground.fromJson(response.data);
  }

  @override
  Future<PedigreeReportBackground> uploadBirdReportBackground(
    int birdId,
    XFile file,
  ) async {
    final formData = FormData.fromMap({
      'image': await MultipartFile.fromFile(file.path, filename: file.name),
    });
    final response = await _dio.put(
      ApiConstants.pedigreeBirdReportBackground(birdId),
      data: formData,
      options: Options(contentType: 'multipart/form-data'),
    );
    return PedigreeReportBackground.fromJson(response.data);
  }

  @override
  Future<PedigreeReportBackground> deleteBirdReportBackground(
    int birdId,
  ) async {
    final response = await _dio.delete(
      ApiConstants.pedigreeBirdReportBackground(birdId),
    );
    return PedigreeReportBackground.fromJson(response.data);
  }

  static Map<String, String> _parseReportStyle(dynamic data) =>
      _stringMap(data is Map ? data['report_style'] : null);

  @override
  Future<Map<int, Map<String, String>>> fetchBirdCardStyles(
    List<int> birdIds,
  ) async {
    if (birdIds.isEmpty) return const {};
    final response = await _dio.get(
      ApiConstants.pedigreeBirdCardStyles,
      queryParameters: {'ids': birdIds.join(',')},
    );
    final data = response.data;
    final raw = data is Map ? data['card_styles'] : null;
    if (raw is! Map) return const {};
    final styles = <int, Map<String, String>>{};
    for (final entry in raw.entries) {
      final id = int.tryParse(entry.key.toString());
      if (id != null) styles[id] = _stringMap(entry.value);
    }
    return styles;
  }

  @override
  Future<Map<String, String>> saveBirdCardStyle(
    int birdId,
    Map<String, String> style,
  ) async {
    final response = await _dio.put(
      ApiConstants.pedigreeBirdCardStyle(birdId),
      data: {'card_style': style},
    );
    final data = response.data;
    return _stringMap(data is Map ? data['card_style'] : null);
  }

  static Map<String, String> _stringMap(dynamic raw) {
    if (raw is! Map) return const {};
    return {
      for (final entry in raw.entries)
        if (entry.value is String) entry.key.toString(): entry.value as String,
    };
  }

  @override
  Future<List<PedigreeGeneratedCertificateModel>> fetchGeneratedCertificates({
    int? birdId,
  }) async {
    final response = await _dio.get(
      ApiConstants.pedigreeGeneratedCertificates,
      queryParameters: {'bird_id': ?birdId},
    );
    return PedigreeGeneratedCertificateModel.listFromJson(response.data);
  }

  @override
  Future<Uint8List> replayCertificate({
    required int birdId,
    int? certificateId,
  }) async {
    final response = await _dio.get(
      ApiConstants.pedigreeBirdCertificate(birdId),
      queryParameters: {'certificate_id': ?certificateId},
      options: Options(responseType: ResponseType.bytes),
    );
    final data = response.data;
    if (data is Uint8List) return data;
    if (data is List<int>) return Uint8List.fromList(data);
    return Uint8List(0);
  }
}
