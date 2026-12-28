import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:camera/camera.dart';
import 'package:intl/intl.dart';

import '../../../../core/middlewares/app_role.dart';
import '../../../../core/result/result_custom.dart';
import '../../../../core/services/dialog_service.dart';
import '../../../../core/services/location_stream_service.dart';
import '../../../../core/services/route_stack_service.dart';
import '../../../../routes/app_pages.dart';
import '../../../../shared/custom/custom_button.dart';
import '../../../../utils/loading_custom.dart';
import '../../../../utils/maps_utils.dart';
import '../../../home/presentation/controllers/home_controller.dart';
import '../../../list_order/domain/entities/list_order_entity.dart';
import '../../../list_order/domain/entities/rit_list_entity.dart';
import '../../../list_order/domain/params/get_transaction_param.dart';
import '../../../list_order/presentation/controllers/enums/button_inv_enum.dart';
import '../../../list_order/presentation/controllers/list_order_controller.dart';
import '../../data/local/rit_local_datasource.dart';
import '../../domain/entities/item_order_retur_entity.dart';
import '../../domain/params/post_rit_param.dart';
import '../../domain/params/post_save_retur_param.dart';
import '../../domain/params/post_sorting_sisipan.dart';
import '../../domain/params/trouble_rit_param.dart';
import '../../domain/usecases/rit_usecase.dart';
import 'enums/enum_rit.dart';
import 'enums/enum_trouble.dart';
import 'inv_controller.dart';

class RitController extends GetxController {
  final RitUseCase ritUseCase;

  RitController({required this.ritUseCase});

  final isLoading = false.obs;
  final isLoadingSortingPO = false.obs;
  final isLoadingReason = false.obs;
  final isLoadingRetur = false.obs;
  final isLoadingItemPo = false.obs;
  final loadState = LoadState.initial.obs;
  final dialogService = Get.find<DialogService>();
  final locationStreamService = Get.find<LocationStreamService>();
  final noInvoice = ''.obs;
  final routeFrom = ''.obs;

  late final RouteStackService routeStackService;

  final currentPage = 1.obs;
  final orders = <OrderEntity>[].obs;
  final isDistrictSelected = ''
      .obs; // DIUBAH JADI RIT DULU NANTI JIKA ADA PERUBAHAN DISINI BUAT JADI KOTA LAGI
  final colorRit = ''.obs;
  final tanggalRit = ''.obs;
  final routeRit = ''.obs;
  final notaRoute = ''.obs;
  final isRitAdaPenagihan = false.obs;
  final isRitToday = false.obs;
  final isAcceptRIT = false.obs;
  final isSisipan = false.obs;
  final isView = false.obs;

  final buttonRIT = EnumButtonRIT.acceptRIT.obs;
  // final changeSequencePO = ButtonSequenceState.selectChange.obs;

  final isArrive = false.obs;

  final kmController = TextEditingController();
  final reasonController = TextEditingController();
  final reasonReturController = TextEditingController();

  final mediaFileList = <XFile>[].obs;
  final mediaFileListKM = <XFile>[].obs;
  final mediaFileListTangki = <XFile>[].obs;
  final mediaFileListSJ = <XFile>[].obs;
  final mediaFileListInvoice = <XFile>[].obs;
  final mediaFileListTransportMoney = <XFile>[].obs;
  final mediaFileReason = <XFile>[].obs;

  final mediaFileFrontTransport = Rx<XFile>(XFile(''));
  final mediaFileBackTransport = Rx<XFile>(XFile(''));
  final mediaFileRightTransport = Rx<XFile>(XFile(''));
  final mediaFileLeftTransport = Rx<XFile>(XFile(''));

  final mediaFileListRetur = <XFile>[].obs;
  final mediaFileListAddRetur = <XFile>[].obs;

  final mediaFileRecipientInvoice = <XFile>[].obs;
  final mediaFileRecipientMoney = <XFile>[].obs;
  final mediaFileRecipientMoneyRit = <XFile>[].obs;
  final mediaFileRecipientBox = <XFile>[].obs;

  final selectedPoRetur = ''.obs;
  final selectedInfoRetur = 'Terkait'.obs;
  final infoReturList = ['Terkait', 'Tidak Terkait'].obs;

  final selectedAllItem = false.obs;
  final itemPO = <ItemOrderReturEntity>[].obs;
  final itemPoAddRetur = <ItemOrderReturEntity>[].obs;

  final recipientName = TextEditingController();

  final pageIndex = 0.obs;
  final pageController = PageController();

  late final HomeController homeController;
  late final ListOrderController listOrderController;
  late final InvController invController;

  // late ScrollController scrollController;

  @override
  void onReady() {
    super.onReady();
    routeStackService = Get.find<RouteStackService>();
    homeController = Get.find<HomeController>();

    if (!Get.isRegistered<InvController>()) {
      Get.lazyPut(() => InvController(ritUseCase: ritUseCase));
    }

    debugPrint('Register ${Get.isRegistered<InvController>()}');

    invController = Get.find<InvController>();

    // pageController = PageController(initialPage: pageIndex.value);

    final args = Get.arguments;
    if (args != null) {
      noInvoice.value = args['invoice'] ?? '';
      isDistrictSelected.value = args['city'] ?? '';
      colorRit.value = args['colorRit'] ?? '';
      tanggalRit.value = args['tanggalRit'] ?? '';
      routeRit.value = args['routeRit'] ?? '';
      notaRoute.value = args['notaRoute'] ?? '';
      isRitAdaPenagihan.value = args['status_rit_ada_tagihan'] ?? false;
      routeFrom.value = args['routeFrom'] ?? '';
      isRitToday.value = args['isRitToday'] ?? false;
      isSisipan.value = args['isSisipan'] ?? false;
      isView.value = args['isView'] ?? false;
    }

    String? getButtonRIT = GetStorage().read('buttonRIT');
    String? getButtonInv = GetStorage().read('buttonINV');

    final getRIT = GetStorage().read('city');
    final getRitAdaPenagihan = GetStorage().read('ritAdaPenagihan');

    if (getRitAdaPenagihan != null) {
      isRitAdaPenagihan.value = getRitAdaPenagihan;
    }

    debugPrint('isRitAdaPenagihan => ${isRitAdaPenagihan.value}');

    // if (getRIT == null && getButtonRIT == null) {
    // }

    if (getRIT != null && getButtonRIT != null) {
      buttonRIT.value = EnumButtonRIT.values.byName(getButtonRIT);
    } else {
      buttonRIT.value = EnumButtonRIT.acceptRIT;
    }

    if (getButtonInv != null) {
      invController.buttonINV.value = EnumButtonInv.values.byName(getButtonInv);
    }

    if (AppRole.isPIC && isSisipan.value) {
      buttonRIT.value = EnumButtonRIT.buttonChangePO;
    }

    if (AppRole.isCollector) {
      if (invController.buttonINV.value == EnumButtonInv.acceptINV) {
        pageIndex.value = 3;
      } else {
        pageIndex.value = 4;
      }
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (pageController.hasClients) {
        pageController.jumpToPage(pageIndex.value);
      }
    });

