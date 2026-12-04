import 'package:dio/dio.dart';
import 'package:intl/intl.dart';

import '../../../../core/helpers/multipart_extension.dart';
import '../../../../core/helpers/multipart_helper.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../features/detail_order/data/models/response_model_basic.dart';
import '../../../../features/detail_order/domain/params/add_assistant_param.dart';
import '../../../../features/home/domain/params/isi_bbm_param.dart';
import '../../../../features/rit_information/domain/params/post_rit_param.dart';
import '../../../helpers/api_request_handler.dart';

part 'methods/driver_simpan_data_methods.dart';
part 'methods/driver_isi_bbm_methods.dart';
part 'methods/driver_switch_methods.dart';

// ======== INDUK DATASOURCE ========
abstract class DriverRemoteDataSource {
  Future<ResponseModelBasic> simpanDataDriver(ParamsRit param);
  Future<ResponseModelBasic> simpanIsiBBM(ParamsIsiBbm param);
  Future<ResponseModelBasic> simpanUbahDriver(ParamsAddAssistant param);
}

// ======== CHILD DATASOURCE ========
class DriverRemoteDataSourceImpl implements DriverRemoteDataSource {
  final DioClient dioClient;
  final ApiRequestHandler apiRequest;

  DriverRemoteDataSourceImpl(this.dioClient, this.apiRequest);

  // ============ POST SIMPAN DATA KEBERANGKATAN & HANDOVER DRIVER ============
  @override
  Future<ResponseModelBasic> simpanDataDriver(ParamsRit param) async {
    return _postSimpanDataDriver(param);
  }

  // ============ POST SIMPAN ISI BBM DRIVER ============
  @override
  Future<ResponseModelBasic> simpanIsiBBM(ParamsIsiBbm param) async {
    return _postSimpanIsiBBM(param);
  }

  // ============ POST SIMPAN UBAH DRIVER ============
  @override
  Future<ResponseModelBasic> simpanUbahDriver(ParamsAddAssistant param) async {
    return _postSwitchDriver(param);
  }
}
