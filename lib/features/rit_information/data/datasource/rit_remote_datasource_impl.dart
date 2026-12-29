import 'dart:convert';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

import '../../../../core/error/dio_exceptions.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/helpers/storage_image_path_helper.dart';
import '../../../../core/helpers/multipart_extension.dart';
import '../../../../core/helpers/multipart_helper.dart';
import '../../../../core/middlewares/app_role.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/services/aws_image_service.dart';
import '../../../detail_order/data/models/response_model_basic.dart';
import '../../../list_order/data/models/response_model_get_transaction_all.dart';
import '../../../list_order/domain/params/get_transaction_param.dart';
import '../../domain/params/get_collector_transaction_param.dart';
import '../../domain/params/post_save_retur_param.dart';
import '../../domain/params/post_sorting_sisipan.dart';
import '../../domain/params/trouble_rit_param.dart';
import '../../domain/params/post_rit_param.dart';
import '../../presentation/controllers/enums/enum_rit.dart';
import '../models/response_model_get_orders_retur.dart';
import '../models/response_model_get_route_collector.dart';
import 'rit_remote_datasource.dart';

class RitRemoteDataSourceImpl implements RitRemoteDataSource {
  final DioClient dioClient;
  final AwsStorageService awsStorageService;

  RitRemoteDataSourceImpl(this.dioClient, this.awsStorageService);

