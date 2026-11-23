import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/services/cloudinary_service.dart';
import '../bird_edit_request_model.dart';
import '../pigeon_model.dart';
import 'pigeon_remote_datasource.dart';

class RealPigeonRemoteDataSource implements PigeonRemoteDataSource {
  final DioClient _dio;

  const RealPigeonRemoteDataSource(this._dio);

  // ── Cloudinary helpers ──────────────────────────────────────────────────────

  // Cloudinary returns null on any failure. Abort the save instead of
  // creating/updating the bird with missing media.
  static const _uploadFailed = ApiException(
    'فشل رفع الصور أو الفيديو، تحقق من الاتصال وحاول مرة أخرى',
    messageEn: 'Failed to upload photos or video. Check your connection and try again.',
  );

  // Uploads local paths; passes through existing https:// URLs unchanged.
  // Returns the full ordered media list for all image paths.
  Future<List<Map<String, dynamic>>> _buildImageMedia(
      List<String> paths, String ringNumber) async {
    final result = <Map<String, dynamic>>[];
    for (int i = 0; i < paths.length; i++) {
      final path = paths[i];
      final String? url;
      if (path.startsWith('http')) {
        url = path;
      } else {
        url = await CloudinaryService.uploadImage(path, ringNumber);
      }
      if (url == null || url.isEmpty) throw _uploadFailed;
      result.add({
        'media_url': url,
        'media_type': 'image',
        'is_primary': i == 0,
        'order': i,
      });
    }
    return result;
  }

  // ── Shared body builder ─────────────────────────────────────────────────────

  Map<String, dynamic> _body(PigeonModel pigeon, {bool includeStatus = false}) => {
        'name': pigeon.name.isNotEmpty ? pigeon.name : pigeon.ringNumber,
        'ring_number': pigeon.ringNumber,
        'title': pigeon.name.isNotEmpty ? pigeon.name : pigeon.ringNumber,
        'gender': pigeon.gender.apiValue,
        'colour': pigeon.breed,
        'description': pigeon.description,
        'is_market_listed': pigeon.isMarketListed,
        'payment_methods': pigeon.paymentMethods,
        'price': pigeon.price.toStringAsFixed(2),
        if (pigeon.approximatePrice != null)
          'approximate_price': pigeon.approximatePrice!.toStringAsFixed(2),
        if (includeStatus) 'status': pigeon.status,
      };

  // ── Public API ──────────────────────────────────────────────────────────────

  @override
  Future<PigeonModel> saveBird(PigeonModel pigeon) async {
    final imageMedia = await _buildImageMedia(
        pigeon.photoPaths, pigeon.ringNumber);

    String? videoUrl;
    if (pigeon.videoPath != null) {
      videoUrl = await CloudinaryService.uploadVideo(
          pigeon.videoPath!, pigeon.ringNumber);
      if (videoUrl == null || videoUrl.isEmpty) throw _uploadFailed;
    }

    final mediaList = <Map<String, dynamic>>[...imageMedia];
    if (videoUrl != null && videoUrl.isNotEmpty) {
      mediaList.add({
        'media_url': videoUrl,
        'media_type': 'video',
        'is_primary': false,
        'order': mediaList.length,
      });
    }

    final body = <String, dynamic>{
      ..._body(pigeon),
      'is_for_auction': false,
      'category': 'bird',
      'count': 1,
      if (mediaList.isNotEmpty) 'media': mediaList,
    };

    final response = await _dio.post(ApiConstants.birds, data: body);
    return PigeonModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<PigeonModel> updateBird(int id, PigeonModel pigeon) async {
    final body = await _editBody(pigeon);
    final response =
        await _dio.patch(ApiConstants.birdDetail(id), data: body);
    return PigeonModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<PigeonModel> fetchBird(int id) async {
    final response = await _dio.get(ApiConstants.birdDetail(id));
    return PigeonModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<BirdEditRequestModel> submitEditRequest(
      int id, PigeonModel pigeon) async {
    final body = await _editBody(pigeon);
    final response =
        await _dio.post(ApiConstants.birdEditRequest(id), data: body);
    return BirdEditRequestModel.fromJson(
        response.data as Map<String, dynamic>);
  }

  @override
  Future<BirdEditRequestModel?> fetchLatestEditRequest(int id) async {
    final response = await _dio.get(ApiConstants.birdEditRequest(id));
    final data = (response.data as Map<String, dynamic>)['edit_request'];
    if (data == null) return null;
    return BirdEditRequestModel.fromJson(data as Map<String, dynamic>);
  }

  @override
  Future<void> cancelEditRequest(int id) async {
    await _dio.delete(ApiConstants.birdEditRequest(id));
  }

  // Full edit payload shared by direct PATCH and edit requests.
  Future<Map<String, dynamic>> _editBody(PigeonModel pigeon) async {
    // _buildImageMedia passes through existing https:// URLs and uploads local paths.
    // Sends the full ordered list so the backend replaces the media set correctly.
    final imageMedia = await _buildImageMedia(
        pigeon.photoPaths, pigeon.ringNumber);

    String? videoUrl = pigeon.videoPath;
    if (pigeon.videoPath != null && !pigeon.videoPath!.startsWith('http')) {
      videoUrl = await CloudinaryService.uploadVideo(
          pigeon.videoPath!, pigeon.ringNumber);
      if (videoUrl == null || videoUrl.isEmpty) throw _uploadFailed;
    }

    final mediaList = <Map<String, dynamic>>[...imageMedia];
    if (videoUrl != null && videoUrl.isNotEmpty) {
      mediaList.add({
        'media_url': videoUrl,
        'media_type': 'video',
        'is_primary': false,
        'order': mediaList.length,
      });
    }

    return <String, dynamic>{
      ..._body(pigeon, includeStatus: true),
      if (mediaList.isNotEmpty) 'media': mediaList,
    };
  }

  @override
  Future<void> deleteBird(int id) async {
    await _dio.delete(ApiConstants.birdDetail(id));
  }

  @override
  Future<PigeonModel> fetchPublicBird(String publicId) async {
    final response = await _dio.get(ApiConstants.publicBird(publicId));
    return PigeonModel.fromJson(response.data as Map<String, dynamic>);
  }
}
