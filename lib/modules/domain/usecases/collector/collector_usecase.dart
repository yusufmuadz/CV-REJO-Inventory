import '../../../../core/error/failures.dart';
import '../../../../core/result/result_custom.dart';
import '../../../../features/list_order/domain/entities/list_order_entity.dart';
import '../../../../features/rit_information/domain/entities/rit_entity.dart';
import '../../../../features/rit_information/domain/entities/route_collector_entity.dart';
import '../../../../features/rit_information/domain/params/get_collector_transaction_param.dart';
import '../../../../features/rit_information/domain/params/post_rit_param.dart';
import '../../../data/repositories/collector/collector_repository_impl.dart';

class CollectorUseCase {
  final CollectorRepository repository;

  CollectorUseCase(this.repository);

  Future<ResultCustom<Failure, List<RouteCollectorEntity>>>
  callGetRouteCollector() {
    return repository.getRouteCollector();
  }

  Future<ResultCustom<Failure, List<OrderEntity>>> callGetInvCollector({
    required ParamsGetCollectorTransaction param,
  }) {
    return repository.getInvCollector(param);
  }

  Future<ResultCustom<Failure, RitEntity>> callSimpanDataCollector({
    required ParamsRit param,
  }) {
    return repository.simpanDataCollector(param);
  }
}