  @override
  Future<ResponseModelBasic> postSaveDataDriver(ParamsRit params) async {
    try {
      String date = params.dateRit;

      if (date.isNotEmpty) {
        date = DateFormat('yyyy-MM-dd').format(DateTime.parse(date));
        debugPrint('Date HandOver: $date');
      }

      FormData formData;

      debugPrint('========== POST SAVE DATA DRIVER ==========');

      // debugPrint('IMAGE FRONT TRUCK: ${params.frontTruckImage?.path}');

      if (AppRole.isCollector) {
        formData = FormData.fromMap({
          'no_rute': params.routeRit,
          'nota_rute': params.notaRoute,
          'lat': params.lat,
          'long': params.long,
          'km': params.km,
          'file_kilometer': await params.kmImage.multipart,
          if (params.frontTruckImage?.path.isNotEmpty ?? false)
            'file_depan': await MultipartHelper.fromNullableXFile(
              params.frontTruckImage,
            ),
          if (params.leftTruckImage?.path.isNotEmpty ?? false)
            'file_kiri': await MultipartHelper.fromNullableXFile(
              params.leftTruckImage,
            ),
          if (params.rightTruckImage?.path.isNotEmpty ?? false)
            'file_kanan': await MultipartHelper.fromNullableXFile(
              params.rightTruckImage,
            ),
          if (params.backTruckImage?.path.isNotEmpty ?? false)
            'file_belakang': await MultipartHelper.fromNullableXFile(
              params.backTruckImage,
            ),
          if (params.invoiceImages != null)
            'file_dokumen': await MultipartHelper.fromNullableXFile(
              params.invoiceImages?[0],
            ),
        });
      } else {
        formData = FormData.fromMap({
          'nama_penerima': params.recipient,
          'rit': params.rit,
          'tanggal_rit': date,
          'km': params.km,
          if (params.isRitAdaPenagihan == true) 'lat': params.lat,
          if (params.isRitAdaPenagihan == true) 'long': params.long,
          'foto_km': await params.kmImage.multipart,
          'foto_truck_depan': await MultipartHelper.fromNullableXFile(
            params.frontTruckImage,
          ),
          'foto_truck_kiri': await MultipartHelper.fromNullableXFile(
            params.leftTruckImage,
          ),
          'foto_truck_kanan': await MultipartHelper.fromNullableXFile(
            params.rightTruckImage,
          ),
          'foto_truck_belakang': await MultipartHelper.fromNullableXFile(
            params.backTruckImage,
          ),
          'foto_truck_overall': await MultipartHelper.fromNullableXFile(
            params.overAllTruckImage,
          ),
          'foto_truck_tangki': await MultipartHelper.fromNullableXFile(
            params.tankTruckImage,
          ),
          'foto_truck_sj': await MultipartHelper.fromNullableXFile(
            params.travelDocImage,
          ),
          'foto_truck_uang': await MultipartHelper.fromNullableXFile(
            params.pocketImage,
          ),
          if (params.isArriveOffice == true) 'tanggal_rit': params.dateRit,
          if (params.isArriveOffice == true)
            'foto_bukti_tf': await MultipartHelper.fromNullableXFile(
              params.receiptMoneyImage,
            ),
          if (params.isArriveOffice == true)
            'foto_kotak_berkas': await MultipartHelper.fromNullableXFile(
              params.fileBoxImage,
            ),
        });
      }

      String apiUrl = ApiEndpoints.saveDataDriver;

      if (AppRole.isCollector) {
        apiUrl = ApiEndpoints.saveDataCollector;
      }

      if (AppRole.isDriver && params.isRitAdaPenagihan == true) {
        apiUrl = ApiEndpoints.saveDataDriverPenagihan;
      }

      if (params.isArriveOffice == true) {
        apiUrl = ApiEndpoints.arriveAtOffice;

        if (AppRole.isCollector) {
          apiUrl = ApiEndpoints.arriveAtOfficeCollector;
        }

        if (AppRole.isDriver && params.isRitAdaPenagihan == true) {
          apiUrl = ApiEndpoints.arriveAtOfficeDriverCollector;
        }
      }

      // debugPrint(apiUrl);
      // debugPrint('isRitAdaPenagihan => ${params.isRitAdaPenagihan}');
      // debugPrint('isArriveOffice => ${params.isArriveOffice}');
      debugPrint(formData.fields.toString());
      debugPrint(formData.files.toString());

      // throw ServerException(message: 'Test Post', statusCode: 500);

      final response = await dioClient.post(
        apiUrl,
        data: formData,
        contentType: Headers.multipartFormDataContentType,
      );

      // debugPrint('Data RIT Transaction Remote DataSource: ${response.data}');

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
  Future<ResponseModelBasic> postCancelRIT(ParamsTroubleRIT params) async {
    try {
      String? date = params.tanggalRIT;

      if (date.isNotEmpty) {
        date = DateFormat('yyyy-MM-dd').format(DateTime.parse(date));
      }

      final formData = FormData.fromMap({
        'no_rit': params.noRIT,
        'tanggal_rit': date,
        'desc': params.desc,
        'jenis_trouble': params.troubleRIT,
        'lat': params.lat,
        'long': params.long,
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

      final response = await dioClient.post(
        ApiEndpoints.trouble,
        data: formData,
      );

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
  Future<ResponseModelBasic> postSaveSortingSisipanDriver(
    ParamsPostSortingSisipan params,
  ) async {
    try {
      String date = params.dateRit;

      if (date.isNotEmpty) {
        date = DateFormat('yyyy-MM-dd').format(DateTime.parse(date));
      }

      // Ubah list menjadi format string: "['01SL20200800112', '01SL20200800113', ...]"
      String formattedArrayString =
          "[${params.noInvoices.map((e) => "'$e'").join(', ')}]";

      final Map<String, dynamic> requestData = {
        'district': params.noRit,
        'date_rit': date,
        'array_urutan': formattedArrayString,
      };

      // debugPrint(requestData.toString());

      // throw ServerException(message: 'Test Post', statusCode: 500);

      final response = await dioClient.post(
        ApiEndpoints.saveSortingSisipan,
        contentType: Headers.formUrlEncodedContentType,
        data: requestData,
        // headers: {
        //   'Accept': 'application/json',
        //   'Content-Type': 'application/json',
        //   'Authorization':
        //       'Bearer qKUaHggXv9qO/tzRcBc0UFpyK3RNRVZIZWlIU256azhYTDJaTFNsUk02WDdZbHY0UDNLb2hncnBQUmQyQjlTaU0rcC9laVFZVVVobkFIOE8xR2xWdmxVdlhSdmg0SldHVk01QnBIcld4ekFxalcyendpSkRzUW5KcHNRelhwckFUSUk1Q0dlZENvbWptaG1rWkZhVEh6bzZRb1g1K3gzcE5oa0dUUWFTRnhqMUxwcGp2THNaeG5GWHJRVFM5WHgzczdGS2NpdWl6NDBiWEh5cw==',
        // },
      );

      // debugPrint('Data RIT Transaction Remote DataSource: ${response.data}');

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
  Future<ResponseModelBasic> postSaveRetur(ParamsPostSaveRetur params) async {
    try {
      debugPrint(
        '========== POST RETUR ${params.isTidakTerkait == true ? 'TIDAK TERKAIT' : 'TERKAIT'} ==========',
      );
      final itemsRetur = params.itemOrderList;

      String dataReturJson;

      if (params.isTidakTerkait == true) {
        dataReturJson = jsonEncode(
          itemsRetur.map((element) => element.toJsonTidakTerkait()).toList(),
        );
      } else {
        dataReturJson = jsonEncode(
          itemsRetur.map((element) => element.toJson()).toList(),
        );
      }

      // String formattedArrayString =
      //     "[${params.noInvoices.map((e) => "'$e'").join(', ')}]";

      debugPrint('Data Retur: $dataReturJson');

      final formData = FormData.fromMap({
        'invoice': params.invoice,
        'keterangan': params.description,
        'data_retur': dataReturJson,
        if (params.isTidakTerkait == true) 'nama_cust': params.customerName,
        if (params.isTidakTerkait == true) 'nama_toko': params.marketName,
        if (params.isTidakTerkait == true) 'alamat_toko': params.marketAddress,
        'foto1': await MultipartHelper.fromNullableXFile(
          params.mediaFileList[0],
        ),
        if (params.mediaFileList.length > 1)
          'foto2': await MultipartHelper.fromNullableXFile(
            params.mediaFileList[1],
          ),
      });

      String apiEndpoint = ApiEndpoints.postRetur;

      if (params.isTidakTerkait == true) {
        apiEndpoint = ApiEndpoints.postReturTidakTerkait;
      }

      // debugPrint(formData.fields.toString());
      // debugPrint(formData.files.toString());
      // debugPrint('Data Retur: $dataReturJson');
      // throw ServerException(message: 'Test Post', statusCode: 500);

      final response = await dioClient.post(
        apiEndpoint,
        data: formData,
        contentType: Headers.multipartFormDataContentType,
      );

      // debugPrint('Data RIT Transaction Remote DataSource: ${response.data}');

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
  Future<ResponseModelBasic> saveHandoverCollector(ParamsRit params) async {
    try {
      debugPrint('========== POST SAVE HANDOVER COLLECTOR ==========');

      // final now = DateTime.now();
      // String twoDigits(int value) => value.toString().padLeft(2, '0');

      // final timestamp =
      //     '${now.year}-${twoDigits(now.month)}-${twoDigits(now.day)} '
      //     '${twoDigits(now.hour)}:${twoDigits(now.minute)}:${twoDigits(now.second)}';

      // final prefix =
      //     '/kolektorpulang/$timestamp-${params.routeRit}-${params.notaRoute}';

      final frontTruckImage = params.frontTruckImage;
      final leftTruckImage = params.leftTruckImage;
      final rightTruckImage = params.rightTruckImage;
      final backTruckImage = params.backTruckImage;

      final formData =
          // await createDepartureFormData(
          //   awsStorage: awsStorageService,
          //   params: params,
          // );
          FormData.fromMap({
            'no_rute': params.routeRit,
            'nota_rute': params.notaRoute,
            'lat': params.lat,
            'long': params.long,
            'penerima_berkas': params.recipient,
            'km': params.km,
            'file_kilometer': await params.kmImage.multipart,
            'file_dokumen': await MultipartHelper.fromNullableXFile(
              params.travelDocImage,
            ),
            if (frontTruckImage?.path.isNotEmpty ?? false)
              'file_depan': await MultipartHelper.fromNullableXFile(
                frontTruckImage,
              ),
            if (leftTruckImage?.path.isNotEmpty ?? false)
              'file_kiri': await MultipartHelper.fromNullableXFile(
                leftTruckImage,
              ),
            if (rightTruckImage?.path.isNotEmpty ?? false)
              'file_kanan': await MultipartHelper.fromNullableXFile(
                rightTruckImage,
              ),
            if (backTruckImage?.path.isNotEmpty ?? false)
              'file_belakang': await MultipartHelper.fromNullableXFile(
                backTruckImage,
              ),
            if (params.fileBuktiBayar?.path.isNotEmpty ?? false)
              'file_bukti': await MultipartHelper.fromNullableXFile(
                params.fileBuktiBayar,
              ),
            if (params.fileBoxImage?.path.isNotEmpty ?? false)
              'file_kotak_berkas': await MultipartHelper.fromNullableXFile(
                params.fileBoxImage,
              ),
          });

      debugPrint(formData.fields.toString());
      debugPrint(formData.files.toString());

      // throw ServerException(message: 'Test Post', statusCode: 500);

      final response = await dioClient.post(
        ApiEndpoints.arriveAtOfficeCollector, // arriveAtOfficeCollectorTest
        data: formData,
        contentType: Headers.multipartFormDataContentType,
      );

      // debugPrint('Data RIT Transaction Remote DataSource: ${response.data}');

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
  Future<ResponseModelGetTransactionAll> getOrders(
    ParamsGetTransaction params,
  ) async {
    String? date = params.dateRit;

    if (date != null) {
      if (date.isNotEmpty) {
        date = DateFormat('yyyy-MM-dd').format(DateTime.parse(date));
      }
    }

    try {
      Map<String, String> body = {
        if (params.limit != null) 'limit': '${params.limit}',
        if (params.page != null) 'page': '${params.page}',
        if (params.q != null) 'q': '${params.q}',
        if (params.sort != null) 'sort': '${params.sort}',
        if (params.district != null) 'district': '${params.district}',
        if (params.filter != null) 'filter': '${params.filter}',
        if (params.courier != null) 'courier': '${params.courier?.join(',')}',
        if (params.dateRit != null) 'date_rit': '$date',
      };

      String queryString = Uri(queryParameters: body).query;

      String url = 'all';

      if (params.pastRit == true) {
        url = 'past';
      }

      String endPoint = '${ApiEndpoints.fetchTransactionAll(url)}?$queryString';

      if (params.isSisipan == true) {
        // Untuk mendapatkan semua PO tanpa Pagination
        endPoint = '${ApiEndpoints.fetchTransactionSisipan}?$queryString';
      }

      final response = await dioClient.get(endPoint);

      // debugPrint('Data Home Get Transaction Remote DataSource: ${response.data}');

      if (response.statusCode == 200 ||
          response.statusCode == 201 ||
          response.data != null) {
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
  Future<ResponseModelGetOrdersRetur> getOrdersRetur(
    ParamsGetTransaction params,
  ) async {
    try {
      Map<String, String> body = {'invoice': params.noInvoice ?? ''};

      String queryString = Uri(queryParameters: body).query;

      final response = await dioClient.get(
        '${ApiEndpoints.getItemOrder}?$queryString',
      );

      if (response.statusCode == 200 ||
          response.statusCode == 201 ||
          response.data != null) {
        return ResponseModelGetOrdersRetur.fromMap(response.data);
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
  Future<ResponseModelGetRouteCollector> getRouteCollector() async {
    try {
      final response = await dioClient.get(ApiEndpoints.getRouteCollector);

      // debugPrint('Data Home Get Transaction Remote DataSource: ${response.data}');

      if (response.statusCode == 200 ||
          response.statusCode == 201 ||
          response.data != null) {
        return ResponseModelGetRouteCollector.fromMap(response.data);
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
  Future<ResponseModelGetTransactionAll> getInvCollector(
    ParamsGetCollectorTransaction params,
  ) async {
    try {
      Map<String, String> body = {'no_rute': '${params.noRoute}'};

      String queryString = Uri(queryParameters: body).query;

      String endPoint = '${ApiEndpoints.getInvCollector}?$queryString';

      final response = await dioClient.get(endPoint);

      // debugPrint('Data Home Get Transaction Remote DataSource: ${response.data}');

      if (response.statusCode == 200 ||
          response.statusCode == 201 ||
          response.data != null) {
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

  // Future<FormData> createDepartureFormData({
  //   required AwsStorageService awsStorage,
  //   required ParamsRit params,
  // }) async {
  //   // Satu directory untuk semua foto keberangkatan
  //   final directory = StoragePathHelper.generateDirectoryCollector(
  //     routeRit: params.routeRit ?? '',
  //     notaRoute: params.notaRoute ?? '',
  //   );

  //   // Upload foto dan kembalikan path AWS
  //   Future<String?> uploadIfExists(XFile? file) async {
  //     if (file == null || file.path.isEmpty) return null;

  //     final objectKey = '$directory/${StoragePathHelper.generateFileName()}';

  //     return awsStorage.uploadImage(
  //       file: file,
  //       uploadUrl: uploadUrl,
  //       fileKey: fileKey,
  //       publicUrl: publicUrl,
  //     );
  //   }

  //   // Upload seluruh foto secara berurutan

  //   // Kelompok 1: maksimal 3 upload bersamaan
  //   final results1 = await Future.wait([
  //     uploadIfExists(params.frontTruckImage),
  //     uploadIfExists(params.leftTruckImage),
  //     uploadIfExists(params.rightTruckImage),
  //   ]);

  //   // Kelompok 2: maksimal 3 upload bersamaan
  //   final results2 = await Future.wait([
  //     uploadIfExists(params.backTruckImage),
  //     uploadIfExists(params.kmImage),
  //     uploadIfExists(params.travelDocImage),
  //   ]);

  //   // Kelompok 3: maksimal 2 upload bersamaan
  //   final results3 = await Future.wait([
  //     uploadIfExists(params.fileBuktiBayar),
  //     uploadIfExists(params.fileBoxImage),
  //   ]);

  //   // Ambil hasil upload sesuai urutan
  //   final frontTruckImage = results1[0];
  //   final leftTruckImage = results1[1];
  //   final rightTruckImage = results1[2];

  //   final backTruckImage = results2[0];
  //   final kmImage = results2[1];
  //   final travelDocImage = results2[2];

  //   final paymentImage = results3[0];
  //   final boxImage = results3[1];

  //   // Kirim data keberangkatan ke API utama
  //   return FormData.fromMap({
  //     'no_rute': params.routeRit,
  //     'nota_rute': params.notaRoute,
  //     'lat': params.lat,
  //     'long': params.long,
  //     'penerima_berkas': params.recipient,
  //     'km': params.km,

  //     'file_kilometer': kmImage,
  //     'file_dokumen': travelDocImage,

  //     if (frontTruckImage != null) 'file_depan': frontTruckImage,

  //     if (leftTruckImage != null) 'file_kiri': leftTruckImage,

  //     if (rightTruckImage != null) 'file_kanan': rightTruckImage,

  //     if (backTruckImage != null) 'file_belakang': backTruckImage,

  //     if (paymentImage != null) 'file_bukti': paymentImage,

  //     if (boxImage != null) 'file_kotak_berkas': boxImage,
  //   });
  // }

  // @override
  // Future<ResponseModelBasic> postArriveOfficeDriver(ParamsRit params) async {
  //   try {
  //     final formData = FormData.fromMap({
  //       'rit': params.rit,
  //       'tanggal_rit': params.dateRit,
  //       'km': params.km,
  //       'foto_km': params.kmImage,
  //       'foto_truck_depan': params.frontTruckImage,
  //       'foto_truck_kiri': params.leftTruckImage,
  //       'foto_truck_kanan': params.rightTruckImage,
  //       'foto_truck_belakang': params.backTruckImage,
  //       // 'foto_truck_overall': params.overAllTruckImage,
  //       'foto_truck_tangki': params.tankTruckImage,
  //       'foto_truck_sj': params.travelDocImage,
  //       'foto_truck_uang': params.pocketImage,
  //       'foto_bukti_tf': params.receiptMoneyImage,
  //       'foto_kotak_berkas': params.fileBoxImage,
  //     });

  //     final response = await dioClient.post(
  //       ApiEndpoints.arriveAtOffice,
  //       data: formData,
  //     );

  //     // debugPrint('Data RIT Transaction Remote DataSource: ${response.data}');

  //     if (response.statusCode == 200 ||
  //         response.statusCode == 201 ||
  //         response.data != null) {
  //       return ResponseModelBasic.fromMap(response.data);
  //     } else {
  //       throw ServerException(
  //         message: response.data['message'],
  //         statusCode: response.statusCode ?? 500,
  //       );
  //     }
  //   } on DioException catch (e) {
  //     throw HandleDioExceptions().handleDioError(e);
  //   } catch (e) {
  //     throw ServerException(message: '$e');
  //   }
  // }
}
