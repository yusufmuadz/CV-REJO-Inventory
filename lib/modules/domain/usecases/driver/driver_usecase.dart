import '../../../../core/error/failures.dart';
import '../../../../core/result/result_custom.dart';
import '../../../../features/detail_order/domain/entities/basic_entity.dart';
import '../../../../features/detail_order/domain/params/add_assistant_param.dart';
import '../../../../features/home/domain/params/isi_bbm_param.dart';
import '../../../../features/rit_information/domain/entities/rit_entity.dart';
import '../../../../features/rit_information/domain/params/post_rit_param.dart';
import '../../../data/repositories/driver/driver_repository_impl.dart';

class DriverUseCase {
  final DriverRepository repository;

  DriverUseCase(this.repository);

  Future<ResultCustom<Failure, RitEntity>> callSimpanDataDriver({
    required ParamsRit param,
  }) {
    return repository.simpanDataDriver(param);
  }

  Future<ResultCustom<Failure, BasicEntity>> callSimpanIsiBBM({
    required ParamsIsiBbm param,
  }) {
    return repository.simpanIsiBBM(param);
  }

  Future<ResultCustom<Failure, BasicEntity>> callSimpanUbahDriver({
    required ParamsAddAssistant param,
  }) {
    return repository.simpanUbahDriver(param);
  }
}
