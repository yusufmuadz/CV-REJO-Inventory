import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:camera/camera.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/middlewares/app_role.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/services/dialog_service.dart';
import '../../../../core/services/route_stack_service.dart';
import '../../../../routes/app_pages.dart';
import '../../../../shared/rit/shared_input_driver.dart';
import '../../../../utils/loading_custom.dart';
import '../../../detail_order/domain/entities/transportation_entity.dart';
import '../../../ending_order/domain/params/post_ending_order_param.dart';
import '../../../ending_order/domain/usecases/ending_order_usecase.dart';
import '../../../home/presentation/controllers/home_controller.dart';
import '../../../login/domain/entities/user_entity.dart';
import '../../domain/entities/district_entity.dart';
import '../../domain/entities/list_order_entity.dart';
import '../../domain/entities/rit_list_entity.dart';
import '../../domain/usecases/list_order_usecase.dart';
import '../widgets/dialog_list_order/input_assistant_dialog.dart';
import 'get_data_list_controller.dart';
import 'post_data_list_controller.dart';

class ListOrderController extends GetxController {
  final ListOrderUseCase listOrderUseCase;

  ListOrderController({required this.listOrderUseCase});

  final isLoading = false.obs;
  final isLoadingSort = false.obs;
  final isLoadingAssistant = false.obs;
  final isLoadingReason = false.obs;
  final isRouteFrom = ''.obs;
  final dialogService = Get.find<DialogService>();

  late RouteStackService routeStackService;

  final isAddAssistant = false.obs;

  final orders = <OrderEntity>[].obs;
  final currentPage = 1.obs;
  final currentPageDetail = 1.obs;
  final pageIndex = 0.obs;
  final searchController = TextEditingController();
  final pageController = PageController(initialPage: 0);

  final isSelection = false.obs;
  final isSelected = ''.obs;
  final isSortBySelected = 'Urutan'.obs;
  final isStatusSelected = 'All'.obs;
  final isDistrictSelected = ''
      .obs; // DIUBAH JADI RIT DULU NANTI JIKA ADA PERUBAHAN DISINI BUAT JADI KOTA LAGI
  final isRitDetail = ''.obs;
  final listSelected = <dynamic>[].obs;

  final isRitToday = false.obs;
  final isSisipan = false.obs;
  final isChangeDriver = false.obs;
  final pastRitDateSelected = DateTime.now().toString().obs;

  final listDistrict = <DistrictEntity>[].obs;
  final listRit = <RitListEntity>[].obs;

  final colorRit = ''.obs;
  final tanggalRit = ''.obs;
  final getRouteRit = ''.obs;
  final ritAdaPenagihan = false.obs;
  final totalPendingPoRITCheck2 = '0'.obs;

  final reasonPendingRITController = TextEditingController();
  final mediaFileReasonPendingRIT = <XFile>[].obs;

  // final sortByNew = true.obs;

  final loadState = LoadState.initial.obs;
  final loadStateDetailPO = LoadState.initial.obs;

  final driverSelected = ''.obs;
  final assistantSelected = ''.obs;
  final selectTransportation = ''.obs;
  final statusTransportationSelected = 'Internal'.obs;
  final nopolTransportation = ''.obs;

  final extNopolTransporation = TextEditingController();
  final descAssistantController = TextEditingController();

  final listUser = <UserEntity>[].obs;
  final transportations = <TransportationEntity>[].obs;
  final statusTransportations = ['Internal', 'External'].obs;

  final filter = [
    {'id': '0', 'name': 'Terbaru', 'isSelected': true},
    {'id': '1', 'name': 'Terlama', 'isSelected': false},
    {'id': '2', 'name': 'Urutan', 'isSelected': false},
  ].obs;

  final status = [
    {'id': '0', 'name': 'All', 'isSelected': true},
    {'id': '1', 'name': 'Available', 'isSelected': false},
    {'id': '2', 'name': 'Ongoing', 'isSelected': false},
  ].obs;

  final scrollDetailPOController = ScrollController();

  late final HomeController homeController;
  late GetDataListController getDataListController;
  late PostDataListController postDataListController;

  @override
  void onInit() {
    super.onInit();
    routeStackService = Get.find<RouteStackService>();
    homeController = Get.find<HomeController>();
    getDataListController = Get.find<GetDataListController>();
    postDataListController = Get.find<PostDataListController>();

    if (AppRole.isChecker2) {
      scrollDetailPOController.addListener(_onScrollDetailPO);
    }

    final args = Get.arguments;
    if (args != null) {
      isRouteFrom.value = args['routeFrom'] ?? '';
      isDistrictSelected.value = args['city'] ?? '';
      colorRit.value = args['colorRit'] ?? '';
      tanggalRit.value = args['tanggalRit'] ?? '';
      getRouteRit.value = args['routeRit'] ?? '';
      isRitToday.value = args['isRitToday'] ?? false;
      isSisipan.value = args['isSisipan'] ?? false;
      isChangeDriver.value = args['isChangeDriver'] ?? false;

      debugPrint('DATE RIT : ${tanggalRit.value}');

      if (isDistrictSelected.value.isNotEmpty) {
        pageIndex.value = 1;
      }
    }
  }

