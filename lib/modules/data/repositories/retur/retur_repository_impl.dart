import '../../../../core/error/failures.dart';
import '../../../../core/result/result_custom.dart';
import '../../../../features/home/domain/entities/home_entity.dart';
import '../../../../features/list_order/domain/params/get_transaction_param.dart';
import '../../../../features/rit_information/domain/entities/content_order_retur_entity.dart';
import '../../../../features/rit_information/domain/entities/rit_entity.dart';
import '../../../../features/rit_information/domain/params/post_save_retur_param.dart';
import '../../../domain/entities/app/version_entity.dart';
import '../../../helpers/repository_request_handler.dart';
import '../../datasource/retur/retur_datasource_impl.dart';

// ============ INDUK REPOSITORY ============
abstract class ReturRepository {
  Future<ResultCustom<Failure, List<ContentOrderReturEntity>>>
  getTransactionRetur(ParamsGetTransaction param);
  Future<ResultCustom<Failure, RitEntity>> simpanRetur(
    ParamsPostSaveRetur param,
  );
}

// ============ CHILD REPOSITORY ============
class ReturRepositoryImpl implements ReturRepository {
  ReturRemoteDataSource dataSource;
  RepositoryRequestHandler request;

  ReturRepositoryImpl(this.dataSource, this.request);

  // ============ GET CHECK TRANSACTION RETUR ============
  @override
  Future<ResultCustom<Failure, List<ContentOrderReturEntity>>>
  getTransactionRetur(ParamsGetTransaction param) async {
    return request.execute(
      request: () => dataSource.getTransactionRetur(param),
      mapper: (response) => response.data!.toEntity(),
    );
  }

  // ============ POST SIMPAN PRODUCT RETUR ============
  @override
  Future<ResultCustom<Failure, RitEntity>> simpanRetur(
    ParamsPostSaveRetur param,
  ) async {
    return request.execute(
      request: () => dataSource.simpanRetur(param),
      mapper: (response) => RitEntity(list: []),
    );
  }
}
