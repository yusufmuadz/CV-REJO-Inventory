import '../../../../core/error/failures.dart';
import '../../../../core/result/result_custom.dart';
import '../../../../features/list_order/domain/params/get_transaction_param.dart';
import '../../../../features/rit_information/domain/entities/content_order_retur_entity.dart';
import '../../../../features/rit_information/domain/entities/rit_entity.dart';
import '../../../../features/rit_information/domain/params/post_save_retur_param.dart';
import '../../../data/repositories/retur/retur_repository_impl.dart';

class ReturUseCase {
  final ReturRepository repository;

  ReturUseCase(this.repository);

  Future<ResultCustom<Failure, List<ContentOrderReturEntity>>>
  callGetTransactionRetur({required ParamsGetTransaction param}) {
    return repository.getTransactionRetur(param);
  }

  Future<ResultCustom<Failure, RitEntity>> callSimpanRetur({
    required ParamsPostSaveRetur param,
  }) {
    return repository.simpanRetur(param);
  }
}
