import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:camera/camera.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/hive_keys.dart';
import '../../../../core/services/hive_service.dart';
import '../../../../core/services/location_service.dart';
import '../../../../core/middlewares/app_role.dart';
import '../../../../core/result/result_custom.dart';
import '../../../../core/services/dialog_service.dart';
import '../../../../core/services/location_stream_service.dart';
import '../../../../core/services/route_stack_service.dart';
import '../../../../routes/app_pages.dart';
import '../../../detail_order/data/models/collector_status_process_model.dart';
import '../../../detail_order/data/models/driver_status_process_model.dart';
import '../../../detail_order/data/models/item_order_model.dart';
import '../../../list_order/presentation/controllers/list_order_controller.dart';
import '../../../rit_information/domain/params/trouble_rit_param.dart';
import '../../../rit_information/presentation/controllers/enums/enum_trouble.dart';
import '../../../rit_information/presentation/controllers/rit_controller.dart';
import '../../domain/entities/ending_order_entity.dart';
import '../../domain/entities/payment_method_entity.dart';
import '../../domain/params/post_ending_order_param.dart';
import '../../domain/usecases/ending_order_usecase.dart';
import 'enums/enum_button.dart';

class EndingOrderController extends GetxController {
  final EndingOrderUseCase endingOrderUseCase;

  EndingOrderController({required this.endingOrderUseCase});

  final isLoading = false.obs;
  final isLoadingReason = false.obs;
  final dialogService = Get.find<DialogService>();
  final locationStreamService = Get.find<LocationStreamService>();
  final noInvoice = ''.obs;
  final rit = ''.obs;
  final dateRit = ''.obs;
  final colorRit = ''.obs;
  final isRitToday = false.obs;
  final hiveService = Get.find<HiveService>();

  final isDriverCollector = false.obs;
  final isSjDriverCollector = false.obs;

  final statusPaymentInv = true.obs;

  late final RouteStackService routeStackService;

  final statusButton = EnumButtonEndingOrder.savePO.obs;

  final statusChecker2 = ''.obs;
  final statusDriver = ''.obs;

  final fieldController = TextEditingController();
  final fieldReasonInvController = TextEditingController();
  final extNopolTransportion = TextEditingController();
  final extDriverName = TextEditingController();

  final mediaFileList = <XFile>[].obs;
  final mediaFileListAllItem = <XFile>[].obs;
  final mediaFileFrontMerchant = <XFile>[].obs;
  final mediaFileListInfoInvoice = <XFile>[].obs;
  final mediaFileListPaymentType = <XFile>[].obs;
  final mediaFileListTransportation = <XFile>[].obs;

  final selectedInfoInvoice = 'Lunas'.obs;
  final infoInvoiceList = ['Lunas', 'Belum Lunas'];

  final selectedPaymentType = 'Tunai'.obs;
  final paymentTypeList = <PaymentMethodEntity>[
    PaymentMethodEntity(bankName: 'Tunai'),
  ].obs;

  final itemPO = <ItemOrderModel>[].obs;

  final jenisArmada = ''.obs;

  final formKey = GlobalKey<FormState>();
  late final ListOrderController listOrderController;
  late final RitController ritController;

  final pendingReasonSelected = ''.obs;
  final pendingReason = [
    {'id': '0', 'name': 'Batal Kirim', 'isSelected': false},
    {'id': '1', 'name': 'Toko Tutup/Libur', 'isSelected': false},
    {'id': '2', 'name': 'Lainnya', 'isSelected': false},
  ].obs;

  // ========== DRIVER ==========
  final driverStatusProcessModel = DriverStatusProcessModel().obs;

  // ========== COLLECTOR ==========
  final idDetail = ''.obs;
  final idPiutang = ''.obs;
  final noRoute = ''.obs;
  final notaRoute = ''.obs;
  final collectorStatusProcess = CollectorStatusProcessModel().obs;

