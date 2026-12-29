import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/error/dio_exceptions.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/helpers/multipart_helper.dart';
import '../../../../core/middlewares/app_role.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../../detail_order/data/models/response_model_basic.dart';
import '../../../rit_information/domain/params/trouble_rit_param.dart';
import '../../../rit_information/presentation/controllers/enums/enum_trouble.dart';
import '../../domain/params/post_ending_order_param.dart';
import '../models/response_model_get_payment_method.dart';
import 'ending_order_remote_datasource.dart';

class EndingOrderRemoteDataSourceImpl implements EndingOrderRemoteDataSource {
  final DioClient dioClient;

  EndingOrderRemoteDataSourceImpl(this.dioClient);

  @override
  Future<ResponseModelBasic> postEndingOrder(ParamsEndingOrder params) async {
    try {
      debugPrint('========== POST SAVE ENDING ORDER ==========');

      String nameFile = 'file';

      debugPrint(params.invoice);

      FormData formData;

      if (AppRole.isCollector) {
        formData = FormData.fromMap({
          'invoice': params.invoice,
          'desc': params.desc,
          'lat': params.lat,
          'long': params.long,
          'file_toko': await MultipartHelper.fromNullableXFile(
            params.imagesDriver?.imagesMerchant?[0],
          ),
          'file_tagihan': await MultipartHelper.fromNullableXFile(
            params.images?[0],
          ),
        });
      } else {
        formData = FormData.fromMap({
          'invoice': params.invoice,
          'desc': params.desc,
          'status_armada': params.statusTransportation,
          'driver_external': params.driverExternal,
          'mobil_external': params.mobilExternal,
          'lat': params.lat,
          'long': params.long,
          if (params.role == 'deliver') 'gudang': 'BARANG JADI',
          '${nameFile}1': await MultipartHelper.fromNullableXFile(
            params.images?[0],
            // filename: '${nameFile}1.webp', // ⬅️ selalu tambahkan filename
          ),
          // Collection if: hanya masuk ke map kalau kondisi true
          if (params.images!.length > 1)
            '${nameFile}2': await MultipartHelper.fromNullableXFile(
              params.images?[1],
            ),

          if (AppRole.isChecker2 &&
              params.statusTransportation == 'EXTERNAL' &&
              params.statusChecker2 == 'completed' &&
              params.imagesTransportation != null)
            '${nameFile}3': await MultipartHelper.fromNullableXFile(
              params.imagesTransportation?[0],
            ),
          if (AppRole.isChecker2 &&
              params.statusTransportation == 'EXTERNAL' &&
              params.statusChecker2 == 'completed' &&
              params.imagesInvoice != null)
            '${nameFile}4': await MultipartHelper.fromNullableXFile(
              params.imagesInvoice?[0],
            ),
        });
      }

      String role = params.role!;

      if (params.role == 'loader' && params.statusChecker2 != 'completed') {
        role = 'check2';
      }

      String apiUrl = ApiEndpoints.completeOrder(role);

      if (params.role == 'deliver') {
        role = 'delivery';
        apiUrl = ApiEndpoints.finishScanOrder;
      }

      debugPrint(apiUrl);
      debugPrint(formData.fields.toString());
      debugPrint(formData.files.toString());

      // throw ServerException(message: 'Test Post', statusCode: 500);

      final response = await dioClient.post(apiUrl, data: formData);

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
  Future<ResponseModelBasic> pendingOrder(ParamsEndingOrder params) async {
    try {
      final bool isSatuan = params.jenisCancel == 'satuan';
      String date = '';

      if (!isSatuan && params.dateRit != null) {
        date = DateFormat(
          'yyyy-MM-dd',
        ).format(DateTime.parse(params.dateRit ?? DateTime.now().toString()));
      }

      final formData = FormData.fromMap({
        'jenis_cancel': params.jenisCancel,
        if (isSatuan) 'invoice': params.invoice,
        if (!isSatuan) 'district': params.rit,
        if (!isSatuan) 'date_rit': date,
        'desc': params.desc,
        'foto1': await MultipartFile.fromFile(
          params.images![0].path,
          filename: 'foto1.webp', // ⬅️ selalu tambahkan filename
        ),
        // Collection if: hanya masuk ke map kalau kondisi true
        if (params.images!.length > 1)
          'foto2': await MultipartFile.fromFile(
            params.images![1].path,
            filename: 'foto2.webp',
          ),
      });

      String role = params.role!;

      if (params.role == 'loader' && params.statusChecker2 != 'completed') {
        role = 'check2';
      } else if (params.role == 'deliver') {
        role = 'delivery';
      }

      debugPrint(formData.fields.toString());
      debugPrint(formData.files.toString());

      final response = await dioClient.post(
        ApiEndpoints.pendingOrder(role),
        data: formData,
      );
      // response = await dioClient.testPost(
      //   ApiEndpoints.pendingOrder(role),
      //   data: formData,
      //   headers: {
      //     'Accept': 'application/json',
      //     'Content-Type': 'application/json',
      //     'Authorization':
      //         'Bearer rIi8tWhmfJl4OCwQKq0e7VlGNmx5SjNMWGxneG9DeGpYQ1NxY1RNTHByYVRtQ0hadUJlNjlPeHFpSXlPbVd4YzNWdE9nczZ4Z2FPTGI0T1RPZXZLKy9OVlRJUnkxczV0TXVndTBzdTNCZnY1U2p2VzFPUXgxNzBObmJLbjJVWk14OG5neDhOY0JxYnlRVHdiTlVLM2l2czh5YStqWGdlKzgzek1wNWIrZU9RTGhMTUlzT0wzVDJXWGxTNFQzMDZCMWZBcURYV2pYcGFoUmhtZlFuOG1EbUEvcUxRRFp6OEdlTjZ1UGtYZ1VLY2tvMXFIRllrOVhLSlNjUVE9',
      //   },
      // );

      // debugPrint('Data Pending Order Remote DataSource: ${response.data}');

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
  Future<ResponseModelBasic> pendingOrderDriver(ParamsTroubleRIT params) async {
    try {
      // final testDio = Dio(
      //   BaseOptions(
      //     baseUrl: ApiEndpoints.baseUrl,
      //     connectTimeout: const Duration(seconds: 30),
      //     receiveTimeout: const Duration(seconds: 30),
      //     responseType: ResponseType.plain,
      //   ),
      // );

      String jenisTrouble = 'satuan';

      if (params.troubleRIT == EnumTroubleRIT.tolak) {
        jenisTrouble = 'tolak';
      }

      final formData = FormData.fromMap({
        'no_rit': params.noRIT,
        'tanggal_rit': params.tanggalRIT,
        'invoice': params.invoicePO,
        'desc': params.desc,
        'jenis_trouble': jenisTrouble,
        'lat': params.lat,
        'long': params.long,
        if (params.images.isNotEmpty)
          'file1': await MultipartFile.fromFile(
            params.images[0].path,
            filename: 'file1.webp', // ⬅️ selalu tambahkan filename
          ),
        // Collection if: hanya masuk ke map kalau kondisi true
        if (params.images.length > 1)
          'file2': await MultipartFile.fromFile(
            params.images[1].path,
            filename: 'file2.webp',
          ),
      });

      // final data = {
      //   'invoice': params.invoicePO,
      //   'desc': params.desc,
      //   'jenis_trouble': jenisTrouble,
      //   'lat': params.lat,
      //   'long': params.long,
      // };

      // debugPrint('📤 TROUBLE FIELDS: ${formData.fields}');
      // debugPrint('📤 TROUBLE FILES: ${formData.files.map((e) => e.key)}');

      // debugPrint('========== TEST REQUEST ==========');

      // for (final field in formData.fields) {
      //   debugPrint('FIELD ${field.key} = ${field.value}');
      // }

      // for (final file in formData.files) {
      //   debugPrint('FILE ${file.key} = ${file.value.filename}');
      // }

      // debugPrint('==================================');

      // debugPrint('Data Pending Order Remote DataSource: ${formData.fields}');

      final response = await dioClient.post(
        ApiEndpoints.trouble,
        data: formData,
      );

      debugPrint('========== RESPONSE ==========');
      debugPrint('STATUS: ${response.statusCode}');
      debugPrint('CONTENT TYPE: ${response.headers['content-type']}');
      debugPrint('DATA: ${response.data}');
      debugPrint('==============================');

      // debugPrint('📥 STATUS: ${response.statusCode}');
      // debugPrint('📥 DATA: ${response.data}');

      // debugPrint(
      //   'Response Pending Order Remote DataSource: ${response.statusCode}',
      // );

      // debugPrint('Data Pending Order Remote DataSource: ${response.data}');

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
      // debugPrint(
      //   'Data Pending Order Remote DataSource Dio: ${e.response?.data}',
      // );
      debugPrint('========== RAW DIO ERROR ==========');
      debugPrint('TYPE: ${e.type}');
      debugPrint('MESSAGE: ${e.message}');
      debugPrint('ERROR: ${e.error}');
      debugPrint('STATUS: ${e.response?.statusCode}');
      debugPrint('RESPONSE: ${e.response?.data}');
      debugPrint('URI: ${e.requestOptions.uri}');
      debugPrint('HEADERS: ${e.requestOptions.headers}');
      debugPrint('===================================');

      throw HandleDioExceptions().handleDioError(e);
    } catch (e, stackTrace) {
      debugPrint('Data Pending Order Remote DataSource Catch: $e');
      debugPrint('❌ ERROR TYPE: ${e.runtimeType}');
      debugPrint('❌ ERROR: $e');

      if (e is DioException) {
        debugPrint('❌ DIO TYPE: ${e.type}');
        debugPrint('❌ DIO MESSAGE: ${e.message}');
        debugPrint('❌ DIO ERROR: ${e.error}');
        debugPrint('❌ DIO RESPONSE: ${e.response}');
        debugPrint('❌ STATUS CODE: ${e.response?.statusCode}');
        debugPrint('❌ RESPONSE DATA: ${e.response?.data}');
        debugPrint('❌ RESPONSE HEADERS: ${e.response?.headers}');
        debugPrint('❌ REQUEST OPTIONS: ${e.requestOptions.uri}');
      }

      debugPrint('❌ STACKTRACE: $stackTrace');
      throw ServerException(message: '$e');
    }
  }

  // Pertama kali Driver sampai di Customer Foto Armada & Foto Toko
  @override
  Future<ResponseModelBasic> firstArriveCustomer(
    ParamsEndingOrder params,
  ) async {
    try {
      String nameFile = 'file';
      final imagesTransportation =
          params.imagesDriver?.imagesTransportation ?? [];
      final imagesMerchant = params.imagesDriver?.imagesMerchant ?? [];

      final formData = FormData.fromMap({
        'invoice': params.invoice,
        'desc': params.desc,
        'lat': params.lat,
        'long': params.long,
        'date_draft': params.dateDraft,
        if (imagesTransportation.isNotEmpty)
          '${nameFile}1': await MultipartFile.fromFile(
            imagesTransportation[0].path,
            filename: '${nameFile}1.webp', // ⬅️ selalu tambahkan filename
          ),
        // Collection if: hanya masuk ke map kalau kondisi true
        if (imagesMerchant.isNotEmpty)
          '${nameFile}2': await MultipartFile.fromFile(
            imagesMerchant[0].path,
            filename: '${nameFile}2.webp',
          ),
      });

      String apiUrl = ApiEndpoints.arriveFirstCustomer;

      if (params.isDriverCollector == true) {
        apiUrl = ApiEndpoints.arriveFirstCustomerDriverCollector;
      }

      debugPrint(apiUrl);
      debugPrint(formData.fields.toString());
      debugPrint(formData.files.toString());

      // throw ServerException(message: 'Test Post', statusCode: 500);

      final response = await dioClient.post(apiUrl, data: formData);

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
  Future<ResponseModelBasic> firstArriveCollector(
    ParamsEndingOrder params,
  ) async {
    try {
      final imagesTransportation = params.images ?? [];
      final imagesMerchant = params.imagesDriver?.imagesMerchant ?? [];

      final formData = FormData.fromMap({
        'no_rute': params.noRoute,
        'nota_rute': params.notaRoute,
        'pdrp_id': params.idDetail,
        'id_transaksi': params.invoice,
        'id_piutang': params.idPiutang,
        'lat': params.lat,
        'long': params.long,
        if (imagesTransportation.isNotEmpty)
          'file_toko': await MultipartFile.fromFile(
            imagesTransportation[0].path,
            filename: 'file_toko.webp',
          ),
        if (imagesMerchant.isNotEmpty)
          'file_tagihan': await MultipartFile.fromFile(
            imagesMerchant[0].path,
            filename: 'file_tagihan.webp',
          ),
      });

      debugPrint(formData.fields.toString());
      debugPrint(formData.files.toString());

      // throw ServerException(message: 'Test Post', statusCode: 500);

      final response = await dioClient.post(
        ApiEndpoints.arriveCollector,
        data: formData,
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
  Future<ResponseModelBasic> paymentCollector(ParamsEndingOrder params) async {
    try {
      final paymentStatus = params.paymentStatus ?? false;
      final imagesPayment = params.imagesPayment ?? [];

      final formData = FormData.fromMap({
        'status_pembayaran': paymentStatus,
        'no_rute': params.noRoute,
        'nota_rute': params.notaRoute,
        'pdrp_id': params.idDetail,
        'id_transaksi': params.invoice,
        'id_piutang': params.idPiutang,
        'lat': params.lat,
        'long': params.long,
      });

      if (paymentStatus) {
        formData.fields.addAll([
          MapEntry('jenis_pembayaran', params.paymentMethod ?? ''),
          MapEntry('nominal', params.paymentNominal ?? ''),
        ]);
        if (imagesPayment.isNotEmpty) {
          formData.files.addAll([
            MapEntry(
              'file_bukti',
              await MultipartFile.fromFile(
                imagesPayment[0].path,
                filename: 'file_bukti.webp',
              ),
            ),
          ]);
        }
      } else {
        formData.fields.addAll([
          MapEntry('catatan_khusus', params.desc ?? ''),
          MapEntry('catatan_kustomer', params.paymentNoteCustomer ?? ''),
        ]);
      }

      debugPrint(formData.fields.toString());
      debugPrint(formData.files.toString());

      // throw ServerException(message: 'Test Post', statusCode: 500);

      final response = await dioClient.post(
        AppRole.isDriver
            ? ApiEndpoints.driverPaymentCollector
            : ApiEndpoints.paymentCollector,
        data: formData,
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

  // Setelah Foto Armada & Foto Toko, Driver mengisikan data untuk pembayaran, ada foto semua barang yang sampai, foto serah terima dan jenis pembayaran
  @override
  Future<ResponseModelBasic> arriveAllItem(ParamsEndingOrder params) async {
    try {
      String nameFile = 'file';
      final imagesAllItem = params.imagesDriver?.imagesAllItem ?? [];

      debugPrint('Send Media File List All Item: ${imagesAllItem.length}');

      final formData = FormData.fromMap({
        'invoice': params.invoice,
        'desc': params.desc,
        'lat': params.lat,
        'long': params.long,
        if (imagesAllItem.isNotEmpty)
          '${nameFile}1': await MultipartFile.fromFile(
            imagesAllItem[0].path,
            filename: '${nameFile}1.webp', // ⬅️ selalu tambahkan filename
          ),
        // Collection if: hanya masuk ke map kalau kondisi true
        if (imagesAllItem.length > 1)
          '${nameFile}2': await MultipartFile.fromFile(
            imagesAllItem[1].path,
            filename: '${nameFile}2.webp',
          ),
      });

      String apiUrl = ApiEndpoints.arriveItemCustomer;

      final response = await dioClient.post(apiUrl, data: formData);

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

  // Setelah foto semua barang yang sampai, mengisikan foto serah terima
  @override
  Future<ResponseModelBasic> arriveImageHandover(
    ParamsEndingOrder params,
  ) async {
    try {
      String nameFile = 'file';
      final imagesHandover = params.imagesDriver?.imagesHandover ?? [];

      final formData = FormData.fromMap({
        'invoice': params.invoice,
        'desc': params.desc,
        'lat': params.lat,
        'long': params.long,
        if (imagesHandover.isNotEmpty)
          '${nameFile}1': await MultipartFile.fromFile(
            imagesHandover[0].path,
            filename: '${nameFile}1.webp', // ⬅️ selalu tambahkan filename
          ),
        // Collection if: hanya masuk ke map kalau kondisi true
        if (imagesHandover.length > 1)
          '${nameFile}2': await MultipartFile.fromFile(
            imagesHandover[1].path,
            filename: '${nameFile}2.webp',
          ),
      });

      String apiUrl = ApiEndpoints.arriveHandoverCustomer;

      final response = await dioClient.post(apiUrl, data: formData);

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

  // Setelah foto serah terima, mengisikan jenis pembayaran
  @override
  Future<ResponseModelBasic> arrivePaymentCustomer(
    ParamsEndingOrder params,
  ) async {
    try {
      String nameFile = 'file';
      final imagesPayment = params.imagesDriver?.imagesPayment ?? [];

      final formData = FormData.fromMap({
        'invoice': params.invoice,
        'desc': params.desc,
        'lat': params.lat,
        'long': params.long,
        'payment_type': params.paymentMethod,
        'payment_nominal': params.paymentNominal,
        if (imagesPayment.isNotEmpty)
          '${nameFile}1': await MultipartFile.fromFile(
            imagesPayment[0].path,
            filename: '${nameFile}1.webp', // ⬅️ selalu tambahkan filename
          ),
        // Collection if: hanya masuk ke map kalau kondisi true
        if (imagesPayment.length > 1)
          '${nameFile}2': await MultipartFile.fromFile(
            imagesPayment[1].path,
            filename: '${nameFile}2.webp',
          ),
      });

      // debugPrint('Data Ending Order Remote DataSource: ${formData.fields}');
      // debugPrint('Data Ending Order Remote DataSource: ${formData.files}');

      // throw ServerException(message: '500 TEST ERROR');

      String apiUrl = ApiEndpoints.arrivePaymentCustomer;

      final response = await dioClient.post(apiUrl, data: formData);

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
  Future<ResponseModelGetPaymentMethod> getPaymentMethod() async {
    try {
      String apiUrl = ApiEndpoints.getPaymentMethod;

      final response = await dioClient.get('$apiUrl?q=');

      // debugPrint('Data Ending Order Remote DataSource: ${response.data}');

      if (response.statusCode == 200 ||
          response.statusCode == 201 ||
          response.data != null) {
        return ResponseModelGetPaymentMethod.fromMap(response.data);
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
}
