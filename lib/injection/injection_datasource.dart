import 'package:get/get.dart';

import '../features/detail_order/data/datasource/detail_order_remote_datasource.dart';
import '../features/detail_order/data/datasource/detail_order_remote_datasource_impl.dart';
import '../features/ending_order/data/datasource/ending_order_remote_datasource.dart';
import '../features/ending_order/data/datasource/ending_order_remote_datasource_impl.dart';
import '../features/home/data/datasource/home_remote_datasource.dart';
import '../features/home/data/datasource/home_remote_datasource_impl.dart';
import '../features/list_order/data/datasource/list_order_remote_datasource.dart';
import '../features/list_order/data/datasource/list_order_remote_datasource_impl.dart';
import '../features/list_order_history/data/datasource/list_history_order_remote_datasource.dart';
import '../features/list_order_history/data/datasource/list_history_order_remote_datasource_impl.dart';
import '../features/login/data/datasource/login_remote_datasource.dart';
import '../features/login/data/datasource/login_remote_datasource_impl.dart';
import '../features/rit_information/data/datasource/rit_remote_datasource.dart';
import '../features/rit_information/data/datasource/rit_remote_datasource_impl.dart';
import '../features/scan_product/data/datasource/scan_product_remote_datasource.dart';
import '../features/scan_product/data/datasource/scan_product_remote_datasource_impl.dart';
import '../modules/data/datasource/app/app_datasource_impl.dart';
import '../modules/data/datasource/auth/auth_datasource_impl.dart';
import '../modules/data/datasource/collector/collector_datasource_impl.dart';
import '../modules/data/datasource/driver/driver_datasource_impl.dart';
import '../modules/data/datasource/master/master_datasource_impl.dart';
import '../modules/data/datasource/retur/retur_datasource_impl.dart';
import '../modules/data/datasource/rit/rit_datasource_impl.dart';
import '../modules/data/datasource/scan/scan_datasource_impl.dart';
import '../modules/data/datasource/transaction/transaction_datasource_impl.dart';
import '../modules/data/datasource/user/user_datasource_impl.dart';

void injectionDataSource() {
  // ---------------------------------------------------------
  // LOGIN DATASOURCE
  // ---------------------------------------------------------
  Get.lazyPut<LoginRemoteDataSource>(
    () => LoginRemoteDataSourceImpl(Get.find()),
    fenix: true,
  );

  // ---------------------------------------------------------
  // HOME DATASOURCE
  // ---------------------------------------------------------
  Get.lazyPut<HomeRemoteDataSource>(
    () => HomeRemoteDataSourceImpl(Get.find(), Get.find()),
    fenix: true,
  );

  // ---------------------------------------------------------
  // LIST ORDER DATASOURCE
  // ---------------------------------------------------------
  Get.lazyPut<ListOrderRemoteDataSource>(
    () => ListOrderRemoteDataSourceImpl(Get.find()),
    fenix: true,
  );

  // ---------------------------------------------------------
  // LIST ORDER HISTORY DATASOURCE
  // ---------------------------------------------------------
  Get.lazyPut<ListHistoryOrderRemoteDataSource>(
    () => ListHistoryOrderRemoteDataSourceImpl(Get.find()),
    fenix: true,
  );

  // ---------------------------------------------------------
  // DETAIL ORDER DATASOURCE
  // ---------------------------------------------------------
  Get.lazyPut<DetailOrderRemoteDataSource>(
    () => DetailOrderRemoteDataSourceImpl(Get.find()),
    fenix: true,
  );

  // ---------------------------------------------------------
  // ENDING ORDER DATASOURCE
  // ---------------------------------------------------------
  Get.lazyPut<EndingOrderRemoteDataSource>(
    () => EndingOrderRemoteDataSourceImpl(Get.find()),
    fenix: true,
  );

  // ---------------------------------------------------------
  // RIT DATASOURCE
  // ---------------------------------------------------------
  Get.lazyPut<RitRemoteDataSource>(
    () => RitRemoteDataSourceImpl(Get.find(), Get.find()),
    fenix: true,
  );

  // ---------------------------------------------------------
  // SCAN PRODUCT DATASOURCE
  // ---------------------------------------------------------
  Get.lazyPut<ScanProductRemoteDataSource>(
    () => ScanProductRemoteDataSourceImpl(Get.find()),
    fenix: true,
  );

  // ---------------------------------------------------------
  // NEW IMPLEMENTASI API
  // ---------------------------------------------------------

  // ---------------------------------------------------------
  // AUTH DATASOURCE
  // ---------------------------------------------------------

  Get.lazyPut<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(Get.find(), Get.find()),
    fenix: true,
  );

  // ---------------------------------------------------------
  // USER DATASOURCE
  // ---------------------------------------------------------

  Get.lazyPut<UserRemoteDataSource>(
    () => UserRemoteDataSourceImpl(Get.find(), Get.find()),
    fenix: true,
  );

  // ---------------------------------------------------------
  // APP DATASOURCE
  // ---------------------------------------------------------
  Get.lazyPut<AppRemoteDataSource>(
    () => AppRemoteDataSourceImpl(Get.find(), Get.find()),
    fenix: true,
  );

  // ---------------------------------------------------------
  // RIT DATASOURCE
  // ---------------------------------------------------------
  Get.lazyPut<RitNewRemoteDataSource>(
    () => RitNewRemoteDataSourceImpl(Get.find(), Get.find()),
    fenix: true,
  );

  // ---------------------------------------------------------
  // TRANSACTION DATASOURCE
  // ---------------------------------------------------------
  Get.lazyPut<TransactionRemoteDataSource>(
    () => TransactionRemoteDataSourceImpl(Get.find(), Get.find()),
    fenix: true,
  );

  // ---------------------------------------------------------
  // SCAN DATASOURCE
  // ---------------------------------------------------------
  Get.lazyPut<ScanRemoteDataSource>(
    () => ScanRemoteDataSourceImpl(Get.find(), Get.find()),
    fenix: true,
  );

  // ---------------------------------------------------------
  // RETUR DATASOURCE
  // ---------------------------------------------------------
  Get.lazyPut<ReturRemoteDataSource>(
    () => ReturRemoteDataSourceImpl(Get.find(), Get.find()),
    fenix: true,
  );

  // ---------------------------------------------------------
  // DRIVER DATASOURCE
  // ---------------------------------------------------------
  Get.lazyPut<DriverRemoteDataSource>(
    () => DriverRemoteDataSourceImpl(Get.find(), Get.find()),
    fenix: true,
  );

  // ---------------------------------------------------------
  // COLLECTOR DATASOURCE
  // ---------------------------------------------------------
  Get.lazyPut<CollectorRemoteDataSource>(
    () => CollectorRemoteDataSourceImpl(Get.find(), Get.find()),
    fenix: true,
  );

  // ---------------------------------------------------------
  // FILTER DATASOURCE
  // ---------------------------------------------------------
  Get.lazyPut<MasterRemoteDataSource>(
    () => MasterRemoteDataSourceImpl(Get.find(), Get.find()),
    fenix: true,
  );
}
