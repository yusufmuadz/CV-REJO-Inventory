import 'package:cv_rejo/core/middlewares/app_role.dart';
import 'package:cv_rejo/features/home/domain/usecases/get_home_usecase.dart';
import 'package:cv_rejo/routes/app_pages.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../../../core/services/cache_service.dart';
import '../../../../core/services/dialog_service.dart';
import '../../../../core/services/location_stream_service.dart';
import '../../../../core/services/route_stack_service.dart';
import '../../../../modules/domain/usecases/app/app_usecase.dart';
import 'home_bbm_controller.dart';
import 'home_collector_controller.dart';
import 'home_driver_offline_controller.dart';
import 'home_page_controller.dart';
import 'home_profile_controller.dart';
import 'home_retur_controller.dart';
import 'home_rit_controller.dart';
import 'home_rit_sisipan_controller.dart';
import 'home_tracking_driver_controller.dart';
import 'home_transactions_controller.dart';

class HomeController extends GetxController with WidgetsBindingObserver {
  final GetHomeUseCase homeUseCase;
  final AppUseCase appUseCase;

  HomeController({required this.homeUseCase, required this.appUseCase});

  final isLoading = false.obs;

  final dialogService = Get.find<DialogService>();
  final cacheService = Get.find<CacheService>();
  final pageController = PageController(initialPage: 0);
  final tabIndex = 0.obs;
  late GlobalKey<ScaffoldState> scaffoldKey;

  late final RouteStackService routeStackService;

  final searchController = TextEditingController();

  final rit = ''.obs;
  final colorRit = ''.obs;
  final tanggalRit = ''.obs;
  final routeRit = ''.obs;
  final notaRoute = ''.obs;
  final isRitToday = false.obs;

  final cacheSize = '0 B'.obs;

  final isKeyboardOpen = false.obs;

  late final HomeTransactionsController homeTransactionsController;
  late final HomeRITController homeRITController;
  late final HomePageController homePageController;
  late final HomeProfileController homeProfileController;
  late final HomeTrackingDriverController homeTrackingDriverController;
  late final HomeReturController homeReturController;
  late final HomeBbmController homeBbmController;
  late final HomeCollectorController homeCollectorController;
  late final HomeRitSisipanController homeRitSisipanController;
  late final HomeDriverOfflineController homeDriverOfflineController;

  final locationStreamService = Get.find<LocationStreamService>();

  @override
  void onInit() {
    super.onInit();
    homeTransactionsController = Get.find<HomeTransactionsController>();
    homeRITController = Get.find<HomeRITController>();
    homePageController = Get.find<HomePageController>();
    homeProfileController = Get.find<HomeProfileController>();
    homeTrackingDriverController = Get.find<HomeTrackingDriverController>();
    homeReturController = Get.find<HomeReturController>();
    homeBbmController = Get.find<HomeBbmController>();
    homeCollectorController = Get.find<HomeCollectorController>();
    routeStackService = Get.find<RouteStackService>();
    homeRitSisipanController = Get.find<HomeRitSisipanController>();
    // homeDriverOfflineController = Get.find<HomeDriverOfflineController>();

    // if (AppRole.isDriver) {
    scaffoldKey = GlobalKey<ScaffoldState>();
    // }

    debugPrint('HOME CONTROLLER INIT: ${hashCode}');
  }

