import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../pedigree_document_model.dart';
import '../pedigree_review_node.dart';
import '../pedigree_review_result.dart';
import 'pedigrees_remote_datasource.dart';

class RealPedigreesRemoteDataSource implements PedigreesRemoteDataSource {
  final DioClient _dio;

  const RealPedigreesRemoteDataSource(this._dio);

  @override
  Future<List<PedigreeDocumentModel>> listDocuments({int? birdId}) async {
    // The new backend exposes no document-list endpoint (only create +
    // retrieve-by-id). Documents surface through the upload response and the
    // detail lookup instead, so listing degrades to empty rather than hitting
    // a 404. The persistent pedigree data now lives in the birds graph
    // (`/pedigrees/birds/`).
    return const [];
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
  Future<dynamic> fetchReportTemplates() async {
    final response = await _dio.get(ApiConstants.pedigreeTemplates);
    return response.data;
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
}
