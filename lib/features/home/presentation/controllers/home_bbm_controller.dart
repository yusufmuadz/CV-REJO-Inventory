import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../../core/result/result_custom.dart';
import '../../../../core/services/dialog_service.dart';
import '../../../../utils/loading_custom.dart';
import '../../../list_order/domain/entities/rit_list_entity.dart';
import '../../../list_order/domain/params/get_rit_param.dart';
import '../../../list_order/domain/params/get_transaction_param.dart';
import '../../../list_order/domain/usecases/list_order_usecase.dart';
import '../../domain/entities/bbm_entity.dart';
import '../../domain/params/isi_bbm_param.dart';
import '../../domain/usecases/get_home_usecase.dart';
import 'home_controller.dart';

class HomeBbmController extends GetxController {
  final GetHomeUseCase homeUseCase;
  final ListOrderUseCase listOrderUseCase;

  HomeBbmController({
    required this.homeUseCase,
    required this.listOrderUseCase,
  });

  HomeController get masterController => Get.find<HomeController>();

  final isLoading = false.obs;
  final isLoadingDialog = false.obs;
  final loadState = LoadState.initial.obs;
  final dialogService = Get.find<DialogService>();

  final formKey = GlobalKey<FormState>();

  final date = DateFormat('dd MMMM yyyy').format(DateTime.now()).obs;
  final dateList = DateFormat('dd MMMM yyyy').format(DateTime.now()).obs;

  final isiAwalController = TextEditingController();
  final inputNopolController = TextEditingController();
  final descController = TextEditingController();
  final nominalController = TextEditingController();
  final paymentMethodController = TextEditingController();

  final mediaFileListFront = <XFile>[].obs;
  final mediaFilesAwalSegel = <XFile>[].obs;
  final mediaFilesDispenserAwalPengisian = <XFile>[].obs;
  final mediaFilesPengisianTangkiFull = <XFile>[].obs;
  final mediaFilesDispenserAkhirPengisian = <XFile>[].obs;
  final mediaFilesSegelBaru = <XFile>[].obs;
  final mediaFilesNota = <XFile>[].obs;

  final selectedRit = ''.obs;
  final selectedRouteRit = ''.obs;

  final listRit = <RitListEntity>[].obs;
  final listBbm = <BbmEntity>[].obs;
  final errorMessageGetRit = ''.obs;

  final currentPage = 1.obs;

  @override
  void onInit() {
    super.onInit();

    debugPrint('🟢 BBM CREATED: ${hashCode}');
  }

  @override
  void onClose() {
    debugPrint('🔴 BBM CLOSED: ${hashCode}');

    // debugPrintStack(
    //   label: '🔥 HomeBbmController onClose dipanggil dari:',
    //   maxFrames: 15,
    // );

    isiAwalController.dispose();
    inputNopolController.dispose();
    descController.dispose();
    nominalController.dispose();
    paymentMethodController.dispose();

    debugPrint('On Close BBM');

    super.onClose();
  }

  // void testGetCurrentLocation() async {
  //   if (isLoadingDialog.value) return;
  //   isLoadingDialog.value = true;
  //   final position = await locationService.getLatestLocationLightweight();

  //   debugPrint('Latitude: ${position.latitude}');
  //   debugPrint('Longitude: ${position.longitude}');
  //   isLoadingDialog.value = false;
  // }

  Future<void> testGetCurrentLocationStream() async {
    final position = await masterController.getDriverLocation();

    if (position == null) {
      // Tampilkan pesan gagal mendapatkan lokasi.
      return;
    }

    final latitude = position.latitude;
    final longitude = position.longitude;

    debugPrint('Latitude: $latitude');
    debugPrint('Longitude: $longitude');

    // Lanjutkan request API.
  }

  void retryFetchBbm() => getBbm(isRefresh: loadState.value == LoadState.error);

