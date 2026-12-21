import '../../../detail_order/data/models/response_model_basic.dart';
import '../../../list_order/data/models/response_model_get_rit.dart';
import '../../../list_order/data/models/response_model_get_transaction_all.dart';
import '../../../list_order/domain/params/get_rit_param.dart';
import '../../../list_order/domain/params/get_transaction_param.dart';
import '../../../scan_product/data/models/response_model_post_item_product.dart';
import '../../../scan_product/domain/params/post_product_param.dart';
import '../../domain/params/isi_bbm_param.dart';
import '../models/response_model_get_home.dart';
import '../models/response_model_get_list_bbm.dart';

abstract class HomeRemoteDataSource {
  Future<ResponseModelGetTransactionAll> fetchTransaction(
    ParamsGetTransaction params,
  );
  Future<ResponseModelGetRit> getRit(ParamGetRIT param);
  Future<ResponseModelGetHome> getHomeData();
  Future<ResponseModelGetListBbm> getBbm(ParamsGetTransaction params);
  Future<ResponseModelBasic> postIsiBbm(ParamsIsiBbm params);
  Future<ResponseModelPostItemProduct> postItemProductTest(
    ParamsPostProduct params,
  );
  // Future<ResponseModelGetRit> getRit(ParamGetRIT param);
}
