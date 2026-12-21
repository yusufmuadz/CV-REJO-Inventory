import 'package:camera/camera.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/error/dio_exceptions.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/helpers/multipart_helper.dart';
import '../../../../core/helpers/storage_image_path_helper.dart';
import '../../../../core/middlewares/app_role.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/services/aws_image_service.dart';
import '../../../detail_order/data/models/response_model_basic.dart';
import '../../../list_order/data/models/response_model_get_rit.dart';
import '../../../list_order/data/models/response_model_get_transaction_all.dart';
import '../../../list_order/domain/params/get_rit_param.dart';
import '../../../list_order/domain/params/get_transaction_param.dart';
import '../../../scan_product/data/models/response_model_post_item_product.dart';
import '../../../scan_product/domain/params/post_product_param.dart';
import '../../domain/params/isi_bbm_param.dart';
import '../models/response_model_get_home.dart';
import '../models/response_model_get_list_bbm.dart';
import 'home_remote_datasource.dart';

class HomeRemoteDataSourceImpl implements HomeRemoteDataSource {
  final DioClient dioClient;
  final AwsStorageService awsStorageService;

  HomeRemoteDataSourceImpl(this.dioClient, this.awsStorageService);

  @override
  Future<ResponseModelGetTransactionAll> fetchTransaction(
    ParamsGetTransaction params,
  ) async {
    try {
      Map<String, String> body = {
        if (params.limit != null) 'limit': '${params.limit}',
        if (params.page != null) 'page': '${params.page}',
        if (params.filter != null) 'filter': '${params.filter}',
        if (params.district != null) 'district': '${params.district}',
        if (params.dateRit != null) 'date_rit': '${params.dateRit}',
      };

      String queryString = Uri(queryParameters: body).query;
      String apiUrl = ApiEndpoints.fetchTransactionAll('all');

      if (AppRole.isChecker2 && params.isTracking == true) {
        apiUrl = ApiEndpoints.fetchTransactionTracking;
      }

      if (AppRole.isChecker2 && params.isSisipan == true) {
        apiUrl = ApiEndpoints.fetchTransactionSisipan;
      }

      final response = await dioClient.get('$apiUrl?$queryString');

      // debugPrint('Data Home Transaction Remote DataSource: ${response.data['data']}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        return ResponseModelGetTransactionAll.fromMap(response.data);
      } else {
        throw ServerException(
          message: response.data['message'],
          statusCode: response.statusCode ?? 500,
        );
      }
    } on DioException catch (e) {
      throw HandleDioExceptions().handleDioError(e);
    } catch (e) {
      throw ServerException(message: '$e');
    }
  }

  @override
  Future<ResponseModelGetRit> getRit(ParamGetRIT params) async {
    try {
      String? date = DateFormat('yyyy-MM-dd').format(DateTime.now());

      if (params.date != null) {
        date = DateFormat(
          'yyyy-MM-dd',
        ).format(DateTime.parse(params.date ?? date));
      }

      Map<String, dynamic> body = {
        if (params.search != null) 'search': '${params.search}',
        'daterit': date,
        'limit': params.limit,
        'page': params.page,
      };

      String queryString = Uri(queryParameters: body).query;

      final response = await dioClient.get(
        '${ApiEndpoints.fetchRITSisipan}?$queryString',
      );

      // debugPrint('Data Get Rit Remote DataSource: ${response.data}');

      if (response.statusCode == 200 ||
          response.statusCode == 201 ||
          response.data != null) {
        return ResponseModelGetRit.fromMap(response.data);
      } else {
        throw ServerException(
          message: response.data['message'],
          statusCode: response.statusCode ?? 500,
        );
      }
    } on DioException catch (e) {
      throw HandleDioExceptions().handleDioError(e);
    } catch (e) {
      throw ServerException(message: '$e');
    }
  }

  @override
  Future<ResponseModelGetHome> getHomeData() async {
    try {
      final response = await dioClient.get(ApiEndpoints.home);

      // debugPrint('Data Home Remote DataSource: ${response.data['data']}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        return ResponseModelGetHome.fromMap(response.data);
      } else {
        return ResponseModelGetHome.fromMap({
          'status': false,
          'message': '',
          'data': [],
        });
      }
    } on DioException catch (e) {
      throw HandleDioExceptions().handleDioError(e);
    } catch (e) {
      throw ServerException(message: '$e');
    }
  }

  @override
  Future<ResponseModelGetListBbm> getBbm(ParamsGetTransaction params) async {
    try {
      Map<String, String> queryParameter = {
        if (params.q != null) 'q': '${params.q}',
        if (params.limit != null) 'limit': '${params.limit}',
        if (params.page != null) 'page': '${params.page}',
        if (params.district != null) 'district': '${params.district}',
        if (params.dateRit != null) 'date_rit': '${params.dateRit}',
        if (params.sort != null) 'sort': '${params.sort}',
      };

      final response = await dioClient.get(
        ApiEndpoints.getListBbm,
        queryParameters: queryParameter,
      );

      // debugPrint('Data Home Transaction Remote DataSource: ${response.data['data']}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        return ResponseModelGetListBbm.fromMap(response.data);
      } else {
        throw ServerException(
          message: response.data['message'],
          statusCode: response.statusCode ?? 500,
        );
      }
    } on DioException catch (e) {
      throw HandleDioExceptions().handleDioError(e);
    } catch (e) {
      throw ServerException(message: '$e');
    }
  }

  @override
  Future<ResponseModelBasic> postIsiBbm(ParamsIsiBbm params) async {
    try {
      final formData = FormData.fromMap({
        'no_rit': params.noRit,
        'tanggal_rit': params.dateRit,
        'km': params.fieldKm,
        'nopol': params.fieldNopol,
        'payment_type': params.paymentMethod ?? 'cash',
        'payment_nominal': params.paymentNominal ?? 0,
        'desc': params.fieldDesc,
        'lat': params.lat,
        'long': params.long,
        'file_segel_sebelum': await MultipartHelper.fromNullableXFile(
          params.imagesSealBefore?[0],
        ),
        'file_segel_sesudah': await MultipartHelper.fromNullableXFile(
          params.imagesSealAfter?[0],
        ),
        'file_bukti_pembayaran': await MultipartHelper.fromNullableXFile(
          params.imagesBuktiPembayaran?[0],
        ),
        'file_depan': await MultipartHelper.fromNullableXFile(
          params.imagesFrontTransportation?[0],
        ),
        'file_dispenser_awal': await MultipartHelper.fromNullableXFile(
          params.imagesDispenserAwal?[0],
        ),
        'file_dispenser_akhir': await MultipartHelper.fromNullableXFile(
          params.imagesDispenserAkhir?[0],
        ),
        'file_pengisian_full': await MultipartHelper.fromNullableXFile(
          params.imagesPengisianFull?[0],
        ),
      });

      debugPrint(formData.fields.toString());
      debugPrint(formData.files.toString());

      // throw ServerException(message: 'Test Post', statusCode: 500);

      final response = await dioClient.post(
        ApiEndpoints.isiBbm,
        data: formData,
        // headers: {
        //   'Accept': 'application/json',
        //   'Content-Type': 'application/json',
        //   'Authorization':
        //       'Bearer g08udjem/KBXpwHOYb3dkh3dFpSTnZZU3ZPVjc2ZGg2Yk9VSzltTWs0NW0vZXpHWTBmK2FpV1hoR3hWNDJTS2xvRHNoQVhKR3BVODEwelRhZklZbFlUV1hDMW1LTW45WWJocTBjZ2VncXhJbkZESUJpSFFwRWNqb1g1eDUwN1d4Sjlta0VuYlRjb0tNMnBUNmFWaUVjWW5FR2kwOXI5UitpbkhqMGo0QnNUOUtvdVJMU3hWVTE2bngrSWJxZHdadjViRFVmQnNLM0lZTS93Wg==',
        // },
      );

      // debugPrint('Data Ending Order Remote DataSource: ${response.data}');

      if (response.statusCode == 200 ||
          response.statusCode == 201 ||
          response.data != null) {
        return ResponseModelBasic.fromMap(response.data);
      } else {
        throw ServerException(
          message: response.data['message'],
          statusCode: response.statusCode ?? 500,
        );
      }
    } on DioException catch (e) {
      throw HandleDioExceptions().handleDioError(e);
    } catch (e) {
      throw ServerException(message: '$e');
    }
  }

  @override
  Future<ResponseModelPostItemProduct> postItemProductTest(
    ParamsPostProduct params,
  ) async {
    try {
      final prefix = params.invoice;
      final images = params.images ?? [];

      // ==========================================
      // 1. GENERATE UNIQUE FILE NAME
      // ==========================================

      final foto1Name = images.isNotEmpty
          ? StoragePathHelper.generateFileName()
          : '';

      final foto2Name = images.length > 1
          ? StoragePathHelper.generateFileName()
          : '';

      // ==========================================
      // 2. KIRIM REQUEST KE API SCAN ITEM
      // ==========================================

      final formData = FormData.fromMap({
        'barcode': params.barcode,
        'invoice': params.invoice,
        'qty': params.qty,
        'foto1': foto1Name,
        'foto2': foto2Name,
      });

      final response = await dioClient.post(
        ApiEndpoints.saveQtyTest,
        data: formData,
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        return ResponseModelPostItemProduct.fromMap(response.data);
      }

      if (response.data == null) {
        return ResponseModelPostItemProduct.fromMap(response.data);
      }

      if (response.data['status'] != null && response.data['status'] == false) {
        return ResponseModelPostItemProduct.fromMap(response.data);
      }

      // ==========================================
      // 3. AMBIL PRESIGNED URL AWS
      // ==========================================

      final responseData = Map<String, dynamic>.from(response.data as Map);

      final data = Map<String, dynamic>.from(responseData['data'] as Map);

      final presignedData = data['presigned_url_aws'];

      if (presignedData == null) {
        return ResponseModelPostItemProduct.fromMap(response.data);
      }

      final presigned = Map<String, dynamic>.from(presignedData as Map);

      // ==========================================
      // 5. UPLOAD FOTO MAKSIMAL 2 BERSAMAAN
      // ==========================================

      final uploadResults = await Future.wait([
        uploadIfExists(
          file: images.isNotEmpty ? images[0] : null,
          fileName: foto1Name,
          presignedData: presigned['foto1'],
          imageName: 'foto1',
        ),
        uploadIfExists(
          file: images.length > 1 ? images[1] : null,
          fileName: foto2Name,
          presignedData: presigned['foto2'],
          imageName: 'foto2',
        ),
      ]);

      final foto1Result = uploadResults[0];
      final foto2Result = uploadResults[1];

      // ==========================================
      // 6. DEBUG HASIL UPLOAD
      // ==========================================

      debugPrint('========== HASIL UPLOAD AWS ==========');
      debugPrint('Foto 1: ${foto1Result?.fileKey}');
      debugPrint('Foto 2: ${foto2Result?.fileKey}');
      debugPrint('======================================');

      // ==========================================
      // 7. KEMBALIKAN RESPONSE
      // ==========================================

      return ResponseModelPostItemProduct.fromMap(response.data);
    } on DioException catch (e) {
      debugPrint('SERVER DIO ERROR => $e');
      throw HandleDioExceptions().handleDioError(e);
    } on ServerException {
      debugPrint('SERVER ERROR');
      rethrow;
    } catch (e, stackTrace) {
      debugPrint('SERVER CATCH ERROR => $e');
      debugPrint('SERVER STACKTRACE ERROR => $stackTrace');
      throw ServerException(message: '$e');
    }
  }

  // ==========================================
  // 4. HELPER UPLOAD FOTO
  // ==========================================

  Future<AwsUploadResult?> uploadIfExists({
    required XFile? file,
    required String fileName,
    required dynamic presignedData,
    required String imageName,
  }) async {
    if (file == null || file.path.isEmpty) {
      return null;
    }

    if (presignedData == null) {
      throw ServerException(
        message: 'Pre-signed URL $imageName tidak tersedia',
        statusCode: 500,
      );
    }

    final uploadData = Map<String, dynamic>.from(presignedData as Map);

    final uploadUrl = uploadData['uploadUrl']?.toString();
    final fileKey = uploadData['fileKey']?.toString();
    final publicUrl = uploadData['publicUrl']?.toString();

    if (uploadUrl == null ||
        uploadUrl.isEmpty ||
        fileKey == null ||
        fileKey.isEmpty ||
        publicUrl == null ||
        publicUrl.isEmpty) {
      throw ServerException(
        message: 'Data AWS $imageName tidak lengkap',
        statusCode: 500,
      );
    }

    // Pastikan nama yang dibuat Flutter sama
    // dengan nama file pada object key AWS.
    final awsFileName = fileKey.split('/').last;

    if (awsFileName != fileName) {
      throw ServerException(
        message:
            'Nama file $imageName tidak sesuai. '
            'Flutter: $fileName, AWS: $awsFileName',
        statusCode: 500,
      );
    }

    return awsStorageService.uploadImage(
      file: file,
      uploadUrl: uploadUrl,
      fileKey: fileKey,
      publicUrl: publicUrl,
    );
  }
}