  Future<void> getBbm({bool isRefresh = false}) async {
    try {
      loadState.value = (isRefresh || currentPage.value == 1)
          ? LoadState.initial
          : LoadState.loadingMore;

      if (isRefresh) {
        listBbm.clear();
        currentPage.value = 1;
      }

      final formatDate = DateFormat(
        'yyyy-MM-dd',
      ).format(DateFormat('dd MMMM yyyy').parse(dateList.value));

      final result = await homeUseCase.callGetBbm(
        ParamsGetTransaction(
          limit: '10',
          page: currentPage.value.toString(),
          dateRit: formatDate,
        ),
      );

      switch (result) {
        case Success(:final data):
          if (data.isEmpty) {
            if (isRefresh && currentPage.value == 1) {
              loadState.value = LoadState.idle;
            } else {
              loadState.value = LoadState.noMore;
            }
            return;
          }

          listBbm.addAll(data);
          loadState.value = LoadState.idle;

        case ErrorResult(:final message):
          if (Get.isBottomSheetOpen == true || Get.isDialogOpen == true)
            Get.back();
          loadState.value = LoadState.error;
          dialogService.showError('Failed', message);
      }
    } catch (e, stacktrace) {
      debugPrint('Satcktrace BBM $stacktrace');
      if (Get.isBottomSheetOpen == true || Get.isDialogOpen == true) Get.back();
      loadState.value = LoadState.error;
      dialogService.showError('Failed', 'Error => $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> getRit() async {
    if (isLoadingDialog.value) return;
    isLoadingDialog.value = true;
    errorMessageGetRit.value = '';

    try {
      final formatDate = DateFormat(
        'yyyy-MM-dd',
      ).format(DateFormat('dd MMMM yyyy').parse(date.value));

      final result = await listOrderUseCase.callGetRit(
        ParamGetRIT(isPastRit: false, date: formatDate, isRitBbm: true),
      );

      switch (result) {
        case Success(:final data):
          listRit.value = data;

        case ErrorResult(:final message):
          if (Get.isBottomSheetOpen == true) Get.back();
          errorMessageGetRit.value = message;
        // dialogService.showError('Failed', message);
      }
    } catch (e) {
      if (Get.isBottomSheetOpen == true) Get.back();
      errorMessageGetRit.value = 'Error => $e';
      // dialogService.showError('Failed', 'Error => $e');
    } finally {
      isLoadingDialog.value = false;
      // getLoadState.value = LoadState.idle;
    }
  }

  void addBbm(BbmEntity bbm) async {
    if (isLoadingDialog.value) return;

    if (_getEmptyMessage() != null) {
      dialogService.showErrorSnackbar(_getEmptyMessage()!);
      return;
    }

    if (!formKey.currentState!.validate()) {
      return;
    }

    isLoadingDialog.value = true;

    try {
      final formatDate = DateFormat(
        'yyyy-MM-dd',
      ).format(DateFormat('dd MMMM yyyy').parse(date.value));

      final position = await masterController.getDriverLocation();

      if (position == null) {
        // Tampilkan pesan gagal mendapatkan lokasi.
        _popupError(
          singleButton: true,
          message:
              'Gagal mendapatkan lokasi\nSilakan tunggu beberapa saat dan coba lagi',
        );
        return;
      }

      final lat = position.latitude.toString();
      final long = position.longitude.toString();

      final result = await homeUseCase.callPostIsiBbm(
        ParamsIsiBbm(
          noRit: selectedRit.value,
          dateRit: formatDate,
          fieldKm: isiAwalController.text,
          fieldNopol: inputNopolController.text,
          fieldDesc: descController.text,
          paymentNominal: nominalController.text,
          paymentMethod: paymentMethodController.text,
          lat: lat,
          long: long,
          imagesFrontTransportation: bbm.mediaFilesFront,
          imagesSealBefore: bbm.mediaFilesAwalSegel,
          imagesSealAfter: bbm.mediaFilesSegelBaru,
          imagesDispenserAwal: bbm.mediaFilesDispenserAwalPengisian,
          imagesDispenserAkhir: bbm.mediaFilesDispenserAkhirPengisian,
          imagesPengisianFull: bbm.mediaFilesPengisianTangkiFull,
          imagesBuktiPembayaran: bbm.mediaFilesNota,
        ),
      );

      switch (result) {
        case Success(:final data):
          // listBbm.add(bbm);
          clearForm();
          clearImage();

          if (Get.isDialogOpen == true || Get.isBottomSheetOpen == true) {
            Get.back();
          }

          dialogService.showSuccessDefaultDialog(
            title: 'Success',
            message:
                'Berhasil Menyimpan BBM.\nSilakan refresh kembali untuk mendapatkan data terbaru',
            onPressed1: () {
              Get.back();
            },
          );

        case ErrorResult(:final message):
          // if (Get.isDialogOpen == true || Get.isBottomSheetOpen == true) {
          //   Get.back();
          // }
          dialogService.showError(
            'Failed',
            message,
            singleButton: false,
            titleButton1: 'Kembali',
            titleButton2: 'Ulangi',
            color2: const Color(0xFF2ED471),
            onPressed1: () {
              if (Get.isBottomSheetOpen == true || Get.isDialogOpen == true)
                Get.back();
            },
            onPressed2: () async {
              if (Get.isBottomSheetOpen == true || Get.isDialogOpen == true)
                Get.back();
              addBbm(bbm);
            },
          );
      }
    } catch (e) {
      if (Get.isBottomSheetOpen == true || Get.isDialogOpen == true) Get.back();

      dialogService.showError(
        'Failed',
        'Error Simpan BBM\n$e',
        singleButton: false,
        titleButton1: 'Kembali',
        titleButton2: 'Ulangi',
        color2: const Color(0xFF2ED471),
        onPressed1: () {
          if (Get.isBottomSheetOpen == true || Get.isDialogOpen == true)
            Get.back();
        },
        onPressed2: () async {
          if (Get.isBottomSheetOpen == true || Get.isDialogOpen == true)
            Get.back();
          addBbm(bbm);
        },
      );
    } finally {
      isLoadingDialog.value = false;
    }
  }

  void _popupError({
    bool singleButton = false,
    required String message,
    Function()? onPressed2,
  }) {
    dialogService.showError(
      'Failed',
      message,
      singleButton: singleButton,
      titleButton1: 'Kembali',
      titleButton2: 'Ulangi',
      color2: const Color(0xFF2ED471),
      onPressed1: () {
        if (Get.isBottomSheetOpen == true || Get.isDialogOpen == true)
          Get.back();
      },
      onPressed2: onPressed2,
    );
  }

  void clearForm() {
    isiAwalController.clear();
    inputNopolController.clear();
    descController.clear();
    nominalController.clear();
    paymentMethodController.clear();
  }

  void clearImage() {
    mediaFileListFront.clear();
    mediaFilesAwalSegel.clear();
    mediaFilesDispenserAwalPengisian.clear();
    mediaFilesPengisianTangkiFull.clear();
    mediaFilesDispenserAkhirPengisian.clear();
    mediaFilesSegelBaru.clear();
    mediaFilesNota.clear();
  }

  String? _getEmptyMessage() {
    if (selectedRit.isEmpty || selectedRouteRit.isEmpty) {
      return 'Silakan pilih RIT terlebih dahulu';
    }

    if (isiAwalController.text.isEmpty) {
      return 'Isi awal tidak boleh kosong';
    }

    if (inputNopolController.text.isEmpty) {
      return 'Nomor nopol tidak boleh kosong';
    }

    // if (descController.text.isEmpty) {
    //   return 'Deskripsi tidak boleh kosong';
    // }

    // if (nominalController.text.isEmpty) {
    //   return 'Nominal tidak boleh kosong';
    // }

    // if (paymentMethodController.text.isEmpty) {
    //   return 'Metode pembayaran tidak boleh kosong';
    // }

    if (mediaFileListFront.isEmpty) {
      return 'Foto awal tidak boleh kosong';
    }

    if (mediaFilesAwalSegel.isEmpty) {
      return 'Foto awal segel tidak boleh kosong';
    }

    if (mediaFilesDispenserAwalPengisian.isEmpty) {
      return 'Foto dispenser awal pengisian tidak boleh kosong';
    }

    if (mediaFilesPengisianTangkiFull.isEmpty) {
      return 'Foto pengisian tangki full tidak boleh kosong';
    }

    if (mediaFilesDispenserAkhirPengisian.isEmpty) {
      return 'Foto dispenser akhir pengisian tidak boleh kosong';
    }

    if (mediaFilesSegelBaru.isEmpty) {
      return 'Foto segel baru tidak boleh kosong';
    }

    if (mediaFilesNota.isEmpty) {
      return 'Foto nota tidak boleh kosong';
    }
    return null;
  }

  Future<void> datePickerOnChanged(
    BuildContext context, {
    bool isInput = true,
  }) async {
    final format = DateFormat('dd MMMM yyyy');
    DateTime initialDate = DateTime.now();

    if (isInput && date.isNotEmpty) {
      initialDate = format.parse(date.value);
    } else {
      initialDate = format.parse(dateList.value);
    }

    final selectedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(data: Theme.of(context).copyWith(), child: child!);
      },
    );

    if (selectedDate != null) {
      if (isInput) {
        date.value = format.format(selectedDate);
        selectedRit.value = '';
        selectedRouteRit.value = '';
        getRit();
      } else {
        dateList.value = format.format(selectedDate);
        getBbm(isRefresh: true);
      }
    }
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
      getBbm();
    }
  }
}
