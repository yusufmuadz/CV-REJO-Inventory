import '../../../../core/error/failures.dart';
import '../../../../core/result/result_custom.dart';
import '../../../../features/detail_order/domain/entities/basic_entity.dart';
import '../../../../features/detail_order/domain/params/add_assistant_param.dart';
import '../../../../features/home/domain/params/isi_bbm_param.dart';
import '../../../../features/rit_information/domain/entities/rit_entity.dart';
import '../../../../features/rit_information/domain/params/post_rit_param.dart';
import '../../../helpers/repository_request_handler.dart';
import '../../datasource/driver/driver_datasource_impl.dart';

// ============ INDUK REPOSITORY ============
abstract class DriverRepository {
  Future<ResultCustom<Failure, RitEntity>> simpanDataDriver(ParamsRit param);
  Future<ResultCustom<Failure, BasicEntity>> simpanIsiBBM(ParamsIsiBbm param);
  Future<ResultCustom<Failure, BasicEntity>> simpanUbahDriver(
    ParamsAddAssistant param,
  );
}

// ============ CHILD REPOSITORY ============
class DriverRepositoryImpl implements DriverRepository {
  DriverRemoteDataSource dataSource;
  RepositoryRequestHandler request;

  DriverRepositoryImpl(this.dataSource, this.request);

  // ============ POST SIMPAN DATA KEBERANGKATAN & HANDOVER DRIVER ============
  @override
  Future<ResultCustom<Failure, RitEntity>> simpanDataDriver(
    ParamsRit param,
  ) async {
    return request.execute(
      request: () => dataSource.simpanDataDriver(param),
      mapper: (response) => RitEntity(list: []),
    );
  }

  // ============ POST SIMPAN ISI BBM DRIVER ============
  @override
  Future<ResultCustom<Failure, BasicEntity>> simpanIsiBBM(
    ParamsIsiBbm param,
  ) async {
    return request.execute(
      request: () => dataSource.simpanIsiBBM(param),
      mapper: (response) =>
          BasicEntity(status: response.status, message: response.message),
    );
  }

  // ============ POST SIMPAN UBAH DRIVER ============
  @override
  Future<ResultCustom<Failure, BasicEntity>> simpanUbahDriver(
    ParamsAddAssistant param,
  ) async {
    return request.execute(
      request: () => dataSource.simpanUbahDriver(param),
      mapper: (response) =>
          BasicEntity(status: response.status, message: response.message),
    );
  }
}
