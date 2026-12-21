import 'package:cv_rejo/features/home/domain/entities/home_entity.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/result/result_custom.dart';
import '../../../detail_order/domain/entities/basic_entity.dart';
import '../../../list_order/domain/entities/list_order_entity.dart';
import '../../../list_order/domain/entities/rit_list_entity.dart';
import '../../../list_order/domain/params/get_rit_param.dart';
import '../../../list_order/domain/params/get_transaction_param.dart';
import '../../../scan_product/domain/entities/post_item_product_entity.dart';
import '../../../scan_product/domain/params/post_product_param.dart';
import '../entities/bbm_entity.dart';
import '../params/isi_bbm_param.dart';

abstract class HomeRepository {
  Future<ResultCustom<Failure, List<OrderEntity>>> getTransaction(
    ParamsGetTransaction params,
  );
  Future<ResultCustom<Failure, List<RitListEntity>>> getRit(ParamGetRIT param);
  Future<ResultCustom<Failure, HomeEntity>> getHomeData();
  Future<ResultCustom<Failure, BasicEntity>> postIsiBbm(ParamsIsiBbm params);
  Future<ResultCustom<Failure, PostItemProductEntity>> postItemProductTest(
    ParamsPostProduct params,
  );
  Future<ResultCustom<Failure, List<BbmEntity>>> getBbm(
    ParamsGetTransaction params,
  );
}
