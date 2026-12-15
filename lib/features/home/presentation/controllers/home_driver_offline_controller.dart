import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../../core/result/result_custom.dart';
import '../../../../core/services/dialog_service.dart';
import '../../../../utils/loading_custom.dart';
import '../../../detail_order/domain/entities/transportation_entity.dart';
import '../../../detail_order/domain/params/add_assistant_param.dart';
import '../../../list_order/domain/entities/list_order_entity.dart';
import '../../../list_order/domain/entities/rit_list_entity.dart';
import '../../../list_order/domain/params/get_rit_param.dart';
import '../../../list_order/domain/params/get_transaction_param.dart';
import '../../../list_order/domain/usecases/list_order_usecase.dart';
import '../../../login/domain/entities/user_entity.dart';
import '../../domain/usecases/get_home_usecase.dart';

class HomeDriverOfflineController extends GetxController {
  final GetHomeUseCase homeUseCase;
  final ListOrderUseCase listOrderUseCase;

  HomeDriverOfflineController({
    required this.homeUseCase,
    required this.listOrderUseCase,
  });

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

      final result = await homeUseCase.call(
        ParamsGetTransaction(
          limit: '10',
          // q: searchTrackingController.text,
          filter: '',
          district: noRIT, // '10'
          dateRit: date, // '2026-09-02'
          isSisipan: true,
        ),
      );

      switch (result) {
        case Success(:final data):
          debugPrint('Data Order: ${data.length}');
          listOrder.addAll(data);

        case ErrorResult(:final message):
          if (Get.isDialogOpen == true) Get.back();
          dialogService.showError('Failed', message);
      }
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
