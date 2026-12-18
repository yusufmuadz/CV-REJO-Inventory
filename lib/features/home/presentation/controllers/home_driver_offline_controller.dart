import 'package:get/get.dart';

import '../../../../core/services/dialog_service.dart';
import '../../../../utils/loading_custom.dart';
import '../../../list_order/domain/entities/list_order_entity.dart';

class HomeDriverOfflineController extends GetxController {
  final isLoading = false.obs;

  final dialogService = Get.find<DialogService>();

  final listOrder = <OrderEntity>[].obs;

  @override
  void onInit() {
    super.onInit();
    // getPO(isRefresh: false);
  }

  @override
  void onClose() {
    isLoading.value = false;
    super.onClose();
  }

  void onRefreshPO() {
    getPO(isRefresh: true);
  }

  // void retryFetch() => getRit(isRefresh: getLoadState.value == LoadState.error);

  Future<void> getPO({bool isRefresh = false}) async {
    if (isLoading.value) return;
    isLoading.value = true;

    try {
      if (isRefresh) {
        listOrder.clear();
      }

      // debugPrint('NO RIT: $noRIT');
      // debugPrint('CURRENT NO RIT: ${currentNoRIT.value}');
      // debugPrint('DATE RIT: $date');

      // final result = await homeUseCase.call(
      //   ParamsGetTransaction(
      //     limit: '10',
      //     // q: searchTrackingController.text,
      //     filter: '',
      //     district: noRIT, // '10'
      //     dateRit: date, // '2026-09-02'
      //     isSisipan: true,
      //   ),
      // );

      // switch (result) {
      //   case Success(:final data):
      //     debugPrint('Data Order: ${data.length}');
      //     listOrder.addAll(data);

      //   case ErrorResult(:final message):
      //     if (Get.isDialogOpen == true) Get.back();
      //     dialogService.showError('Failed', message);
      // }
    } catch (e) {
      if (Get.isDialogOpen == true) Get.back();
      dialogService.showError('Failed', 'Error Get Data');
    } finally {
      isLoading.value = false;
    }
  }

  LoadState _getLoad({bool isRefresh = false, int currentPage = 1}) {
    final result = (isRefresh || currentPage == 1)
        ? LoadState.initial
        : LoadState.loadingMore;

    return result;
  }
}
