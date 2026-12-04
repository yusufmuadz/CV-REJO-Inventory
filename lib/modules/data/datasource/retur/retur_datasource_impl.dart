import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../../core/helpers/multipart_helper.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../features/detail_order/data/models/response_model_basic.dart';
import '../../../../features/list_order/domain/params/get_transaction_param.dart';
import '../../../../features/rit_information/data/models/response_model_get_orders_retur.dart';
import '../../../../features/rit_information/domain/params/post_save_retur_param.dart';
import '../../../helpers/api_request_handler.dart';

// ======== INDUK DATASOURCE ========
abstract class ReturRemoteDataSource {
  Future<ResponseModelGetOrdersRetur> getTransactionRetur(
    ParamsGetTransaction param,
  );
  Future<ResponseModelBasic> simpanRetur(ParamsPostSaveRetur param);
}

// ======== CHILD DATASOURCE ========
class ReturRemoteDataSourceImpl implements ReturRemoteDataSource {
  final DioClient dioClient;
  final ApiRequestHandler apiRequest;

  ReturRemoteDataSourceImpl(this.dioClient, this.apiRequest);

  // ============ GET CHECK TRANSACTION RETUR ============
  @override
  Future<ResponseModelGetOrdersRetur> getTransactionRetur(
    ParamsGetTransaction param,
  ) async {
    return apiRequest.execute<ResponseModelGetOrdersRetur>(
      request: () => dioClient.get(
        ApiEndpoints.getItemOrder,
        queryParameters: {'invoice': param.noInvoice ?? ''},
      ),
      parser: (parser) => ResponseModelGetOrdersRetur.fromMap(parser),
    );
  }

  // ============ POST SIMPAN PRODUCT RETUR ============
  @override
  Future<ResponseModelBasic> simpanRetur(ParamsPostSaveRetur param) async {
    final isTidakTerkait = param.isTidakTerkait == true;

    final dataReturJson = _buildDataReturJson(param);
    final formData = await _buildReturFormData(param, dataReturJson);
    final endpoint = _getReturEndpoint(isTidakTerkait);

    return apiRequest.execute<ResponseModelBasic>(
      request: () => dioClient.post(
        endpoint,
        data: formData,
        contentType: Headers.multipartFormDataContentType,
      ),
      parser: (parser) => ResponseModelBasic.fromMap(parser),
    );
  }

  // ============ ENDPOINT SIMPAN RETUR ============
  String _getReturEndpoint(bool isTidakTerkait) {
    return isTidakTerkait
        ? ApiEndpoints.postReturTidakTerkait
        : ApiEndpoints.postRetur;
  }

  // ============ PARSING DATA SIMPAN RETUR ============
  String _buildDataReturJson(ParamsPostSaveRetur params) {
    final items = params.itemOrderList;

    final data = params.isTidakTerkait == true
        ? items.map((item) => item.toJsonTidakTerkait()).toList()
        : items.map((item) => item.toJson()).toList();

    return jsonEncode(data);
  }

  // ============ FORM DATA SIMPAN RETUR ============
  Future<FormData> _buildReturFormData(
    ParamsPostSaveRetur params,
    String dataReturJson,
  ) async {
    final isTidakTerkait = params.isTidakTerkait == true;
    final images = params.mediaFileList;

    return FormData.fromMap({
      'invoice': params.invoice,
      'keterangan': params.description,
      'data_retur': dataReturJson,

      if (isTidakTerkait) ...{
        'nama_cust': params.customerName,
        'nama_toko': params.marketName,
        'alamat_toko': params.marketAddress,
      },

      'foto1': await MultipartHelper.fromNullableXFile(images[0]),

      if (images.length > 1)
        'foto2': await MultipartHelper.fromNullableXFile(images[1]),
    });
  }
}
