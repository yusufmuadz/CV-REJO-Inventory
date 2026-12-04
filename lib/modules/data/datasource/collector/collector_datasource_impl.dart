import 'package:dio/dio.dart';

import '../../../../core/helpers/multipart_extension.dart';
import '../../../../core/helpers/multipart_helper.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../features/detail_order/data/models/response_model_basic.dart';
import '../../../../features/list_order/data/models/response_model_get_transaction_all.dart';
import '../../../../features/rit_information/data/models/response_model_get_route_collector.dart';
import '../../../../features/rit_information/domain/params/get_collector_transaction_param.dart';
import '../../../../features/rit_information/domain/params/post_rit_param.dart';
import '../../../helpers/api_request_handler.dart';

part 'methods/collector_keberangkatan_methods.dart';

// ======== INDUK DATASOURCE ========
abstract class CollectorRemoteDataSource {
  Future<ResponseModelGetRouteCollector> getRouteCollector();
  Future<ResponseModelGetTransactionAll> getInvCollector(
    ParamsGetCollectorTransaction param,
  );
  Future<ResponseModelBasic> simpanDataCollector(ParamsRit param);
}

// ======== CHILD DATASOURCE ========
class CollectorRemoteDataSourceImpl implements CollectorRemoteDataSource {
  final DioClient dioClient;
  final ApiRequestHandler apiRequest;

  CollectorRemoteDataSourceImpl(this.dioClient, this.apiRequest);

  // ============ GET LIST ROUTE PENUGASAN COLLECTOR ============
  @override
  Future<ResponseModelGetRouteCollector> getRouteCollector() async {
    return apiRequest.execute<ResponseModelGetRouteCollector>(
      request: () => dioClient.get(ApiEndpoints.getRouteCollector),
      parser: (parser) => ResponseModelGetRouteCollector.fromMap(parser),
    );
  }

  // ============ GET LIST SJ/INVOICE COLLECTOR ============
  @override
  Future<ResponseModelGetTransactionAll> getInvCollector(
    ParamsGetCollectorTransaction param,
  ) async {
    return apiRequest.execute<ResponseModelGetTransactionAll>(
      request: () => dioClient.get(
        ApiEndpoints.getInvCollector,
        queryParameters: {'no_rute': '${param.noRoute}'},
      ),
      parser: (parser) => ResponseModelGetTransactionAll.fromMap(parser),
    );
  }

  // ============ POST SIMPAN KEBERANGKATAN & HANDOVER COLLECTOR ============
  @override
  Future<ResponseModelBasic> simpanDataCollector(ParamsRit param) async {
    return _postSimpanDataCollector(param);
  }
}
