import 'package:get/get.dart';

import '../features/detail_order/data/repositories/detail_order_repository_impl.dart';
import '../features/detail_order/domain/repositories/detail_order_repository.dart';
import '../features/ending_order/data/repositories/ending_order_repository_impl.dart';
import '../features/ending_order/domain/repositories/ending_order_repository.dart';
import '../features/home/data/repositories/home_repository_impl.dart';
import '../features/home/domain/repositories/home_repository.dart';
import '../features/list_order/data/repositories/list_order_repository_impl.dart';
import '../features/list_order/domain/repositories/list_order_repository.dart';
import '../features/list_order_history/data/repositories/list_order_repository_impl.dart';
import '../features/list_order_history/domain/repositories/list_history_order_repository.dart';
import '../features/login/data/repositories/login_repository_impl.dart';
import '../features/login/domain/repositories/login_repository.dart';
import '../features/rit_information/data/repositories/rit_repository_impl.dart';
import '../features/rit_information/domain/repositories/rit_repository.dart';
import '../features/scan_product/data/repositories/scan_product_repository_impl.dart';
import '../features/scan_product/domain/repositories/scan_product_repository.dart';
import '../modules/data/repositories/app/app_repository_impl.dart';
import '../modules/data/repositories/auth/auth_repository_impl.dart';
import '../modules/data/repositories/collector/collector_repository_impl.dart';
import '../modules/data/repositories/driver/driver_repository_impl.dart';
import '../modules/data/repositories/master/master_repository_impl.dart';
import '../modules/data/repositories/retur/retur_repository_impl.dart';
import '../modules/data/repositories/rit/rit_repository_impl.dart';
import '../modules/data/repositories/scan/scan_repository_impl.dart';
import '../modules/data/repositories/transactions/transaction_repository_impl.dart';
import '../modules/data/repositories/users/user_repository_impl.dart';

void injectionRepository() {
  // ---------------------------------------------------------
  // LOGIN REPOSITORY
  // ---------------------------------------------------------
  Get.lazyPut<LoginRepository>(
    () => LoginRepositoryImpl(Get.find()),
    fenix: true,
  );

  // ---------------------------------------------------------
  // HOME REPOSITORY
  // ---------------------------------------------------------
  Get.lazyPut<HomeRepository>(
    () => HomeRepositoryImpl(Get.find()),
    fenix: true,
  );

  // ---------------------------------------------------------
  // LIST ORDER REPOSITORY
  // ---------------------------------------------------------
  Get.lazyPut<ListOrderRepository>(
    () => ListOrderRepositoryImpl(Get.find()),
    fenix: true,
  );

  // ---------------------------------------------------------
  // LIST ORDER HISTORY REPOSITORY
  // ---------------------------------------------------------
  Get.lazyPut<ListHistoryOrderRepository>(
    () => ListHistoryOrderRepositoryImpl(Get.find()),
    fenix: true,
  );

  // ---------------------------------------------------------
  // DETAIL ORDER REPOSITORY
  // ---------------------------------------------------------
  Get.lazyPut<DetailOrderRepository>(
    () => DetailOrderRepositoryImpl(Get.find()),
    fenix: true,
  );

  // ---------------------------------------------------------
  // ENDING ORDER REPOSITORY
  // ---------------------------------------------------------
  Get.lazyPut<EndingOrderRepository>(
    () => EndingOrderRepositoryImpl(Get.find(), Get.find()),
    fenix: true,
  );

  // ---------------------------------------------------------
  // RIT REPOSITORY
  // ---------------------------------------------------------
  Get.lazyPut<RitRepository>(() => RitRepositoryImpl(Get.find()), fenix: true);

  // ---------------------------------------------------------
  // SCAN PRODUCT REPOSITORY
  // ---------------------------------------------------------
  Get.lazyPut<ScanProductRepository>(
    () => ScanProductRepositoryImpl(Get.find()),
    fenix: true,
  );

  // ---------------------------------------------------------
  // NEW IMPLEMENTASI API
  // ---------------------------------------------------------

  // ---------------------------------------------------------
  // AUTH REPOSITORY
  // ---------------------------------------------------------
  Get.lazyPut<AuthRepository>(
    () => AuthRepositoryImpl(Get.find(), Get.find()),
    fenix: true,
  );

  // ---------------------------------------------------------
  // USER REPOSITORY
  // ---------------------------------------------------------
  Get.lazyPut<UserRepository>(
    () => UserRepositoryImpl(Get.find(), Get.find()),
    fenix: true,
  );

  // ---------------------------------------------------------
  // APP REPOSITORY
  // ---------------------------------------------------------
  Get.lazyPut<AppRepository>(
    () => AppRepositoryImpl(Get.find(), Get.find()),
    fenix: true,
  );

  // ---------------------------------------------------------
  // RIT REPOSITORY
  // ---------------------------------------------------------
  Get.lazyPut<RitNewRepository>(
    () => RitNewRepositoryImpl(Get.find(), Get.find()),
    fenix: true,
  );

  // ---------------------------------------------------------
  // TRANSACTION REPOSITORY
  // ---------------------------------------------------------
  Get.lazyPut<TransactionRepository>(
    () => TransactionRepositoryImpl(Get.find(), Get.find(), Get.find()),
    fenix: true,
  );

  // ---------------------------------------------------------
  // SCAN REPOSITORY
  // ---------------------------------------------------------
  Get.lazyPut<ScanRepository>(
    () => ScanRepositoryImpl(Get.find(), Get.find()),
    fenix: true,
  );

  // ---------------------------------------------------------
  // RETUR REPOSITORY
  // ---------------------------------------------------------
  Get.lazyPut<ReturRepository>(
    () => ReturRepositoryImpl(Get.find(), Get.find()),
    fenix: true,
  );

  // ---------------------------------------------------------
  // DRIVER REPOSITORY
  // ---------------------------------------------------------
  Get.lazyPut<DriverRepository>(
    () => DriverRepositoryImpl(Get.find(), Get.find()),
    fenix: true,
  );

  // ---------------------------------------------------------
  // COLLECTOR REPOSITORY
  // ---------------------------------------------------------
  Get.lazyPut<CollectorRepository>(
    () => CollectorRepositoryImpl(Get.find(), Get.find()),
    fenix: true,
  );

  // ---------------------------------------------------------
  // FILTER REPOSITORY
  // ---------------------------------------------------------
  Get.lazyPut<MasterRepository>(
    () => MasterRepositoryImpl(Get.find(), Get.find()),
    fenix: true,
  );
}
