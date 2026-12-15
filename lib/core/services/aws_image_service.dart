import 'package:camera/camera.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class AwsUploadResult {
  final String fileKey;
  final String publicUrl;

  const AwsUploadResult({required this.fileKey, required this.publicUrl});
}

class AwsStorageService {
  final Dio awsDio;

  AwsStorageService({Dio? awsDio})
    : awsDio =
          awsDio ??
          Dio(
            BaseOptions(
              connectTimeout: const Duration(seconds: 30),
              sendTimeout: const Duration(seconds: 60),
              receiveTimeout: const Duration(seconds: 30),
            ),
          );

  /// Upload foto menggunakan AWS Pre-signed PUT.
  ///
  /// Tidak menggunakan FormData.
  /// File dikirim langsung sebagai request body.
  Future<AwsUploadResult> uploadImage({
    required XFile file,
    required String uploadUrl,
    required String fileKey,
    required String publicUrl,
  }) async {
    try {
      if (file.path.isEmpty) {
        throw Exception('Path foto tidak ditemukan');
      }

      if (uploadUrl.isEmpty) {
        throw Exception('AWS upload URL tidak ditemukan');
      }

      // Baca file foto
      final bytes = await file.readAsBytes();

      if (bytes.isEmpty) {
        throw Exception('File foto kosong');
      }

      debugPrint('========== AWS REQUEST ==========');
      debugPrint('METHOD: PUT');
      debugPrint('URL: $uploadUrl');
      debugPrint('FILE KEY: $fileKey');
      debugPrint('FILE SIZE: ${bytes.length} bytes');

      // Upload langsung ke AWS menggunakan PUT
      final response = await awsDio.post(
        uploadUrl,
        data: bytes,
        options: Options(
          contentType: 'image/webp',
          headers: {'Content-Type': 'image/webp'},
          validateStatus: (status) =>
              status != null && status >= 200 && status < 300,
        ),
      );

      debugPrint('========== AWS RESPONSE ==========');
      debugPrint('STATUS: ${response.statusCode}');
      debugPrint('HEADERS: ${response.headers}');
      debugPrint('DATA: ${response.data}');

      if (response.statusCode == null ||
          response.statusCode! < 200 ||
          response.statusCode! >= 300) {
        throw Exception('Upload AWS gagal: ${response.statusCode}');
      }

      return AwsUploadResult(fileKey: fileKey, publicUrl: publicUrl);
    } on DioException catch (e, stackTrace) {
      debugPrint('========== AWS UPLOAD DIO ERROR ==========');
      debugPrint('URL     : ${e.requestOptions.uri}');
      debugPrint('METHOD  : ${e.requestOptions.method}');
      debugPrint('STATUS  : ${e.response?.statusCode}');
      debugPrint('MESSAGE : ${e.message}');
      debugPrint('DATA    : ${e.response?.data}');
      debugPrint('TYPE    : ${e.type}');

      // BAGIAN PENTING
      debugPrint('ERROR   : ${e.error}');
      debugPrint('ERROR TYPE: ${e.error.runtimeType}');

      debugPrint('STACK TRACE: $stackTrace');
      debugPrint('===========================================');

      rethrow;
    } catch (e, stackTrace) {
      debugPrint('========== AWS STORAGE ERROR =========');
      debugPrint('ERROR : $e');
      debugPrint('TYPE  : ${e.runtimeType}');
      debugPrint('STACK : $stackTrace');
      debugPrint('======================================');

      rethrow;
    }
  }
}