  @override
  void onInit() {
    super.onInit();
    if (!Get.isRegistered<RouteStackService>()) {
      Get.lazyPut(() => RouteStackService());
    }

    routeStackService = Get.find<RouteStackService>();

    final args = Get.arguments;

    rit.value = GetStorage().read('city') ?? '';
    dateRit.value = GetStorage().read('tanggalRit') ?? '';
    colorRit.value = GetStorage().read('colorRit') ?? '';
    isRitToday.value = GetStorage().read('isRitToday') ?? false;
    String? getStatusButton = GetStorage().read('buttonEndingDriver');

    if (getStatusButton != null) {
      statusButton.value = EnumButtonEndingOrder.values.byName(getStatusButton);
    }

    if (args != null) {
      noInvoice.value = args['invoice'] ?? '';
      statusChecker2.value = args['status_checker2'] ?? '';
      statusDriver.value = args['status_driver'] ?? '';
      isDriverCollector.value = args['isDriverCollector'] ?? false;
      isSjDriverCollector.value = args['isSjDriverCollector'] ?? false;

      // ========== DRIVER ==========
      driverStatusProcessModel.value =
          args['driverStatusProcessModel'] ?? DriverStatusProcessModel();

      debugPrint(
        'driverStatusProcessModel ${driverStatusProcessModel.value.statusArrive}',
      );

      if (AppRole.isDriver &&
          driverStatusProcessModel.value.statusArrive == true) {
        statusButton.value = EnumButtonEndingOrder.saveDriverPO;
      }

      if (AppRole.isDriver &&
          statusButton.value == EnumButtonEndingOrder.saveDriverPO) {
        driverStatusProcessModel.value.statusArrive = true;
      }

      // ========== COLLECTOR ==========
      idDetail.value = args['id_detail'] ?? '';
      idPiutang.value = args['id_piutang'] ?? '';
      noRoute.value = args['no_route'] ?? '';
      notaRoute.value = args['nota_route'] ?? '';
      collectorStatusProcess.value =
          args['collectorStatusProcessModel'] ?? CollectorStatusProcessModel();

      debugPrint(
        'collectorStatusProcess ${collectorStatusProcess.value.statusArrive}',
      );

      if ((AppRole.isCollector || isDriverCollector.value) &&
          collectorStatusProcess.value.statusArrive == true) {
        statusButton.value = EnumButtonEndingOrder.saveCollectorInv;
      }

      if ((AppRole.isCollector || isDriverCollector.value) &&
          statusButton.value == EnumButtonEndingOrder.saveCollectorInv) {
        collectorStatusProcess.value.statusArrive = true;
      }

      debugPrint('isDriverCollector $isDriverCollector');
      debugPrint('idDetail ${idDetail.value}');
      debugPrint('idPiutang ${idPiutang.value}');
      debugPrint('noRoute ${noRoute.value}');
      debugPrint('notaRoute ${notaRoute.value}');

      if (AppRole.isChecker2) {
        jenisArmada.value = args['jenisArmada'] ?? '';
        extDriverName.text = args['driverExternal'] ?? '';
        extNopolTransportion.text = args['mobilExternal'] ?? '';

        if (jenisArmada.value.toLowerCase() == 'external') {
          _startLocation();
        }
      }

      if ((AppRole.isDriver && statusDriver.value == 'completed') ||
          AppRole.isCollector) {
        _startLocation();
      }

      if (AppRole.isDriver || AppRole.isCollector) {
        itemPO.value = args['items'] ?? [];

        if (!Get.isRegistered<RitController>()) {
          Get.lazyPut(() => RitController(ritUseCase: Get.find()));
        }
        ritController = Get.find<RitController>();

        getPaymentMethod();
      } else {
        if (!Get.isRegistered<ListOrderController>()) {
          Get.lazyPut(() => ListOrderController(listOrderUseCase: Get.find()));
        }
        listOrderController = Get.find<ListOrderController>();
      }
    }
  }

  @override
  void onClose() {
    isLoading.value = false;
    fieldController.dispose();
    fieldReasonInvController.dispose();
    mediaFileList.clear();
    mediaFileListAllItem.clear();
    mediaFileFrontMerchant.clear();
    mediaFileListInfoInvoice.clear();
    mediaFileListPaymentType.clear();
    mediaFileListTransportation.clear();
    extNopolTransportion.dispose();
    extDriverName.dispose();
    noInvoice.value = '';
    locationStreamService.stopTracking();
    super.onClose();
  }

  void saveDummyCollector() {
    if (_getEmptyMessageInv() != null) {
      dialogService.showErrorSnackbar(
        title: 'Gagal!',
        _getEmptyMessageInv() ?? '',
      );
      return;
    }

    if (statusButton.value == EnumButtonEndingOrder.savePO) {
      statusButton.value = EnumButtonEndingOrder.saveCollectorInv;
      return;
    }

    if (AppRole.isCollector || isDriverCollector.value) {
      if (Get.isRegistered<RitController>()) {
        ritController.afterEnding();
      }

      if (routeStackService.contains(Routes.RIT_INFORMATION)) {
        Get.until((route) => route.settings.name == Routes.RIT_INFORMATION);
      } else {
        Get.offAllNamed(
          Routes.RIT_INFORMATION,
          arguments: {
            'city': rit.value,
            'colorRit': colorRit.value,
            'tanggalRit': dateRit.value,
            'routeFrom': 'endingOrder',
            'isRitToday': isRitToday.value,
          },
        );
      }
      return;
    }

    if (routeStackService.contains(Routes.HOME)) {
      Get.until((route) => route.settings.name == Routes.HOME);
    } else {
      Get.offAllNamed(Routes.HOME);
    }
  }

