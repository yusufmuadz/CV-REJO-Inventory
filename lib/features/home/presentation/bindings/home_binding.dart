import 'package:cv_rejo/features/home/domain/usecases/get_home_usecase.dart';
import 'package:cv_rejo/features/home/presentation/controllers/home_retur_controller.dart';
import 'package:get/get.dart';

import '../../../../core/services/cache_service.dart';
import '../../../../modules/domain/usecases/app/app_usecase.dart';
import '../../../ending_order/domain/usecases/ending_order_usecase.dart';
import '../../../list_order/domain/usecases/list_order_usecase.dart';
import '../../../rit_information/domain/usecases/rit_usecase.dart';
import '../controllers/home_bbm_controller.dart';
import '../controllers/home_collector_controller.dart';
import '../controllers/home_controller.dart';
import '../controllers/home_page_controller.dart';
import '../controllers/home_profile_controller.dart';
import '../controllers/home_rit_controller.dart';
import '../controllers/home_rit_sisipan_controller.dart';
import '../controllers/home_tracking_driver_controller.dart';
import '../controllers/home_transactions_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CacheService>(() => CacheService());

    Get.lazyPut<HomeController>(
      () => HomeController(
        homeUseCase: Get.find<GetHomeUseCase>(),
        appUseCase: Get.find<AppUseCase>(),
        ritUseCase: Get.find<RitUseCase>(),
      ),
    );

    Get.lazyPut<HomePageController>(() => HomePageController());

    Get.lazyPut<HomeProfileController>(() => HomeProfileController());

    Get.lazyPut<HomeReturController>(
      () => HomeReturController(ritUseCase: Get.find<RitUseCase>()),
    );

    Get.lazyPut<HomeBbmController>(
      () => HomeBbmController(
        homeUseCase: Get.find<GetHomeUseCase>(),
        listOrderUseCase: Get.find<ListOrderUseCase>(),
      ),
    );

    Get.lazyPut<HomeTransactionsController>(
      () => HomeTransactionsController(homeUseCase: Get.find<GetHomeUseCase>()),
    );

    Get.lazyPut<HomeCollectorController>(() => HomeCollectorController());

    Get.lazyPut<HomeRITController>(
      () => HomeRITController(
        homeUseCase: Get.find<GetHomeUseCase>(),
        endingOrderUseCase: Get.find<EndingOrderUseCase>(),
      ),
    );

    Get.lazyPut<HomeTrackingDriverController>(
      () => HomeTrackingDriverController(
        homeUseCase: Get.find<GetHomeUseCase>(),
        listOrderUseCase: Get.find<ListOrderUseCase>(),
      ),
    );

    Get.lazyPut<HomeRitSisipanController>(
      () => HomeRitSisipanController(
        homeUseCase: Get.find<GetHomeUseCase>(),
        listOrderUseCase: Get.find<ListOrderUseCase>(),
      ),
    );
  }
}
