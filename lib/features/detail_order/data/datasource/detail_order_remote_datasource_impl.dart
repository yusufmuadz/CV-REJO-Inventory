import 'package:cv_rejo/features/detail_order/data/models/response_model_detail_order.dart';
import 'package:cv_rejo/features/detail_order/data/models/response_model_basic.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../../../../core/error/dio_exceptions.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/middlewares/app_role.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../../list_order/domain/params/take_it_param.dart';
import '../../../scan_product/data/models/response_model_post_item_product.dart';
import '../../../scan_product/domain/params/post_product_param.dart';
import '../../domain/params/add_assistant_param.dart';
import '../../domain/params/get_detail_param.dart';
import 'detail_order_remote_datasource.dart';

class DetailOrderRemoteDataSourceImpl implements DetailOrderRemoteDataSource {
  final DioClient dioClient;

  DetailOrderRemoteDataSourceImpl(this.dioClient);

  @override
  Future<ResponseModelDetailOrder> fetchTransaction(
    ParamsGetDetail params,
  ) async {
    try {
      String apiUrl = ApiEndpoints.getDetailTransaction(params.invoice);

      if (AppRole.isCollector) {
        apiUrl = ApiEndpoints.getDetailTransactionCollector(params.idDetail);
      }

      final response = await dioClient.get(apiUrl);

      // debugPrint('Data Detail Order Remote DataSource: ${response.data}');

      if (response.statusCode == 200 ||
          response.statusCode == 201 ||
          response.data != null) {
        return ResponseModelDetailOrder.fromMap(response.data);
      } else {
        throw ServerException(
          message: response.data['message'],
          statusCode: response.statusCode ?? 500,
        );
      }
    } on DioException catch (e) {
      throw HandleDioExceptions().handleDioError(e);
    } catch (e, stackTrace) {
      debugPrint('Error: $e, StackTrace: $stackTrace');
      throw ServerException(message: '$e');
    }
  }

  // @override
  // Future<ResponseModelBasic> pendingSO(ParamsPendingSO params) async {
  //   try {
  //     final response = await dioClient.put(
  //       ApiEndpoints.pendingSO,
  //       data: {"invoice": params.invoice},
  //     );

  //     // debugPrint('Data Pending SO Remote DataSource: ${response.data}');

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

  @override
  Future<ResponseModelPostItemProduct> postItemProduct(
    ParamsPostProduct params,
  ) async {
    try {
      final formData = FormData.fromMap({
        'barcode': params.barcode,
        'invoice': params.invoice,
        'qty': params.qty,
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
      }

      String apiEndpoint = ApiEndpoints.saveQty(role);

      if (params.role == 'deliver') {
        apiEndpoint = ApiEndpoints.saveQtyDriver;
      }

      // debugPrint(
      //   'Data POST Item Product Remote DataSource: Barcode ${params.barcode}\nInvoice ${params.invoice}\nQty ${params.qty}\nRole ${params.role}',
      // );

      final response = await dioClient.post(apiEndpoint, data: formData);
      // response = await dioClient.testPost(
      //   apiEndpoint,
      //   data: formData,
      //   headers: {
      //     'Accept': 'application/json',
      //     'Content-Type': 'application/json',
      //     'Authorization':
      //         'Bearer ReVQ8OOgAQXRqvSv1hG1QlRPSXR1YWczQXRwYnN0bVBTTFJES2E3Tm5aY29KNkZGU0JqRXV4NWJNaGRzR3YxM3hyN2Fnb21aZ25UMFREYW9uS1VFdlNwQ2srdE5XSjdDbzFWdDF2TWJQdEY3MU1CbFdZQ3VJSE9WQWFlOFFmT1IxOEtWRXgzZmZrQ0lhMS9LZzNNSjVFRi9kM00wM0JRR0RHb202WDNFV3FEcGtsckc0YXJjUlVUNDZmd1U0KzIweXBlZGZ4ZnpObjRneEQ3Yg==',
      //   },
      // );

      // debugPrint('Data POST Item Product Remote DataSource: ${response.data}');

      if (response.statusCode == 200 ||
          response.statusCode == 201 ||
          response.data != null) {
        return ResponseModelPostItemProduct.fromMap(response.data);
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
  Future<ResponseModelBasic> takeItTransactionDriver(
    ParamsAddAssistant params,
  ) async {
    debugPrint('Invoice Params: ${params.invoice}');

    try {
      final Map<String, dynamic> requestData = {
        "invoice": params.invoice.toString().trim(), // Trim untuk hapus spasi
      };

      final response = await dioClient.post(
        ApiEndpoints.takeItTransactionDriver,
        contentType: Headers.formUrlEncodedContentType,
        data: requestData,
      );

      // debugPrint('Data Take It Transaction Driver Remote DataSource: ${response.data}');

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
  Future<ResponseModelBasic> takeItTransaction(ParamsTakeIt params) async {
    try {
      String role = params.role;

      if (params.role == 'loader' && params.statusChecker2 != 'completed') {
        role = 'check2';
      }

      final response = await dioClient.put(
        ApiEndpoints.takeItTransaction(role),
        data: {"invoice": params.invoice},
      );

      // debugPrint('Data Take It Transaction Remote DataSource: ${response.data}');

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
}