  @override
  void onReady() {
    super.onReady();
    if (!isLoading.value) _initializeAllData();

    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeMetrics() {
    final bottomInset = WidgetsBinding
        .instance
        .platformDispatcher
        .views
        .first
        .viewInsets
        .bottom;

    isKeyboardOpen.value = bottomInset > 0;
  }

  @override
  void onClose() {
    super.onClose();
    pageController.dispose();
    searchController.dispose();
    locationStreamService.stopTracking();
    isLoading.value = false;

    debugPrint('HOME CONTROLLER CLOSE: ${hashCode}');
    // debugPrintStack(label: '🔥 HOME CLOSE STACK', maxFrames: 15);

    WidgetsBinding.instance.removeObserver(this);
  }

  Future<void> startLocation() async {
    try {
      await locationStreamService.startTracking();
    } catch (e) {
      debugPrint('Location Error: $e');
    }
  }

  Future<Position?> getDriverLocation() async {
    try {
      return await locationStreamService.getLatestPosition(
        maxAge: const Duration(seconds: 15),
        maxAccuracy: 50,
        timeout: const Duration(seconds: 8),
      );
    } catch (e) {
      debugPrint('Get Location Error: $e');
      return null;
    }
  }

  void onRefreshTransaction() {
    if (isLoading.value) return;
    _initializeAllData();
  }

  void _initializeAllData() {
    getLocalRit();
    homeTransactionsController.getHomeData();
    // homeTransactionsController.getOrder(isRefresh: true);
  }

  getLocalRit() {
    rit.value = GetStorage().read('city') ?? '';
    colorRit.value = GetStorage().read('colorRit') ?? '';
    tanggalRit.value = GetStorage().read('tanggalRit') ?? '';
    routeRit.value = GetStorage().read('routeRit') ?? '';
    notaRoute.value = GetStorage().read('notaRoute') ?? '';
    isRitToday.value = GetStorage().read('isRitToday') ?? false;

    debugPrint('RIT Storage: $rit');
    debugPrint('RIT Storage Color: $colorRit');
    debugPrint('RIT Storage Tanggal: $tanggalRit');
    debugPrint('RIT Storage Route: $routeRit');
    debugPrint('RIT Storage Nota: $notaRoute');
    debugPrint('RIT Storage isRitToday: $isRitToday');
  }

  void getCacheSize(int index) async {
    if ((AppRole.isDriver && index < 3) || (!AppRole.isDriver && index != 1)) {
      return;
    }

    if (AppRole.isChecker2 && index != 3) return;
    // Di dalam State management (misal: GetX atau Provider)
    int currentSize = await cacheService.getCacheSize();
    cacheSize.value = cacheService.formatSize(currentSize);
  }

  void clearCache() async {
    await cacheService.clearAllCache();
    await Future.delayed(
      const Duration(milliseconds: 500),
    ); // Beri jeda 0.5 detik
    getCacheSize(tabIndex.value);
    Get.back();
    dialogService.showSuccessSnackbar('Berhasil Menghapus Cache');
  }

  void routeToSortingPO() {
    // getLocalRit();

    // if (rit.value.isNotEmpty) {
    //   Get.toNamed(
    //     Routes.RIT_INFORMATION,
    //     arguments: {
    //       // 'invoice': invoice,
    //       'city': rit.value,
    //       'colorRit': colorRit.value,
    //       'tanggalRit': tanggalRit.value,
    //       'routeRit': routeRit.value,
    //       'routeFrom': 'home',
    //       'isRitToday': true,
    //       'isSisipan': true,
    //     },
    //   );
    //   return;
    // }

    Get.toNamed(
      Routes.LIST_ORDER,
      arguments: {'routeFrom': 'home', 'isRitToday': true, 'isSisipan': true},
    );
  }

  void routeToChangeDriver() {
    Get.toNamed(
      Routes.LIST_ORDER,
      arguments: {
        'routeFrom': 'home',
        'isRitToday': true,
        'isChangeDriver': true,
      },
    );
  }

  void routeTo({bool ritToday = true}) {
    // Get.toNamed(
    //   Routes.DETAIL_ORDER,
    //   arguments: {
    //     'invoice': '01SL20260800566',
    //     'routeFrom': 'listOrder',
    //     'take_it_order': true,
    //     'status_checker2': 'completed',
    //     'status_po': 'ongoing',
    //   },
    // );
    final invoice = GetStorage().read('noInvoice') ?? '';
    // getLocalRit();

    if (AppRole.isDriver && rit.value.isNotEmpty && invoice.isNotEmpty) {
      final statusDriver = GetStorage().read('status_driver') ?? '';

      Get.toNamed(
        Routes.DETAIL_ORDER,
        arguments: {
          'invoice': invoice,
          'routeFrom': 'home',
          'status_driver': statusDriver,
        },
      );
      return;
    }

    if ((ritToday != isRitToday.value) || (rit.isEmpty && routeRit.isEmpty)) {
      // GetStorage().remove('noInvoice');
      GetStorage().remove('city');
      GetStorage().remove('colorRit');
      GetStorage().remove('tanggalRit');
      GetStorage().remove('routeRit');
      GetStorage().remove('notaRoute');
      GetStorage().remove('isAcceptRIT');
      GetStorage().remove('buttonRIT');
      GetStorage().remove('buttonINV');
      GetStorage().remove('buttonEndingDriver');
      GetStorage().remove('ritAdaPenagihan');

      GetStorage().write('isRitToday', ritToday);

      rit.value = '';
      colorRit.value = '';
      tanggalRit.value = '';
      routeRit.value = '';
      notaRoute.value = '';
      isRitToday.value = ritToday;

      debugPrint('CHANGE IS RIT TODAY : ${isRitToday.value}');
    }

    debugPrint('ROUTE RIT: ${routeRit.value}');

    // GetStorage().remove('routeRit');
    // GetStorage().remove('buttonINV');
    // return;

    GetStorage().remove('noInvoice');

    if ((AppRole.isDriver && rit.value.isNotEmpty) || AppRole.isCollector) {
      if (invoice.isNotEmpty) {}

      Get.toNamed(
        Routes.RIT_INFORMATION,
        arguments: {
          'invoice': invoice,
          'city': rit.value,
          'colorRit': colorRit.value,
          'tanggalRit': tanggalRit.value,
          'routeRit': routeRit.value,
          'routeFrom': 'home',
          'notaRoute': notaRoute.value,
          'isRitToday': ritToday,
        },
      );
    } else {
      debugPrint('RIT VALUE : ${rit.value}');
      debugPrint('IS RIT TODAY : ${isRitToday.value}');
      ///// ========== KE HALAMAN LIST RIT/PESANAN =========== /////
      ///// ================== JIKA ADA RIT =================== /////

      Get.toNamed(
        Routes.LIST_ORDER,
        arguments: {
          'routeFrom': 'home',
          'city': rit.value,
          'colorRit': colorRit.value,
          'tanggalRit': tanggalRit.value,
          'routeRit': routeRit.value,
          'isRitToday': ritToday,
        },
      );
    }
  }
}