  void resetInv() {
    fieldController.clear();
    mediaFileFrontMerchant.clear();
    mediaFileList.clear();
    selectedPaymentType.value = 'Tunai';
  }

  void savePoDriver() {
    // debugPrint('Simpan PO Driver');
    // debugPrint('Status Button: ${statusButton.value}');
    // debugPrint('Status PO Driver: ${statusDriver.value}');
    if (statusDriver.value == 'completed') {
      // statusButton.value = EnumButtonEndingOrder.saveDriverPO;
      // mediaFileList.clear();
      // mediaFileFrontMerchant.clear();
      saveArriveDriver();
    } else {
      saveOrder();
    }
  }

  Future<void> saveOrder() async {
    if (isLoading.value) return;

    if (mediaFileList.isEmpty || _emptyExternal()) {
      dialogService.showErrorSnackbar(
        title: 'Gagal!',
        'Masukkan minimal satu foto',
      );
      return;
    }

    // debugPrint('Simpan PO');

    isLoading.value = true;

    try {
      String? lat;
      String? long;

      if (jenisArmada.value.toLowerCase() == 'external') {
        final position = await getDriverLocation();

        if (position == null) {
          // Tampilkan pesan gagal mendapatkan lokasi.
          _popupError();
          return;
        }

        lat = position.latitude.toString();
        long = position.longitude.toString();
      }

      final result = await endingOrderUseCase.call(
        ParamsEndingOrder(
          role: AppRole.current!.name.toLowerCase(),
          statusChecker2: statusChecker2.value,
          statusTransportation: jenisArmada.value.toUpperCase(),
          invoice: noInvoice.value,
          desc: fieldController.text,
          lat: lat,
          long: long,
          isDriverCollector: isDriverCollector.value,
          driverExternal: extDriverName.text,
          mobilExternal: extNopolTransportion.text,
          images: mediaFileList,
          imagesTransportation: mediaFileListTransportation,
          imagesInvoice: mediaFileListInfoInvoice,
        ),
      );

      switch (result) {
        case Success(:final data):
          debugPrint('Data Item Product: $data');
          dialogService.showSuccessDefaultDialog(
            title: 'Success',
            message: 'Berhasil Menyimpan Pesanan',
            onPressed1: () {
              if (AppRole.isChecker2 &&
                  statusChecker2.value != 'completed' &&
                  data.totalPoPendingCheck2 == '0') {
                debugPrint('==== CHECKER 2 => LOADER ====');
                GetStorage().write('status_checker2', 'completed');

                ///// ========== KE HALAMAN LIST PESANAN =========== /////
                GetStorage().remove('city');
                GetStorage().remove('colorRit');
                GetStorage().remove('tanggalRit');

                GetStorage().remove('noInvoice');

                if (routeStackService.contains(Routes.LIST_ORDER)) {
                  listOrderController.afterEnding();
                  Get.until(
                    (route) => route.settings.name == Routes.LIST_ORDER,
                  );
                } else {
                  Get.offAllNamed(
                    Routes.LIST_ORDER,
                    arguments: {
                      'routeFrom': 'endingOrder',
                      'isRitToday': isRitToday.value,
                    },
                  );
                }
              } else {
                GetStorage().remove('noInvoice');
                // GetStorage().remove('status_checker2');

                if (AppRole.isDriver) {
                  if (Get.isRegistered<RitController>()) {
                    ritController.afterEnding();
                  }

                  if (routeStackService.contains(Routes.RIT_INFORMATION)) {
                    Get.until(
                      (route) => route.settings.name == Routes.RIT_INFORMATION,
                    );
                  } else {
                    Get.offAllNamed(
                      Routes.RIT_INFORMATION,
                      arguments: {
                        'city': rit.value,
                        'colorRit': colorRit.value,
                        'tanggalRit': dateRit.value,
                        'routeFrom': 'endingOrder',
                        'isRitToday': isRitToday.value,
                      },
                    );
                  }
                  return;
                }

                if (AppRole.isChecker2 && data.totalPoPendingLoader == '0') {
                  GetStorage().write('status_checker2', 'completed');
                  GetStorage().remove('city');
                  GetStorage().remove('colorRit');
                  GetStorage().remove('tanggalRit');
                  GetStorage().remove('noInvoice');

                  listOrderController.homeController.getLocalRit();

                  if (routeStackService.contains(Routes.HOME)) {
                    Get.until((route) => route.settings.name == Routes.HOME);
                  } else {
                    Get.offAllNamed(Routes.HOME);
                  }
                  return;
                }

                ///// ========== KE HALAMAN LIST PESANAN =========== /////

                if (routeStackService.contains(Routes.LIST_ORDER)) {
                  listOrderController.afterEnding();
                  Get.until(
                    (route) => route.settings.name == Routes.LIST_ORDER,
                  );
                } else {
                  Get.offAllNamed(
                    Routes.LIST_ORDER,
                    arguments: {
                      'routeFrom': 'endingOrder',
                      'city': rit.value,
                      'tanggalRit': dateRit.value,
                      'colorRit': colorRit.value,
                      'isRitToday': isRitToday.value,
                    },
                  );
                }
              }
            },
          );

        case ErrorResult(:final message):
          debugPrint('Error Simpan Pesanan: $message');
          if (Get.isDialogOpen == true) Get.back();
          String pesan = message;

          if (message.contains('Bad state: No element')) {
            pesan =
                'Kemungkinan pesanan sudah disimpan sebelumnya. Silakan cek di history pesanan.';
          }
          // loadState.value = LoadState.error;
          dialogService.showError(
            'Failed',
            pesan,
            singleButton: false,
            titleButton1: 'Kembali',
            titleButton2: 'Ulangi',
            color2: const Color(0xFF2ED471),
            onPressed1: () {
              if (Get.isDialogOpen == true) Get.back();
            },
            onPressed2: () async {
              // await hiveService.write(HiveKeys.firstArriveDriver, params);
              if (Get.isDialogOpen == true) Get.back();
              saveOrder();
            },
          );
      }
    } catch (e) {
      debugPrint('Error Simpan Pesanan: $e');
      if (Get.isDialogOpen == true) Get.back();
      // loadState.value = LoadState.error;
      dialogService.showError(
        'Failed',
        'Error Simpan Pesanan\n$e',
        singleButton: false,
        titleButton1: 'Kembali',
        titleButton2: 'Ulangi',
        color2: const Color(0xFF2ED471),
        onPressed1: () {
          if (Get.isDialogOpen == true) Get.back();
        },
        onPressed2: () async {
          // await hiveService.write(HiveKeys.firstArriveDriver, params);
          if (Get.isDialogOpen == true) Get.back();
          saveOrder();
        },
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> pendingProduct() async {
    if (isLoading.value) return;

    if (mediaFileList.isEmpty) {
      dialogService.showErrorSnackbar(
        title: 'Gagal!',
        'Masukkan minimal satu foto',
      );
      return;
    }
    isLoading.value = true;

    try {
      final result = await endingOrderUseCase.callPendingOrder(
        ParamsEndingOrder(
          jenisCancel: 'satuan',
          role: AppRole.current!.name.toLowerCase(),
          statusChecker2: statusChecker2.value,
          invoice: noInvoice.value,
          desc: fieldController.text,
          images: mediaFileList,
        ),
      );

      switch (result) {
        case Success(:final data):
          debugPrint('Data Item Product: $data');
          dialogService.showSuccessDefaultDialog(
            title: 'Success',
            message: 'Berhasil Menunda Pesanan',
            onPressed1: () {
              GetStorage().remove('noInvoice');

              if (routeStackService.contains(Routes.LIST_ORDER)) {
                listOrderController.afterEnding();
                Get.until((route) => route.settings.name == Routes.LIST_ORDER);
              } else {
                Get.offAllNamed(
                  Routes.LIST_ORDER,
                  arguments: {
                    'routeFrom': 'endingOrder',
                    'isRitToday': isRitToday.value,
                  },
                );
              }
              // Get.offAllNamed(
              //   Routes.LIST_ORDER,
              //   arguments: {
              //     'routeFrom': 'endingOrder',
              //     'city': rit.value,
              //     'tanggalRit': dateRit.value,
              //     'colorRit': colorRit.value,
              //     'isRitToday': isRitToday.value,
              //   },
              // );
            },
          );

        case ErrorResult(:final message):
          if (Get.isDialogOpen == true) Get.back();
          // loadState.value = LoadState.error;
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
            onPressed2: () async {
              if (Get.isDialogOpen == true) Get.back();
              pendingProduct();
            },
          );
      }
    } catch (e) {
      debugPrint('Error Simpan Pesanan: $e');
      if (Get.isDialogOpen == true) Get.back();
      // loadState.value = LoadState.error;
      dialogService.showError(
        'Failed',
        'Error Pending Pesanan\n$e',
        singleButton: false,
        titleButton1: 'Kembali',
        titleButton2: 'Ulangi',
        color2: const Color(0xFF2ED471),
        onPressed1: () {
          if (Get.isDialogOpen == true) Get.back();
        },
        onPressed2: () async {
          if (Get.isDialogOpen == true) Get.back();
          pendingProduct();
        },
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> pendingPoDriver() async {
    if (isLoading.value) return;

    if (mediaFileList.isEmpty) {
      dialogService.showErrorSnackbar(
        title: 'Gagal!',
        'Masukkan minimal satu foto',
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

      final result = await endingOrderUseCase.callPendingOrderDriver(
        ParamsTroubleRIT(
          invoicePO: noInvoice.value,
          noRIT: rit.value,
          tanggalRIT: dateRit.value,
          troubleRIT: EnumTroubleRIT.satuan,
          desc: pendingReasonSelected.value != 'Lainnya'
              ? pendingReasonSelected.value
              : fieldController.text,
          lat: lat,
          long: long,
          images: mediaFileList,
        ),
      );

      switch (result) {
        case Success(:final data):
          debugPrint('Data Item Product: $data');
          dialogService.showSuccessDefaultDialog(
            title: 'Success',
            message: 'Berhasil Menunda Pesanan',
            onPressed1: () {
              GetStorage().remove('noInvoice');
              if (Get.isRegistered<RitController>()) {
                ritController.afterEnding();
              }

              if (routeStackService.contains(Routes.RIT_INFORMATION)) {
                Get.until(
                  (route) => route.settings.name == Routes.RIT_INFORMATION,
                );
              } else {
                Get.offAllNamed(
                  Routes.RIT_INFORMATION,
                  arguments: {
                    'city': rit.value,
                    'colorRit': colorRit.value,
                    'tanggalRit': dateRit.value,
                    'routeFrom': 'endingOrder',
                    'isRitToday': isRitToday.value,
                  },
                );
              }
              // Get.offAllNamed(
              //   Routes.RIT_INFORMATION,
              //   arguments: {
              //     'city': rit.value,
              //     'colorRit': colorRit.value,
              //     'tanggalRit': dateRit.value,
              //     'routeFrom': 'endingOrder',
              //     'isRitToday': isRitToday.value,
              //   },
              // );
            },
          );

        case ErrorResult(:final message):
          if (Get.isDialogOpen == true) Get.back();
          // loadState.value = LoadState.error;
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
            onPressed2: () async {
              if (Get.isDialogOpen == true) Get.back();
              pendingPoDriver();
            },
          );
      }
    } catch (e) {
      if (Get.isDialogOpen == true) Get.back();
      // loadState.value = LoadState.error;
      dialogService.showError(
        'Failed',
        e.toString(),
        singleButton: false,
        titleButton1: 'Kembali',
        titleButton2: 'Ulangi',
        color2: const Color(0xFF2ED471),
        onPressed1: () {
          if (Get.isDialogOpen == true) Get.back();
        },
        onPressed2: () async {
          if (Get.isDialogOpen == true) Get.back();
          pendingPoDriver();
        },
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> saveArriveDriver() async {
    if (isLoading.value) return;

    if (_getMessageEmptyDriverPO() != null) {
      dialogService.showErrorDefaultSnackbar(
        context: Get.context!,
        title: 'Gagal!',
        message: _getMessageEmptyDriverPO() ?? 'Lengkapi data terlebih dahulu',
      );
      return;
    }

    // ParamsEndingOrder params;
    // final offlineData =
    //     await hiveService.read(HiveKeys.firstArriveDriver)
    //         as ParamsEndingOrder?;

    isLoading.value = true;

    // if (offlineData != null) {
    //   params = offlineData;
    // } else {
    //   params = ParamsEndingOrder(
    //     invoice: noInvoice.value,
    //     // lat: lat,
    //     // long: long,
    //     paymentMethod: selectedPaymentType.value,
    //     paymentNominal: fieldController.text.replaceAll(',', ''),
    //     statusChecker2: statusChecker2.value,
    //     isDriverCollector: isDriverCollector.value,
    //     dateDraft: DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now()),
    //     images: mediaFileList,
    //     imagesDriver: ImagesDriverModel(
    //       imagesTransportation: mediaFileList,
    //       imagesMerchant: mediaFileFrontMerchant,
    //       imagesAllItem: mediaFileListAllItem,
    //       imagesHandover: mediaFileListInfoInvoice,
    //       imagesPayment: mediaFileListPaymentType,
    //     ),
    //   );
    // }

    // debugPrint('LOLOS!!!');

    try {
      final position = await getDriverLocation();

      if (position == null) {
        // Tampilkan pesan gagal mendapatkan lokasi.
        _popupError();
        return;
      }

      final lat = position.latitude.toString();
      final long = position.longitude.toString();

      if (lat.isEmpty || long.isEmpty) {
        return;
      }

      final result = await endingOrderUseCase.callArriveDriver(
        statusButton: statusButton.value,
        params: ParamsEndingOrder(
          invoice: noInvoice.value,
          lat: lat,
          long: long,
          paymentMethod: selectedPaymentType.value,
          paymentNominal: fieldController.text.replaceAll(',', ''),
          statusChecker2: statusChecker2.value,
          isDriverCollector: isDriverCollector.value,
          dateDraft: DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now()),
          images: mediaFileList,
          imagesDriver: ImagesDriverModel(
            imagesTransportation: mediaFileList,
            imagesMerchant: mediaFileFrontMerchant,
            imagesAllItem: mediaFileListAllItem,
            imagesHandover: mediaFileListInfoInvoice,
            imagesPayment: mediaFileListPaymentType,
          ),
        ),
      );

      switch (result) {
        case Success(:final data):
          debugPrint('Data Item Product: $data');
          if (statusButton.value == EnumButtonEndingOrder.savePO) {
            driverStatusProcessModel.value.statusArrive = true;
            statusButton.value = EnumButtonEndingOrder.saveDriverPO;
            mediaFileList.clear();
            mediaFileFrontMerchant.clear();
            GetStorage().write('buttonEndingDriver', statusButton.value.name);
            dialogService.showSuccessDefaultDialog(
              title: 'Success',
              message: 'Berhasil Menyimpan Data',
              onPressed1: () {
                if (Get.isDialogOpen == true) {
                  Get.back();
                }
              },
            );
            return;
          }

          dialogService.showSuccessDefaultDialog(
            title: 'Success',
            message: 'Berhasil Menyimpan Pesanan',
            onPressed1: () {
              GetStorage().remove('noInvoice');
              GetStorage().remove('status_driver');
              GetStorage().remove('isTakeToTheRoad');
              GetStorage().remove('buttonEndingDriver');

              mediaFileList.clear();
              mediaFileListAllItem.clear();
              mediaFileListInfoInvoice.clear();
              mediaFileListPaymentType.clear();

              if (Get.isRegistered<RitController>()) {
                ritController.afterEnding();
              }

              if (routeStackService.contains(Routes.RIT_INFORMATION)) {
                Get.until(
                  (route) => route.settings.name == Routes.RIT_INFORMATION,
                );
              } else {
                Get.offAllNamed(
                  Routes.RIT_INFORMATION,
                  arguments: {
                    'city': rit.value,
                    'colorRit': colorRit.value,
                    'tanggalRit': dateRit.value,
                    'routeFrom': 'endingOrder',
                    'isRitToday': isRitToday.value,
                  },
                );
              }
            },
          );

        case ErrorResult(:final message):
          debugPrint('Error Simpan Pesanan: $message');
          if (Get.isDialogOpen == true) Get.back();
          String pesan = message;

          if (message.contains('Bad state: No element')) {
            pesan =
                'Kemungkinan pesanan sudah disimpan sebelumnya. Silakan cek di history pesanan.';
          }
          // loadState.value = LoadState.error;
          dialogService.showError(
            'Failed',
            pesan,
            singleButton: false,
            titleButton1: 'Kembali',
            titleButton2: 'Ulangi',
            color2: const Color(0xFF2ED471),
            onPressed1: () {
              if (message.contains(
                'Anda belum melakukan laporan tiba di lokasi.',
              )) {
                fieldController.clear();
                fieldReasonInvController.clear();
                mediaFileList.clear();
                mediaFileListAllItem.clear();
                mediaFileFrontMerchant.clear();
                mediaFileListInfoInvoice.clear();
                mediaFileListPaymentType.clear();
                mediaFileListTransportation.clear();
                extNopolTransportion.clear();
                extDriverName.clear();

                statusButton.value = EnumButtonEndingOrder.savePO;
              }
              Get.back();
            },
            onPressed2: () async {
              // await hiveService.write(HiveKeys.firstArriveDriver, params);
              if (Get.isDialogOpen == true) Get.back();
              saveArriveDriver();
            },
          );
      }
    } catch (e) {
      if (Get.isDialogOpen == true) Get.back();
      // loadState.value = LoadState.error;
      dialogService.showError(
        'Failed',
        e.toString(),
        singleButton: false,
        titleButton1: 'Kembali',
        titleButton2: 'Ulangi',
        color2: const Color(0xFF2ED471),
        onPressed1: () {
          if (Get.isDialogOpen == true) Get.back();
        },
        onPressed2: () async {
          // await hiveService.write(HiveKeys.firstArriveDriver, params);
          if (Get.isDialogOpen == true) Get.back();
          saveArriveDriver();
        },
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> saveArriveCollector() async {
    debugPrint('saveArriveCollector');
    if (isLoading.value) return;

    // debugPrint('INVOICE: ${noInvoice.value}');
    // debugPrint('NO ROUTE: ${noRoute.value}');
    // debugPrint('NOTA ROUTE: ${notaRoute.value}');
    // debugPrint('ID DETAIL: ${idDetail.value}');
    // debugPrint('ID PIUTANG: ${idPiutang.value}');

    if (_getEmptyMessageInv() != null) {
      dialogService.showErrorSnackbar(
        title: 'Gagal!',
        _getEmptyMessageInv() ?? '',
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

      final result = await endingOrderUseCase.callFirstArriveCollector(
        params: ParamsEndingOrder(
          invoice: noInvoice.value,
          noRoute: noRoute.value,
          notaRoute: notaRoute.value,
          idDetail: idDetail.value,
          idPiutang: idPiutang.value,
          lat: lat,
          long: long,
          statusChecker2: statusChecker2.value,
          images: mediaFileList,
          imagesDriver: ImagesDriverModel(
            imagesMerchant: mediaFileFrontMerchant,
          ),
        ),
      );

      switch (result) {
        case Success():
          collectorStatusProcess.value.statusArrive = true;
          statusButton.value = EnumButtonEndingOrder.saveCollectorInv;
          mediaFileList.clear();
          mediaFileFrontMerchant.clear();
          resetInv();
          GetStorage().write('buttonEndingDriver', statusButton.value.name);
          dialogService.showSuccessSnackbar('Berhasil Menyimpan Data!');

        case ErrorResult(:final message):
          if (Get.isDialogOpen == true) Get.back();
          // loadState.value = LoadState.error;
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
            onPressed2: () async {
              if (Get.isDialogOpen == true) Get.back();
              saveArriveCollector();
            },
          );
      }
    } catch (e) {
      if (Get.isDialogOpen == true) Get.back();
      // loadState.value = LoadState.error;
      dialogService.showError(
        'Failed',
        e.toString(),
        singleButton: false,
        titleButton1: 'Kembali',
        titleButton2: 'Ulangi',
        color2: const Color(0xFF2ED471),
        onPressed1: () {
          if (Get.isDialogOpen == true) Get.back();
        },
        onPressed2: () async {
          if (Get.isDialogOpen == true) Get.back();
          saveArriveCollector();
        },
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> savePaymentCollector() async {
    if (isLoading.value) return;

    if (_getEmptyMessageInv() != null) {
      dialogService.showErrorSnackbar(
        title: 'Gagal!',
        _getEmptyMessageInv() ?? '',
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

      final result = await endingOrderUseCase.callPaymentCollector(
        params: ParamsEndingOrder(
          paymentStatus: statusPaymentInv.value,
          invoice: noInvoice.value,
          noRoute: noRoute.value,
          notaRoute: notaRoute.value,
          idDetail: idDetail.value,
          idPiutang: idPiutang.value,
          lat: lat,
          long: long,
          statusChecker2: statusChecker2.value,
          // JIKA ADA PEMBAYARAN
          paymentMethod: selectedPaymentType.value,
          paymentNominal: fieldController.text.replaceAll(',', ''),
          imagesPayment: mediaFileListPaymentType,
          // JIKA TIDAK ADA PEMBAYARAN
          paymentNoteCustomer: fieldController.text,
          desc: fieldReasonInvController.text,
        ),
      );

      switch (result) {
        case Success():
          dialogService.showSuccessDefaultDialog(
            title: 'Success',
            message: 'Berhasil Menyimpan Pesanan',
            titleButton1: 'Oke',
            onPressed1: () {
              GetStorage().remove('noInvoice');
              GetStorage().remove('status_driver');
              GetStorage().remove('isTakeToTheRoad');
              GetStorage().remove('buttonEndingDriver');

              mediaFileList.clear();
              mediaFileListAllItem.clear();
              mediaFileListInfoInvoice.clear();
              mediaFileListPaymentType.clear();

              if (Get.isRegistered<RitController>()) {
                ritController.afterEnding();
              }

              if (routeStackService.contains(Routes.RIT_INFORMATION)) {
                Get.until(
                  (route) => route.settings.name == Routes.RIT_INFORMATION,
                );
              } else {
                Get.offAllNamed(
                  Routes.RIT_INFORMATION,
                  arguments: {
                    'city': rit.value,
                    'colorRit': colorRit.value,
                    'tanggalRit': dateRit.value,
                    'routeFrom': 'endingOrder',
                    'isRitToday': isRitToday.value,
                  },
                );
              }
            },
          );

        case ErrorResult(:final message):
          if (Get.isDialogOpen == true) Get.back();
          // loadState.value = LoadState.error;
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
            onPressed2: () async {
              if (Get.isDialogOpen == true) Get.back();
              savePaymentCollector();
            },
          );
      }
    } catch (e) {
      if (Get.isDialogOpen == true) Get.back();
      // loadState.value = LoadState.error;
      dialogService.showError(
        'Failed',
        e.toString(),
        singleButton: false,
        titleButton1: 'Kembali',
        titleButton2: 'Ulangi',
        color2: const Color(0xFF2ED471),
        onPressed1: () {
          if (Get.isDialogOpen == true) Get.back();
        },
        onPressed2: () async {
          if (Get.isDialogOpen == true) Get.back();
          savePaymentCollector();
        },
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> getPaymentMethod() async {
    if (isLoading.value) return;

    isLoading.value = true;

    try {
      final result = await endingOrderUseCase.callGetPaymentMethod();
      paymentTypeList.clear();
      paymentTypeList.add(PaymentMethodEntity(bankName: 'Tunai'));

      switch (result) {
        case Success(:final data):
          debugPrint('Data Item Product: $data');
          paymentTypeList.addAll(data);

        case ErrorResult(:final message):
          if (Get.isDialogOpen == true) Get.back();
          // loadState.value = LoadState.error;
          dialogService.showError('Failed', message);
      }
    } catch (e) {
      if (Get.isDialogOpen == true) Get.back();
      // loadState.value = LoadState.error;
      dialogService.showError('Failed', e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  // =================== LOCATION =================== //

  Future<void> _startLocation() async {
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

  // =================== DIALOG =================== //

  void succesSavePO({EndingOrderEntity? data}) {
    dialogService.showSuccessDefaultDialog(
      title: 'Success',
      message: 'Berhasil Menyimpan Pesanan',
      onPressed1: () {
        GetStorage().remove('noInvoice');
        GetStorage().remove('status_driver');

        if (Get.isRegistered<RitController>()) {
          ritController.afterEnding();
        }

        if (routeStackService.contains(Routes.RIT_INFORMATION)) {
          Get.until((route) => route.settings.name == Routes.RIT_INFORMATION);
        } else {
          Get.offAllNamed(
            Routes.RIT_INFORMATION,
            arguments: {
              'city': rit.value,
              'colorRit': colorRit.value,
              'tanggalRit': dateRit.value,
              'routeFrom': 'endingOrder',
              'isRitToday': isRitToday.value,
            },
          );
        }
      },
    );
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

  bool _emptyExternal() {
    if (AppRole.isChecker2 &&
        jenisArmada.value.toLowerCase() == 'external' &&
        statusChecker2.value == 'completed' &&
        (mediaFileListTransportation.isEmpty ||
            mediaFileListInfoInvoice.isEmpty)) {
      return true; // Ada yang kosong
    }
    return false;
  }

  String? _getMessageEmptyDriverPO() {
    // debugPrint('Status Button: ${statusButton.value}');
    // debugPrint('Media File List All Item: ${mediaFileListAllItem.length}');
    // debugPrint(
    //   'Media File List Info Invoice: ${mediaFileListInfoInvoice.length}',
    // );
    // debugPrint(
    //   'Media File List Payment Type: ${mediaFileListPaymentType.length}',
    // );
    // debugPrint('Field Controller: ${fieldController.text}');

    if (statusButton.value == EnumButtonEndingOrder.saveDriverPO) {
      if (mediaFileListAllItem.isEmpty) {
        return 'Foto All Item belum diupload!';
      }
      if (mediaFileListInfoInvoice.isEmpty) {
        return 'Foto Invoice belum diupload!'; // Ada yang kosong
      }

      // Gunakan konstanta/enum jika ada, misal: PaymentType.lunas.name
      if (selectedInfoInvoice.value == 'Lunas') {
        if (fieldController.text.isEmpty) {
          return 'Masukkan nominal pembayaran!';
        }
        if (mediaFileListPaymentType.isEmpty) {
          return 'Foto Bukti pembayaran belum diupload!'; // Ada yang kosong
        }
      }
    } else {
      if (mediaFileList.isEmpty) {
        return 'Foto Bukti Armada Sampai belum diupload!';
      }
      if (mediaFileFrontMerchant.isEmpty) {
        return 'Foto Toko belum diupload!'; // Ada yang kosong
      }
    }

    // Jika semua kondisi di atas lolos, berarti tidak ada yang kosong
    return null;
  }

  String? _getEmptyMessageInv() {
    if (statusButton.value == EnumButtonEndingOrder.savePO) {
      if (mediaFileFrontMerchant.isEmpty) {
        return 'Foto Toko belum diupload!';
      }

      if (mediaFileList.isEmpty) {
        return 'Foto Bukti Tagihan belum diupload!';
      }
    }

    if (statusButton.value == EnumButtonEndingOrder.saveCollectorInv) {
      if (statusPaymentInv.value) {
        if (fieldController.text.isEmpty) {
          return 'Masukkan nominal pembayaran!';
        }

        if (mediaFileListPaymentType.isEmpty) {
          return 'Foto Bukti pembayaran belum diupload!';
        }
      } else {
        if (fieldReasonInvController.text.isEmpty) {
          return 'Masukkan keterangan tambahan terlebih dahulu!';
        }
      }
    }

    return null;
  }
}