  @override
  void onReady() {
    super.onReady();
    if (pageIndex.value == 0) {
      debugPrint('List RIT');
      getDataListController.getRit();
    } else {
      debugPrint('List Order');
      getDataListController.getOrder();
    }
  }

  @override
  void onClose() {
    super.onClose();
    isLoading.value = false;
    loadState.value = LoadState.idle;
    scrollDetailPOController.dispose();
    searchController.dispose();
    pageController.dispose();
    reasonPendingRITController.dispose();
    extNopolTransporation.dispose();
    descAssistantController.dispose();
  }

  void afterEnding() {
    if (!Get.isRegistered<RouteStackService>()) {
      debugPrint('Check');
      return;
    }
    routeStackService = Get.find<RouteStackService>();
    getDataListController = Get.find<GetDataListController>();
    postDataListController = Get.find<PostDataListController>();

    if (AppRole.isChecker2) {
      scrollDetailPOController.addListener(_onScrollDetailPO);
    }

    isRouteFrom.value = 'endingOrder';
    isDistrictSelected.value = GetStorage().read('city') ?? '';
    colorRit.value = GetStorage().read('colorRit') ?? '';
    tanggalRit.value = GetStorage().read('tanggalRit') ?? '';
    getRouteRit.value = GetStorage().read('routeRit') ?? '';
    isRitToday.value = GetStorage().read('isRitToday') ?? false;

    debugPrint('DATE RIT : ${tanggalRit.value}');

    if (isDistrictSelected.value.isNotEmpty) {
      pageIndex.value = 1;
    } else {
      pageIndex.value = 0;
    }

    if (pageIndex.value == 0) {
      debugPrint('List RIT');
      getDataListController.getRit(isPashRit: !isRitToday.value);
    } else {
      debugPrint('List Order');
      getDataListController.getOrder(isRefresh: true);
    }
  }

  void onRefreshTransaction() {
    currentPage.value = 1;

    if (pageIndex.value == 0) {
      listRit.clear();
      getDataListController.getRit(isRefresh: true);
    } else {
      orders.clear();
      getDataListController.getOrder(isRefresh: true);
    }
  }

  Future<void> onRefreshDetailPO() async {
    orders.clear();
    await getDataListController.getOrder(isRefresh: true, isDetail: true);
  }

  void onRefreshAssistant() {
    getDataListController.getAssisten();
  }

  void retryFetch() => getDataListController.getOrder(
    isRefresh: loadState.value == LoadState.error,
  );

  void retryFetchRIT() => getDataListController.getRit(
    isRefresh: loadState.value == LoadState.error,
  );

  void onResetSort() {
    currentPage.value = 1;
    orders.clear();
    // sortByNew.value = true;
    isSortBySelected.value = 'Urutan';
    isStatusSelected.value = 'All';
    // isDistrictSelected.value = '';
    getDataListController.getOrder(isRefresh: true);
  }

  void _onScrollDetailPO() {
    final canLoad = loadState.value == LoadState.idle;

    if (canLoad &&
        scrollDetailPOController.position.pixels >=
            scrollDetailPOController.position.maxScrollExtent - 200) {
      currentPage.value++;
      getDataListController.getOrder();
    }
  }

  void onWidgetScroll(ScrollController activeController) {
    if (!isSisipan.value && pageIndex.value == 0) return;
    if (!activeController.hasClients) return;

    final currentPixels = activeController.position.pixels;
    final maxScroll = activeController.position.maxScrollExtent;

    // Hanya trigger ambil data jika status sedang idle (tidak sedang loading)
    final canLoad = loadState.value == LoadState.idle;

    if (canLoad && currentPixels >= maxScroll - 200) {
      currentPage.value++;
      if (isSisipan.value && pageIndex.value == 0) {
        getDataListController.getRit();
      } else {
        getDataListController.getOrder(); // Fungsi ambil data pagination Anda
      }
    }
  }

  void onSelectedPO(String id) {
    final index = orders.indexWhere((order) => order.invoice == id);
    if (index != -1) {
      isSelected.value = id;
    }
  }

  void onSelectedRit(int index, {required String pendingPoRIT}) {
    if (!isSisipan.value && !isChangeDriver.value) {
      if (!isSelection.value && !AppRole.isDriver) return;
    }

    if (index != -1) {
      final item = listRit[index];
      final route = item.route.isEmpty ? '-' : item.route.join(', ');

      isSelected.value = item.city;
      colorRit.value = item.color;
      tanggalRit.value = item.tanggalRit;
      getRouteRit.value = route;
      ritAdaPenagihan.value = item.statusRitAdaTagihan ?? false;
      totalPendingPoRITCheck2.value = pendingPoRIT;
    }

    if (isChangeDriver.value) {
      if (listUser.isEmpty) {
        getDataListController.getAssisten();
      }

      _openPopUp(ritEntity: listRit[index]);
      return;
    }

    if (AppRole.isDriver || (AppRole.isPIC && isSisipan.value)) {
      takeItOrder();
      return;
    }
  }

