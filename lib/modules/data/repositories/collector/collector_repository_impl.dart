import '../../../../core/error/failures.dart';
import '../../../../core/result/result_custom.dart';
import '../../../../features/list_order/domain/entities/list_order_entity.dart';
import '../../../../features/rit_information/domain/entities/rit_entity.dart';
import '../../../../features/rit_information/domain/entities/route_collector_entity.dart';
import '../../../../features/rit_information/domain/params/get_collector_transaction_param.dart';
import '../../../../features/rit_information/domain/params/post_rit_param.dart';
import '../../../helpers/repository_request_handler.dart';
import '../../datasource/collector/collector_datasource_impl.dart';

// ============ INDUK REPOSITORY ============
abstract class CollectorRepository {
  Future<ResultCustom<Failure, List<RouteCollectorEntity>>> getRouteCollector();
  Future<ResultCustom<Failure, List<OrderEntity>>> getInvCollector(
    ParamsGetCollectorTransaction param,
  );
  Future<ResultCustom<Failure, RitEntity>> simpanDataCollector(ParamsRit param);
}

// ============ CHILD REPOSITORY ============
class CollectorRepositoryImpl implements CollectorRepository {
  CollectorRemoteDataSource dataSource;
  RepositoryRequestHandler request;

  CollectorRepositoryImpl(this.dataSource, this.request);

  // ============ GET LIST ROUTE PENUGASAN COLLECTOR ============
  @override
  Future<ResultCustom<Failure, List<RouteCollectorEntity>>>
  getRouteCollector() async {
    return request.execute(
      request: () => dataSource.getRouteCollector(),
      mapper: (response) => response.data!.toEntity(),
    );
  }

  // ============ GET LIST SJ/INVOICE COLLECTOR ============
  @override
  Future<ResultCustom<Failure, List<OrderEntity>>> getInvCollector(
    ParamsGetCollectorTransaction param,
  ) async {
    return request.execute(
      request: () => dataSource.getInvCollector(param),
      mapper: (response) => response.data!.toEntity(),
    );
  }

  // ============ POST SIMPAN KEBERANGKATAN & HANDOVER COLLECTOR ============
  @override
  Future<ResultCustom<Failure, RitEntity>> simpanDataCollector(
    ParamsRit param,
  ) async {
    return request.execute(
      request: () => dataSource.simpanDataCollector(param),
      mapper: (response) => RitEntity(list: []),
    );
  }
}
