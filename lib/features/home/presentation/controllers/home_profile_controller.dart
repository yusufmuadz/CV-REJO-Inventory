import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher_string.dart';

import '../../../../core/middlewares/app_role.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/result/result_custom.dart';
import '../../../../core/services/storage_service.dart';
import '../../../../routes/app_pages.dart';
import '../../../scan_product/domain/params/post_product_param.dart';
import 'home_controller.dart';

class HomeProfileController extends GetxController {
  HomeController get masterController => Get.find<HomeController>();
  final TokenStorage _tokenStorage = Get.find<TokenStorage>();

  final versionApp = '8.0.0'.obs;
  final updateVersionApp = '10 Aug 2026'.obs;

  final mediaFileList = <XFile>[].obs;

  Future<void> versionInfo() async {
    PackageInfo packageInfo = await PackageInfo.fromPlatform();
    versionApp.value = packageInfo.version;
  }

  void onTapPrivacyPolicy() async {
    await canLaunchUrlString(ApiEndpoints.privacyPolicy)
        ? launchUrlString(ApiEndpoints.privacyPolicy)
        : debugPrint("Can't open Privacy Policy");
  }

  void onTapTermsAndCondition() async {
    await canLaunchUrlString(ApiEndpoints.termsAndCondition)
        ? launchUrlString(ApiEndpoints.termsAndCondition)
        : debugPrint("Can't open Terms and Conditions");
  }

  void onTapClearCache() {
    masterController.dialogService.showError(
      'Hapus Cache',
      'Apakah anda yakin ingin menghapus cache?',
      singleButton: false,
      titleButton1: 'Tidak',
      titleButton2: 'Ya',
      onPressed1: () => Get.back(),
      onPressed2: () => masterController.clearCache(),
    );
  }

  void onTapLogout() {
    masterController.dialogService.showError(
      'LOGOUT',
      'Apakah anda yakin ingin keluar dari akun ini?',
      singleButton: false,
      titleButton1: 'Tidak',
      titleButton2: 'Ya',
      onPressed1: () => Get.back(),
      onPressed2: () async {
        GetStorage().remove('noInvoice');
        GetStorage().remove('user');
        GetStorage().remove('city');
        GetStorage().remove('colorRit');
        GetStorage().remove('tanggalRit');
        GetStorage().remove('isRitToday');
        GetStorage().remove('isAcceptRIT');
        GetStorage().remove('isTakeToTheRoad');
        GetStorage().remove('status_driver');
        GetStorage().remove('status_checker2');
        GetStorage().remove('buttonRIT');
        GetStorage().remove('buttonEndingDriver');
        GetStorage().remove('resetDate');
        GetStorage().remove('routeRit');
        GetStorage().remove('buttonINV');
        GetStorage().remove('notaRoute');
        GetStorage().remove('ritAdaPenagihan');
        AppRole.logout();
        _tokenStorage.clear();
        masterController.tabIndex.value = 0;
        await masterController.cacheService.clearAllCache();
        Get.offAllNamed(Routes.LOGIN);
      },
    );
  }

  Future<void> addProduct() async {
    if (masterController.isLoading.value || mediaFileList.isEmpty) return;
    masterController.isLoading.value = true;

    try {
      final result = await masterController.homeUseCase.callPostItemProductTest(
        ParamsPostProduct(
          barcode: '123456789',
          invoice: '01SL20200800203',
          qty: '20',
          images: mediaFileList,
        ),
      );

      switch (result) {
        case Success(:final data):
          debugPrint('Data Item Product: $data');
          masterController.dialogService.showSuccessDefaultDialog(
            title: 'Success',
            message: 'Berhasil Menambahkan Produk',
          );

        case ErrorResult(:final message):
          masterController.dialogService.showError('Error', message);
      }
    } catch (e) {
      masterController.dialogService.showError('Error', 'Error catch: $e');
    } finally {
      masterController.isLoading.value = false;
    }
  }
}