  void cancelSelection() {
    isSelected.value = '';
    isSelection.value = !isSelection.value;
    colorRit.value = '';
    tanggalRit.value = '';
    getRouteRit.value = '';
  }

  void takeItRIT({
    String rit = '',
    String clrRit = '',
    String tglRit = '',
    String routeRit = '',
  }) {
    pageIndex.value = 1;
    isSelection.value = false;
    isDistrictSelected.value = rit;
    colorRit.value = clrRit;
    tanggalRit.value = tglRit;
    getRouteRit.value = routeRit;

    if (AppRole.isDriver || (AppRole.isPIC && isSisipan.value)) {
      Get.toNamed(
        Routes.RIT_INFORMATION,
        arguments: {
          'invoice': '',
          'city': rit,
          'colorRit': clrRit,
          'tanggalRit': tglRit,
          'routeFrom': 'listOrder',
          'isRitToday': isRitToday.value,
          'routeRit': routeRit,
          'isSisipan': isSisipan.value,
          'status_rit_ada_tagihan': ritAdaPenagihan.value,
        },
      );
      pageIndex.value = 0;
    } else {
      GetStorage().write('city', rit);
      GetStorage().write('colorRit', clrRit);
      GetStorage().write('tanggalRit', tglRit);
      GetStorage().write('routeRit', routeRit);
      GetStorage().write('isRitToday', isRitToday.value);
      searchController.text = '';
      // sortByNew.value = true;
      isSortBySelected.value = 'Urutan';
      isStatusSelected.value = 'All';
      isDistrictSelected.value = rit;
      tanggalRit.value = tglRit;
      orders.clear();
      getDataListController.getOrder();
      homeController.getLocalRit();
      debugPrint('Save RIT : ${isRitToday.value}');
    }
    isSelected.value = '';
    // listRit.clear();
  }

  void takeItOrder() async {
    if (isLoading.value) return;

    if (pageIndex.value == 0 && isSelected.value.isEmpty) {
      dialogService.showError('Error', 'Pilih RIT terlebih dahulu');
      return;
    }

    debugPrint('totalPendingPoRITCheck2 : ${totalPendingPoRITCheck2.value}');

    if (pageIndex.value == 0) {
      if ((AppRole.isPIC && !isSisipan.value) ||
          (AppRole.isChecker2 && totalPendingPoRITCheck2.value == '0')) {
        if (listUser.isEmpty) {
          getDataListController.getAssisten();
        }

        final resultAddAssistant = await InputAssistantDialog.inputAsisten(
          this,
        );

        if (!resultAddAssistant) return;
      } else if (!AppRole.isDriver && !isSisipan.value) {
        final resultTakRIT = await postDataListController.takeRIT();
        if (!resultTakRIT) return;
      }

      // if (rit.isEmpty || clrRit.isEmpty || tglRit.isEmpty || routeRit.isEmpty) {
      //   rit = isSelected.value;
      //   clrRit = colorRit.value;
      //   tglRit = tanggalRit.value;
      //   routeRit = getRouteRit.value;
      // }

      takeItRIT(
        rit: isSelected.value,
        clrRit: colorRit.value,
        tglRit: tanggalRit.value,
        routeRit: getRouteRit.value,
      );
      return;
    }
  }

  void _openPopUp({required RitListEntity ritEntity}) {
    dialogService.inputDialog(
      height: 0.7,
      title: 'Masukkan Informasi Armada',
      insetPadding: const EdgeInsets.symmetric(horizontal: 16),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12),
      actionsPadding: EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      onPressed1: () {
        if (isLoadingAssistant.value) return;

        Get.back(result: false);
      },
      onPressed2: () async {
        if (isLoadingAssistant.value) return;

        postDataListController.changeDriver();
      },
      content: Obx(() {
        if (isLoadingAssistant.value) {
          return SizedBox(width: Get.width, child: const LoadingView());
        }

        return SharedInputDriver(
          isDesc: true,
          isDetail: true,
          noRIT: ritEntity.city,
          statusTransportationSelected: statusTransportationSelected,
          statusTransportations: statusTransportations,
          driverSelected: driverSelected,
          assistantSelected: assistantSelected,
          nopolTransportation: nopolTransportation,
          selectTransportation: selectTransportation,
          listUser: listUser,
          transportations: transportations,
          descController: descAssistantController,
          onRefreshAssistant: () => getDataListController.getAssisten(),
        );
      }),
    );
  }

  void onTapHubungiAdmin() async {
    await canLaunchUrl(Uri.parse(ApiEndpoints.hubungiAdmin))
        ? launchUrl(
            Uri.parse(ApiEndpoints.hubungiAdmin),
            mode: LaunchMode.externalApplication,
          )
        : debugPrint("Can't open WhatsApp");
  }

  Future<void> changeRIT() async {
    if (listRit.isEmpty) {
      getDataListController.getRit();
    }
    pageIndex.value = 0;
  }
}