    if (AppRole.isCollector) {
      if (invController.buttonINV.value == EnumButtonInv.acceptINV) {
        invController.getRouteCollector(isRefresh: true);
      } else {
        invController.getInvCollector(
          isRefresh: true,
          noRoute: routeRit.value,
          noNotaRoute: notaRoute.value,
        );
      }
    } else {
      debugPrint('Get Order');
      _getOrder();
    }
  }

  @override
  void onClose() {
    pageController.dispose();
    isLoading.value = false;
    isLoadingReason.value = false;
    isLoadingRetur.value = false;
    isLoadingItemPo.value = false;
    loadState.value = LoadState.idle;
    kmController.dispose();
    reasonController.dispose();
    reasonReturController.dispose();
    recipientName.dispose();
    if (locationStreamService.isTracking.value) {
      locationStreamService.stopTracking();
    }

    // registerScroll();
    debugPrint('On Close');
    super.onClose();
  }

  void afterEnding() {
    routeFrom.value = 'endingOrder';

    isDistrictSelected.value = GetStorage().read('city') ?? '';
    colorRit.value = GetStorage().read('colorRit') ?? '';
    tanggalRit.value = GetStorage().read('tanggalRit') ?? '';
    routeRit.value = GetStorage().read('routeRit') ?? '';
    notaRoute.value = GetStorage().read('notaRoute') ?? '';
    isRitToday.value = GetStorage().read('isRitToday') ?? false;
    isRitAdaPenagihan.value = GetStorage().read('ritAdaPenagihan') ?? false;

    // if (GetStorage().read('city') == null && getButtonRIT != null) {
    //   buttonRIT.value = EnumButtonRIT.acceptRIT;
    // }

    // _getOrder();

    if (AppRole.isCollector) {
      if (invController.buttonINV.value == EnumButtonInv.acceptINV) {
        invController.getRouteCollector(isRefresh: true);
      } else {
        invController.getInvCollector(
          isRefresh: true,
          noRoute: routeRit.value,
          noNotaRoute: notaRoute.value,
        );
      }
    } else {
      onRefreshTransaction();
    }
  }

  void onRefreshTransaction() {
    _getOrder(isRefresh: true);
  }

  void retryFetch() => _getOrder(isRefresh: loadState.value == LoadState.error);

  Future<void> acceptRit() async {
    buttonRIT.value = EnumButtonRIT.buttonChangePO;

    if (isSisipan.value) return;

    GetStorage().write('city', isDistrictSelected.value);
    GetStorage().write('colorRit', colorRit.value);
    GetStorage().write('tanggalRit', tanggalRit.value);
    GetStorage().write('isRitToday', isRitToday.value);
    GetStorage().write('routeRit', routeRit.value);
    GetStorage().write('notaRoute', notaRoute.value);
    GetStorage().write('ritAdaPenagihan', isRitAdaPenagihan.value);
    isAcceptRIT.value = true;

    // buttonRIT.value = EnumButtonRIT.buttonTakeOff;

    // isAccept.value = !isAccept.value;

    GetStorage().write('buttonRIT', buttonRIT.value.name);

    homeController.getLocalRit();

    debugPrint('buttonRIT: ${buttonRIT.value.name}');
  }

  void selectAll() {
    selectedAllItem.value = !selectedAllItem.value;

    for (var i = 0; i < itemPO.length; i++) {
      itemPO[i] = itemPO[i].copyWith(isChecked: selectedAllItem.value);
    }
  }

  void selectedItem(int index) async {
    if (index != -1) {
      final order = itemPO[index];

      bool result = !order.isChecked;

      final updatedOrder = order.copyWith(isChecked: result);

      final updateList = List<ItemOrderReturEntity>.from(itemPO);
      updateList[index] = updatedOrder;

      itemPO.value = updateList;
      selectedAllItem.value = itemPO.every((e) => e.isChecked);
    }
  }

  Future<void> saveArriveAtOfficeDummy() async {
    _arriveAtOffice();
  }

  Future<void> saveOrderDummy() async {
    if (locationStreamService.isTracking.value) {
      locationStreamService.stopTracking();
    }
    // if (_getEmptyInputErrorMessage() != null) {
    //   dialogService.showErrorSnackbar(
    //     title: 'Gagal!',
    //     _getEmptyInputErrorMessage() ??
    //         'Silakan lengkapi data terlebih dahulu!',
    //   );
    //   return;
    // }

    mediaFileList.clear();
    mediaFileListKM.clear();
    mediaFileListTangki.clear();
    mediaFileListSJ.clear();
    mediaFileListTransportMoney.clear();
    mediaFileFrontTransport.value = XFile('');
    mediaFileRightTransport.value = XFile('');
    mediaFileBackTransport.value = XFile('');
    mediaFileLeftTransport.value = XFile('');
    kmController.clear();

    if (AppRole.isCollector) {
      mediaFileListInvoice.clear();
      if (invController.buttonINV.value == EnumButtonInv.buttonSaveDoc) {
        invController.buttonINV.value = EnumButtonInv.acceptINV;

        if (routeStackService.contains(Routes.HOME)) {
          Get.until((route) => route.settings.name == Routes.HOME);
        } else {
          Get.offAllNamed(Routes.HOME);
        }

        dialogService.showSuccessSnackbar('Berhasil Menyimpan');

        return;
      }
      invController.buttonINV.value = EnumButtonInv.saveTakeOff;

      GetStorage().write('buttonINV', invController.buttonINV.value.name);

      pageIndex.value = 4;
      pageController.jumpToPage(
        4,
        // duration: const Duration(milliseconds: 300),
        // curve: Curves.easeInOut,
      );

      return;
    }

    buttonRIT.value = EnumButtonRIT.buttonArriveRIT;

    GetStorage().write('buttonRIT', buttonRIT.value.name);

    pageIndex.value = 0;
    pageController.jumpToPage(
      0,
      // duration: const Duration(milliseconds: 300),
      // curve: Curves.easeInOut,
    );
  }

  Future<void> saveToLocal({required ParamsRit data}) async {
    try {
      await Get.find<RitLocalDatasource>().save(data);
      if (Get.isDialogOpen == true) Get.back();

      dialogService.showSuccessDefaultDialog(
        title: 'Success',
        message: 'Berhasil Menyimpan Data Ke Lokal',
        onPressed1: () {
          mediaFileList.clear();
          mediaFileListKM.clear();
          mediaFileListTangki.clear();
          mediaFileListSJ.clear();
          mediaFileListTransportMoney.clear();
          mediaFileFrontTransport.value = XFile('');
          mediaFileRightTransport.value = XFile('');
          mediaFileBackTransport.value = XFile('');
          mediaFileLeftTransport.value = XFile('');
          kmController.clear();
          mediaFileListInvoice.clear();
          mediaFileRecipientMoneyRit.clear();
          mediaFileRecipientBox.clear();

          _arriveAtOffice(isOfflline: true);
        },
      );
    } catch (e) {
      _errorSaverOrder(
        message: 'Gagal menyimpan data ke Lokal',
        paramsToSave: data,
      );
    }
  }

  Future<void> saveOrder() async {
    if (isLoading.value) return;
    debugPrint('${isRitAdaPenagihan.value}');

    if (_getEmptyInputErrorMessage() != null) {
      if (Get.isSnackbarOpen == true) return;
      dialogService.showErrorSnackbar(
        title: 'Gagal!',
        _getEmptyInputErrorMessage() ??
            'Silakan lengkapi data terlebih dahulu!',
      );
      return;
    }

    isLoading.value = true;

    ParamsRit? paramsToSave;

    try {
      String date = tanggalRit.value;
      String lat = '';
      String long = '';

      bool isArriveOffice = buttonRIT.value == EnumButtonRIT.buttonSaveDoc;

      if (AppRole.isCollector ||
          (AppRole.isDriver && isRitAdaPenagihan.value)) {
        if (AppRole.isCollector) {
          isArriveOffice =
              invController.buttonINV.value == EnumButtonInv.buttonSaveDoc;
        }

        final position = await getDriverLocation();

        if (position == null) {
          // Tampilkan pesan gagal mendapatkan lokasi.
          _popupError();
          return;
        }

        lat = position.latitude.toString();
        long = position.longitude.toString();

        if (lat.isEmpty || long.isEmpty) {
          return;
        }
      }

      if (date.isNotEmpty) {
        date = DateFormat('yyyy-MM-dd').format(DateTime.parse(date));
        debugPrint('Date HandOver: $date');
      }

      paramsToSave = _buildParamsRit(
        isArriveOffice: isArriveOffice,
        date: date,
        lat: lat,
        long: long,
      );

      final result = await ritUseCase.call(paramsToSave);

      switch (result) {
        case Success(:final data):
          debugPrint('Data Save Order: $data');

          if (locationStreamService.isTracking.value) {
            locationStreamService.stopTracking();
          }

          dialogService.showSuccessDefaultDialog(
            title: 'Success',
            message: 'Berhasil Menyimpan Data',
            onPressed1: () async {
              mediaFileList.clear();
              mediaFileListKM.clear();
              mediaFileListTangki.clear();
              mediaFileListSJ.clear();
              mediaFileListTransportMoney.clear();
              mediaFileFrontTransport.value = XFile('');
              mediaFileRightTransport.value = XFile('');
              mediaFileBackTransport.value = XFile('');
              mediaFileLeftTransport.value = XFile('');
              kmController.clear();
              mediaFileListInvoice.clear();

              if (invController.buttonINV.value ==
                      EnumButtonInv.buttonSaveDoc ||
                  buttonRIT.value == EnumButtonRIT.buttonSaveDoc) {
                mediaFileRecipientMoneyRit.clear();
                mediaFileRecipientBox.clear();
                _arriveAtOffice();
                return;
              }

              if (Get.isDialogOpen == true) Get.back();

              if (AppRole.isCollector) {
                invController.buttonINV.value = EnumButtonInv.saveTakeOff;

                GetStorage().write(
                  'buttonINV',
                  invController.buttonINV.value.name,
                );

                pageIndex.value = 4;
                pageController.jumpToPage(
                  4,
                  // duration: const Duration(milliseconds: 300),
                  // curve: Curves.easeInOut,
                );
                return;
              }

              buttonRIT.value = EnumButtonRIT.buttonArriveRIT;

              GetStorage().write('buttonRIT', buttonRIT.value.name);

              pageIndex.value = 0;
              pageController.jumpToPage(
                0,
                // duration: const Duration(milliseconds: 300),
                // curve: Curves.easeInOut,
              );
            },
          );

        case ErrorResult(:final message):
          _errorSaverOrder(message: message, paramsToSave: paramsToSave);
      }
    } catch (e) {
      _errorSaverOrder(message: '$e', paramsToSave: paramsToSave);
    } finally {
      isLoading.value = false;
    }
  }

  void _errorSaverOrder({required String message, ParamsRit? paramsToSave}) {
    if (Get.isDialogOpen == true) Get.back();
    dialogService.showError(
      'Failed',
      message,
      actions: [
        CustomButton.tripleButton(
          title1: 'Kembali',
          title2: 'Ulangi',
          title3: 'Simpan ke Lokal',
          color1: Colors.red,
          color2: const Color(0xFF2ED471),
          color3: const Color(0xFF2563EB),
          minimumSize3: Size(Get.width, 40),
          isVisible: buttonRIT.value == EnumButtonRIT.buttonSaveDoc,
          onPressed1: () {
            if (Get.isDialogOpen == true) Get.back();
          },
          onPressed2: () {
            if (Get.isDialogOpen == true) Get.back();
            saveOrder();
          },
          onPressed3: () async {
            if (paramsToSave == null) return;
            await saveToLocal(data: paramsToSave);
          },
        ),
      ],
    );
  }

  Future<void> saveHandoverCollector() async {
    if (isLoading.value) return;

    if (_getEmptyInputErrorMessage() != null) {
      if (Get.isSnackbarOpen == true) return;
      dialogService.showErrorSnackbar(
        title: 'Gagal!',
        _getEmptyInputErrorMessage() ??
            'Silakan lengkapi data terlebih dahulu!',
      );
      return;
    }

    isLoading.value = true;

    try {
      String lat = '';
      String long = '';

      final position = await getDriverLocation();

      if (position == null) {
        // Tampilkan pesan gagal mendapatkan lokasi.
        _popupError();
        return;
      }

      lat = position.latitude.toString();
      long = position.longitude.toString();

      if (lat.isEmpty || long.isEmpty) {
        return;
      }

      final result = await ritUseCase.callSaveHandoverCollector(
        ParamsRit(
          isArriveOffice: true,
          rit: isDistrictSelected.value,
          dateRit: '',
          routeRit: routeRit.value,
          notaRoute: notaRoute.value,
          lat: lat,
          long: long,
          recipient: recipientName.text,
          km: kmController.text,
          kmImage: mediaFileListKM.isEmpty ? XFile('') : mediaFileListKM[0],
          frontTruckImage: mediaFileFrontTransport.value,
          rightTruckImage: mediaFileRightTransport.value,
          backTruckImage: mediaFileBackTransport.value,
          leftTruckImage: mediaFileLeftTransport.value,
          travelDocImage: mediaFileListSJ.isEmpty
              ? XFile('')
              : mediaFileListSJ[0],
          fileBuktiBayar: mediaFileListTransportMoney.isEmpty
              ? XFile('')
              : mediaFileListTransportMoney[0],
          fileBoxImage: mediaFileRecipientBox.isEmpty
              ? XFile('')
              : mediaFileRecipientBox[0],
        ),
      );

      switch (result) {
        case Success(:final data):
          debugPrint('Data Save Order: $data');

          if (locationStreamService.isTracking.value) {
            locationStreamService.stopTracking();
          }

          dialogService.showSuccessDefaultDialog(
            title: 'Success',
            message: 'Berhasil Menyimpan Data',
            titleButton1: 'OK',
            onPressed1: () {
              mediaFileList.clear();
              mediaFileListKM.clear();
              mediaFileListTangki.clear();
              mediaFileListSJ.clear();
              mediaFileListTransportMoney.clear();
              mediaFileFrontTransport.value = XFile('');
              mediaFileRightTransport.value = XFile('');
              mediaFileBackTransport.value = XFile('');
              mediaFileLeftTransport.value = XFile('');
              kmController.clear();
              mediaFileListInvoice.clear();

              if (invController.buttonINV.value ==
                  EnumButtonInv.buttonSaveDoc) {
                mediaFileRecipientMoneyRit.clear();
                mediaFileRecipientBox.clear();
                _arriveAtOffice();
                return;
              }

              if (Get.isDialogOpen == true) Get.back();

              invController.buttonINV.value = EnumButtonInv.buttonSaveDoc;

              GetStorage().write(
                'buttonINV',
                invController.buttonINV.value.name,
              );

              pageIndex.value = 4;
              pageController.jumpToPage(
                4,
                // duration: const Duration(milliseconds: 300),
                // curve: Curves.easeInOut,
              );
            },
          );

        case ErrorResult(:final message):
          if (Get.isDialogOpen == true) Get.back();
          dialogService.showError(
            'Failed',
            message,
            singleButton: false,
            titleButton1: 'Kembali',
            titleButton2: 'Ulangi',
            color2: const Color(0xFF2ED471),
            onPressed1: () {
              if (Get.isDialogOpen == true) Get.back();
            },
            onPressed2: () {
              if (Get.isDialogOpen == true) Get.back();
              saveHandoverCollector();
            },
          );
      }
    } catch (e) {
      if (Get.isDialogOpen == true) Get.back();
      dialogService.showError(
        'Failed',
        '$e',
        singleButton: false,
        titleButton1: 'Kembali',
        titleButton2: 'Ulangi',
        color2: const Color(0xFF2ED471),
        onPressed1: () {
          if (Get.isDialogOpen == true) Get.back();
        },
        onPressed2: () {
          if (Get.isDialogOpen == true) Get.back();
          saveHandoverCollector();
        },
      );
    } finally {
      isLoading.value = false;
    }
  }

  ParamsRit _buildParamsRit({
    required bool isArriveOffice,
    required String date,
    required String lat,
    required String long,
  }) {
    return ParamsRit(
      isArriveOffice: isArriveOffice,
      recipient: recipientName.text,
      rit: isDistrictSelected.value,
      dateRit: date,
      routeRit: routeRit.value,
      notaRoute: notaRoute.value,
      lat: lat,
      long: long,
      dateTimeSave: DateTime.now().toIso8601String(),
      km: kmController.text,
      isRitAdaPenagihan: isRitAdaPenagihan.value,

      kmImage: mediaFileListKM.isEmpty ? XFile('') : mediaFileListKM[0],

      tankTruckImage: mediaFileListTangki.isEmpty
          ? null
          : mediaFileListTangki[0],

      frontTruckImage: mediaFileFrontTransport.value,
      rightTruckImage: mediaFileRightTransport.value,
      backTruckImage: mediaFileBackTransport.value,
      leftTruckImage: mediaFileLeftTransport.value,
      overAllTruckImage: mediaFileFrontTransport.value,

      travelDocImage: mediaFileListSJ.isEmpty ? null : mediaFileListSJ[0],

      pocketImage: mediaFileListTransportMoney.isEmpty
          ? null
          : mediaFileListTransportMoney[0],

      receiptMoneyImage: mediaFileRecipientMoneyRit.isEmpty
          ? null
          : mediaFileRecipientMoneyRit[0],

      fileBoxImage: mediaFileRecipientBox.isEmpty
          ? null
          : mediaFileRecipientBox[0],

      invoiceImages: mediaFileListInvoice,
    );
  }

  Future<void> saveSortingPODummy() async {
    if (routeStackService.contains(Routes.HOME)) {
      Get.until((route) => route.settings.name == Routes.HOME);
    } else {
      Get.offAllNamed(Routes.HOME);
    }
    // buttonRIT.value = EnumButtonRIT.buttonTakeOff;
    // isSisipan.value = false;
    // resetSortingSisipan();
    // Get.back();

    // GetStorage().write('buttonRIT', buttonRIT.value.name);
  }

  Future<void> saveSortingPO({required List<OrderEntity> transaction}) async {
    if (isLoadingSortingPO.value) return;

    isLoadingSortingPO.value = true;

    try {
      String date = tanggalRit.value;

      if (date.isNotEmpty) {
        date = DateFormat('yyyy-MM-dd').format(DateTime.parse(date));
      }

      final noInvoices = transaction.map((e) => e.invoice.trim()).toList();

      final result = await ritUseCase.callPostSaveSortingPO(
        ParamsPostSortingSisipan(
          noRit: isDistrictSelected.value,
          dateRit: date,
          noInvoices: noInvoices,
        ),
      );

      switch (result) {
        case Success(:final data):
          debugPrint('Data Save Order: $data');
          if (Get.isDialogOpen == true) Get.back();
          dialogService.showDialogBox(
            title: 'Success',
            description: 'Berhasil Mengubah urutan PO',
            barrierDismissible: false,
            onPressed: () {
              // isSisipan.value = false;
              buttonRIT.value = EnumButtonRIT.acceptRIT;

              GetStorage().write('buttonRIT', buttonRIT.value.name);

              // resetSortingSisipan();
              // Get.back();
              if (routeStackService.contains(Routes.HOME)) {
                Get.until((route) => route.settings.name == Routes.HOME);
              } else {
                Get.offAllNamed(Routes.HOME);
              }
            },
          );

        case ErrorResult(:final message):
          if (Get.isDialogOpen == true) Get.back();
          dialogService.showError('Failed', message);
      }
    } catch (e) {
      if (Get.isDialogOpen == true) Get.back();
      dialogService.showError('Failed', '$e');
    } finally {
      isLoadingSortingPO.value = false;
    }
  }

  Future<void> savePostRetur() async {
    if (isLoadingRetur.value || isLoadingItemPo.value) return;

    if (_getEmtpyPostRetur() != null) {
      if (Get.isSnackbarOpen == true) return;
      dialogService.showErrorSnackbar(
        title: 'Gagal!',
        _getEmtpyPostRetur() ?? 'Silakan lengkapi data terlebih dahulu!',
      );
      return;
    }

    isLoadingRetur.value = true;

    try {
      final orderIndex = orders.indexWhere(
        (element) => element.suratJalan == selectedPoRetur.value,
      );

      final noInvoice = orders[orderIndex].invoice;
      List<ItemOrderReturEntity> selectedItem = [];

      if (itemPO.isNotEmpty) {
        selectedItem = itemPO.where((element) => element.isChecked).toList();
      }

      final result = await ritUseCase.callPostSaveRetur(
        ParamsPostSaveRetur(
          invoice: noInvoice,
          description: reasonReturController.text,
          itemOrderList: selectedItem,
          mediaFileList: mediaFileListRetur,
        ),
      );

      switch (result) {
        case Success(:final data):
          debugPrint('Data Save Order: $data');
          dialogService.showDialogBox(
            title: 'Success',
            description: 'Berhasil Menyimpan Data',
            barrierDismissible: false,
            onPressed: () {
              selectedPoRetur.value = '';
              reasonReturController.clear();
              itemPO.clear();
              mediaFileListRetur.clear();

              if (Get.isDialogOpen == true) Get.back();
            },
          );

        case ErrorResult(:final message):
          if (Get.isDialogOpen == true) Get.back();
          dialogService.showError('Failed', message);
      }
    } catch (e) {
      if (Get.isDialogOpen == true) Get.back();
      dialogService.showError('Failed', '$e');
    } finally {
      isLoadingRetur.value = false;
    }
  }

  String? _getEmptyInputErrorMessage() {
    bool isCollector =
        invController.buttonINV.value == EnumButtonInv.buttonSaveDoc;

    // 1. Cek Kondisi Khusus RIT (hanya jika mode Save Doc)
    if (buttonRIT.value == EnumButtonRIT.buttonSaveDoc || isCollector) {
      if (!AppRole.isCollector && mediaFileRecipientMoneyRit.isEmpty) {
        return 'Foto pengunaan uang belum diisi!';
      }
      if (mediaFileRecipientBox.isEmpty) {
        return 'Foto kotak belum diisi!';
      }
    }

    // 2. Cek Foto Transportasi (4 sisi)
    if (!AppRole.isCollector && mediaFileFrontTransport.value.path.isEmpty) {
      return 'Foto Armada bagian DEPAN belum diisi!';
    }
    if (!AppRole.isCollector && mediaFileRightTransport.value.path.isEmpty) {
      return 'Foto Armada bagian KANAN belum diisi!';
    }
    if (mediaFileBackTransport.value.path.isEmpty) {
      if (AppRole.isCollector) {
        return 'Foto Kendaraan bagian NOPOL belum diisi!';
      }
      return 'Foto Armada bagian BELAKANG belum diisi!';
    }
    if (!AppRole.isCollector && mediaFileLeftTransport.value.path.isEmpty) {
      return 'Foto Armada bagian KIRI belum diisi!';
    }

    // 3. Cek List Dokumen & Foto
    if (mediaFileListKM.isEmpty) {
      return 'Foto KM belum diupload!';
    }
    if (!AppRole.isCollector && mediaFileListTangki.isEmpty) {
      return 'Foto Tangki belum diupload!';
    }
    if ((!AppRole.isCollector || isCollector) && mediaFileListSJ.isEmpty) {
      return 'Foto Surat Jalan (SJ) belum diupload!';
    }
    if ((!AppRole.isCollector || isCollector) &&
        mediaFileListTransportMoney.isEmpty) {
      if (AppRole.isCollector) {
        return 'Foto bukti transfer/uang belum diupload!';
      }
      return 'Foto uang transportasi belum diupload!';
    }

    if (AppRole.isCollector && !isCollector && mediaFileListInvoice.isEmpty) {
      return 'Foto Surat/dokumen belum diupload!';
    }

    // 4. Cek Input Text
    if (kmController.text.isEmpty) {
      return 'Nomor KM belum diisi!';
    }

    // Jika semua lolos
    return null;
  }

  String? _getEmtpyPostRetur() {
    List<ItemOrderReturEntity> selectedItem = [];

    if (itemPO.isNotEmpty) {
      selectedItem = itemPO.where((element) => element.isChecked).toList();
    }

    if (selectedPoRetur.isEmpty) {
      return 'Silakan masukkan Nomor Surat Jalan terlebih dahulu!';
    } else if (reasonReturController.text.isEmpty) {
      return 'Silakan masukkan alasan retur terlebih dahulu!';
    } else if (mediaFileListRetur.isEmpty) {
      return 'Silakan masukkan foto terlebih dahulu!';
    } else if (selectedItem.isEmpty) {
      return 'Silakan pilih item terlebih dahulu!';
    }

    return null;
  }

  void _arriveAtOffice({bool isOfflline = false}) {
    GetStorage().remove('noInvoice');
    GetStorage().remove('city');
    GetStorage().remove('colorRit');
    GetStorage().remove('isAcceptRIT');
    GetStorage().remove('tanggalRit');
    GetStorage().remove('isRitToday');
    GetStorage().remove('buttonRIT');
    GetStorage().remove('buttonEndingDriver');
    GetStorage().remove('routeRit');
    GetStorage().remove('notaRoute');
    GetStorage().remove('ritAdaPenagihan');

    buttonRIT.value = EnumButtonRIT.acceptRIT;

    ///// ========== KE HALAMAN HOME =========== /////

    if (routeStackService.contains(Routes.HOME)) {
      homeController.getLocalRit();
      Get.until((route) => route.settings.name == Routes.HOME);
    } else {
      Get.offAllNamed(
        Routes.HOME,
        arguments: {'routeFrom': 'endingOrder', 'isRitToday': isRitToday.value},
      );
    }

    if (isOfflline) homeController.checkOfflineData();

    ///// ========== KE HALAMAN LIST RIT =========== /////

    // if (routeStackService.contains(Routes.LIST_ORDER)) {
    //   listOrderController.afterEnding();
    //   Get.until((route) => route.settings.name == Routes.LIST_ORDER);
    // } else {
    //   Get.offAllNamed(
    //     Routes.LIST_ORDER,
    //     arguments: {'routeFrom': 'endingOrder', 'isRitToday': isRitToday.value},
    //   );
    // }

    // Get.offAllNamed(
    //   Routes.LIST_ORDER,
    //   arguments: {
    //     'routeFrom': 'endingOrder',
    //     'tanggalRit': getDateRit,
    //     'isRitToday': getRitToday,
    //   },
    // );

    // dialogService.showSuccessSnackbar('Berhasil Menyimpan RIT');
  }

  Future<void> cancelRIT() async {
    if (isLoading.value) return;

    if (mediaFileReason.isEmpty) {
      if (Get.isSnackbarOpen == true) return;
      dialogService.showErrorSnackbar(
        title: 'Gagal!',
        'Masukkan foto terlebih dahulu!',
      );
      return;
    }
    isLoading.value = true;

    try {
      final position = await getDriverLocation();

      if (position == null) {
        // Tampilkan pesan gagal mendapatkan lokasi.
        _popupError();
        return;
      }

      final lat = position.latitude.toString();
      final long = position.longitude.toString();

      final result = await ritUseCase.postCancelRIT(
        ParamsTroubleRIT(
          noRIT: isDistrictSelected.value,
          tanggalRIT: tanggalRit.value,
          troubleRIT: EnumTroubleRIT.tolak,
          lat: lat,
          long: long,
          desc: reasonController.text,
          images: mediaFileReason,
        ),
      );

      switch (result) {
        case Success(:final data):
          debugPrint('Data Item Product: $data');
          if (Get.isDialogOpen == true) Get.back();
          buttonRIT.value = EnumButtonRIT.cancelRIT;
          dialogService.showSuccessSnackbar('Berhasil Menolak RIT');

          if (locationStreamService.isTracking.value) {
            locationStreamService.stopTracking();
          }

        case ErrorResult(:final message):
          if (Get.isDialogOpen == true) Get.back();
          dialogService.showError('Failed', message);
      }
    } catch (e) {
      if (Get.isDialogOpen == true) Get.back();
      dialogService.showError('Failed', '$e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _getOrder({bool isRefresh = false}) async {
    try {
      loadState.value = (isRefresh || currentPage.value == 1)
          ? LoadState.initial
          : LoadState.loadingMore;

      if (isRefresh) {
        orders.clear();
        currentPage.value = 1;
      }

      final result = await ritUseCase.callGetOrders(
        ParamsGetTransaction(
          limit: '10',
          page: '$currentPage',
          filter: 'all',
          // sort: sortByNew.value ? 'newest' : 'oldest',
          district: isDistrictSelected.value,
          dateRit: tanggalRit.value,
          pastRit: !isRitToday.value,
          buttonRIT: buttonRIT.value,
          isSisipan: isSisipan.value,
        ),
      );

      switch (result) {
        case Success(:final data):
          debugPrint('Data Order: ${data.length}');
          if (data.isEmpty) {
            if (isRefresh && currentPage.value == 1) {
              loadState.value = LoadState.idle;
            } else {
              loadState.value = LoadState.noMore;
            }
            return;
          }
          final filterData = data;
          // final filterData = ordersSample;

          orders.addAll(filterData);
          loadState.value = LoadState.idle;

        case ErrorResult(:final message):
          if (Get.isDialogOpen == true) Get.back();
          loadState.value = LoadState.error;
          dialogService.showError('Failed', message);
      }
    } catch (e) {
      loadState.value = LoadState.error;
      if (Get.isDialogOpen == true) Get.back();
      dialogService.showError('Failed', 'Error Get Data');
    } finally {
      // loadState.value = LoadState.idle;
      // isLoading.value = false;
    }
  }

  Future<void> getItemPo() async {
    if (isLoadingItemPo.value) return;
    isLoadingItemPo.value = true;

    try {
      final orderIndex = orders.indexWhere(
        (element) => element.suratJalan == selectedPoRetur.value,
      );

      final noInvoice = orders[orderIndex].invoice;

      final result = await ritUseCase.callGetOrdersRetur(
        ParamsGetTransaction(noInvoice: noInvoice),
      );

      switch (result) {
        case Success(:final data):
          final indexData = data.indexWhere(
            (e) => e.idTransaction == noInvoice,
          );

          itemPO.value = data[indexData].itemOrder;
        // selectedAllItem.value = itemPO.every((e) => e.isChecked);
        case ErrorResult(:final message):
          if (Get.isDialogOpen == true) Get.back();
          dialogService.showError('Failed', message);
      }
    } catch (e) {
      if (Get.isDialogOpen == true) Get.back();
      dialogService.showError('Failed', 'Error Get Data: $e');
    } finally {
      isLoadingItemPo.value = false;
    }
  }

  //////// ====== LAUNCH MAPS ====== ////////

  void onTapMaps({required OrderEntity order}) {
    // final latitude = customer.latitude;
    // final longitude = customer.longitude;
    final address = order.address;
    // final dropAddress = order.dropAddress;

    MapsUtils.openMaps(
      address: address,
      dropAddress: address,
      dialogService: dialogService,
    );
  }

  void changeRit(RitListEntity item) {
    final route = item.route.isEmpty ? '-' : item.route.join(', ');

    isDistrictSelected.value = item.city;
    colorRit.value = item.color;
    tanggalRit.value = item.tanggalRit;
    routeRit.value = route;
    // notaRoute.value = item.noteRoute;

    GetStorage().write('city', item.city);
    GetStorage().write('colorRit', item.color);
    GetStorage().write('tanggalRit', item.tanggalRit);
    GetStorage().write('routeRit', route);

    _getOrder(isRefresh: true);

    Get.back();
  }

  void cancelSelection() {
    for (final order in orders) {
      order.number.value = 0;
    }
  }

  void resetSortingSisipan() {
    for (final order in orders) {
      order.number.value = 0;
    }

    orders.refresh();
  }

  void toggleOrder(OrderEntity order) {
    if (order.number.value == 0) {
      // Ambil nomor terbesar
      final maxNumber = orders
          .map((e) => e.number.value)
          .fold<int>(0, (a, b) => a > b ? a : b);

      order.number.value = maxNumber + 1;
    } else {
      // Nomor yang akan dihapus
      final removedNumber = order.number.value;

      // Hapus nomor item
      order.number.value = 0;

      // Geser semua nomor setelahnya
      for (final item in orders) {
        if (item.number.value > removedNumber) {
          item.number--;
        }
      }
    }

    orders.refresh();

    // update(); // GetBuilder
    // atau controller.orders.refresh(); jika RxList
  }

  // void registerListController() {
  //   if (!Get.isRegistered<ListOrderController>()) {
  //     ListOrderBinding().dependencies();
  //     listOrderController = Get.find<ListOrderController>();
  //     debugPrint('Register List Order Controller');
  //   } else {
  //     listOrderController = Get.find<ListOrderController>();
  //     debugPrint('Get List Order Controller');
  //   }
  // }

  void reorderOrders(int oldIndex, int newIndex) {
    // 1. Sesuaikan index (quirk bawaan Flutter)
    if (newIndex > oldIndex) {
      newIndex -= 1;
    }

    // 2. Pindahkan item di dalam list
    final item = orders.removeAt(oldIndex);
    orders.insert(newIndex, item);

    // 3. (Opsional) Jika Anda menggunakan GetBuilder, Anda bisa memanggil update()
    // TAPI baca "Catatan Penting" di bawah agar animasi tidak rusak!
    // update(['orders']);

    // 4. (Opsional) Panggil API untuk menyimpan urutan baru ke server
    // _saveNewOrderToServer();
  }

  bool emptyPath(XFile file) {
    if (file.path.isNotEmpty && mediaFileList.contains(file) == false) {
      return true;
    }
    return false;
  }

  void saveImageTransportation({BuildContext? context}) async {
    try {
      final isImageCollector =
          AppRole.isCollector && mediaFileBackTransport.value.path.isEmpty;
      final isImageDriver =
          AppRole.isDriver &&
          (mediaFileFrontTransport.value.path.isEmpty ||
              mediaFileBackTransport.value.path.isEmpty ||
              mediaFileLeftTransport.value.path.isEmpty ||
              mediaFileRightTransport.value.path.isEmpty);

      if (isImageCollector || isImageDriver) {
        if (Get.isBottomSheetOpen == true) Get.back();
        dialogService.showErrorDefaultSnackbar(
          context: Get.context!,
          title: 'Gagal!',
          message: isImageDriver
              ? 'Masukkan semua foto'
              : 'Masukkan foto yang diperlukan',
        );
        return;
      }
      // isLoading.value = true;
      if (emptyPath(mediaFileFrontTransport.value)) {
        mediaFileList.add(mediaFileFrontTransport.value);
      }

      if (emptyPath(mediaFileBackTransport.value)) {
        mediaFileList.add(mediaFileBackTransport.value);
      }

      if (emptyPath(mediaFileLeftTransport.value)) {
        mediaFileList.add(mediaFileLeftTransport.value);
      }

      if (emptyPath(mediaFileRightTransport.value)) {
        mediaFileList.add(mediaFileRightTransport.value);
      }

      Get.back();
      // dialogService.showSuccessSnackbar('Berhasil Menyimpan Foto');
    } catch (e) {
      debugPrint('$e');
    }
  }

  // =================== LOCATION =================== //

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

  void _popupError() {
    dialogService.showError(
      'Failed',
      'Gagal mendapatkan lokasi\nSilakan tunggu beberapa saat dan coba lagi',
      singleButton: true,
      titleButton1: 'Kembali',
      onPressed1: () {
        if (Get.isBottomSheetOpen == true || Get.isDialogOpen == true)
          Get.back();
      },
    );
  }

  void removeImage(
    int index,
    Rx<XFile>? file,
    RxList<XFile> files,
    bool isTransportation,
  ) {
    if (file != null) {
      files.remove(file.value);
      file.value = XFile('');
      update();
      return;
    }

    if (index >= 0 && index < files.length) {
      files.removeAt(index);

      if (isTransportation) {
        if (emptyPath(mediaFileFrontTransport.value)) {
          mediaFileFrontTransport.value = XFile('');
        }

        if (emptyPath(mediaFileBackTransport.value)) {
          mediaFileBackTransport.value = XFile('');
        }

        if (emptyPath(mediaFileLeftTransport.value)) {
          mediaFileLeftTransport.value = XFile('');
        }

        if (emptyPath(mediaFileRightTransport.value)) {
          mediaFileRightTransport.value = XFile('');
        }
      }
      update(); // Memperbarui state setelah gambar dihapus
    }
  }

  void clearAllImages(files, isTransportation) {
    if (isTransportation) {
      mediaFileFrontTransport.value = XFile('');
      mediaFileBackTransport.value = XFile('');
      mediaFileLeftTransport.value = XFile('');
      mediaFileRightTransport.value = XFile('');
    }
    files.clear();
    update(); // Memperbarui state setelah semua gambar dan teks dihapus
  }

  void addItemRetur({
    int? index,
    bool isRetur = false,
    ItemOrderReturEntity? item,
    required TextEditingController nameProductController,
    required TextEditingController qtyProductController,
    required TextEditingController qtyReturProductController,
    required TextEditingController descProductController,
    required RxList<XFile> mediaFileListRetur,
  }) {
    if (isRetur) {
      if (qtyProductController.text.isEmpty || mediaFileListRetur.isEmpty) {
        Future.delayed(const Duration(milliseconds: 50), () {
          if (Get.isSnackbarOpen == true) return;
          dialogService.showErrorSnackbar(
            title: 'Gagal!',
            'Silakan lengkapi data terlebih dahulu!',
          );
        });
        return;
      }

      final qty = int.parse(qtyProductController.text);
      final qtyRetur = int.parse(qtyReturProductController.text);

      if (qtyRetur > qty) {
        Future.delayed(const Duration(milliseconds: 50), () {
          if (Get.isSnackbarOpen == true) return;
          dialogService.showErrorSnackbar(
            title: 'Gagal!',
            'Jumlah Retur tidak boleh lebih besar dari jumlah barang',
          );
        });
        return;
      }

      if (index != null) {
        final order = itemPO[index];

        final updateOrder = order.copyWith(
          inputQtyItem: qtyReturProductController.text,
          description: descProductController.text,
          mediaFileList: mediaFileListRetur,
        );

        itemPO[index] = updateOrder;
        selectedItem(index);
      }
      return;
    }
    itemPoAddRetur.add(
      ItemOrderReturEntity(
        idTransactionDetail: item?.idTransactionDetail ?? '',
        idItem: item?.idItem ?? '',
        name: nameProductController.text,
        jumlahItem: qtyProductController.text,
        inputQtyItem: qtyReturProductController.text,
        hargaJual: item?.hargaJual ?? '0',
        satuanItem: item?.satuanItem ?? '0',
        diskonTotal: item?.diskonTotal ?? '0',
        hargaSatuan: item?.hargaSatuan ?? '0',
        grandTotal: item?.grandTotal ?? '0',
        description: descProductController.text,
        mediaFileList: mediaFileListRetur,
      ),
    );
  }

  void addSampleItem() {
    itemPO.add(
      ItemOrderReturEntity(
        idTransactionDetail: 'Item Testing ${itemPO.length + 1}',
        idItem: '${itemPO.length + 2}',
        name: 'Dummy Item ${itemPO.length + 1}',
        hargaJual: '900000',
        satuanItem: '5',
        jumlahItem: '5',
        inputQtyItem: '5',
        diskonTotal: '0',
        hargaSatuan: '100000',
        grandTotal: '100000',
      ),
    );
  }

  void onWidgetScroll(ScrollController activeController) {
    if (!activeController.hasClients) return;

    final currentPixels = activeController.position.pixels;
    final maxScroll = activeController.position.maxScrollExtent;

    // DEBUG: Pantau angka ini di console saat Anda melakukan scroll
    // debugPrint('Pixels: $currentPixels / Max: $maxScroll');

    final canLoad = loadState.value == LoadState.idle;

    // Jika canLoad bernilai false, pagination tidak akan berjalan.
    // Pastikan setelah _getOrder() selesai, loadState.value dikembalikan ke LoadState.idle
    if (canLoad && currentPixels >= maxScroll - 200) {
      debugPrint('=== MEMANGGIL HALAMAN BERIKUTNYA ===');
      currentPage.value++;
      _getOrder();
    }
  }
}
