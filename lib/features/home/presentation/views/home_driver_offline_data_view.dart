import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../routes/app_pages.dart';
import '../../../../shared/custom/custom_card_list.dart';
import '../../../../shared/rit/shared_card_rit.dart';
import '../../../../utils/loading_custom.dart';
import '../../../list_order/domain/entities/list_order_entity.dart';
import '../../../list_order/domain/entities/rit_list_entity.dart';
import '../controllers/home_controller.dart';
import '../controllers/home_driver_offline_controller.dart';
import '../widgets/home_app_bar/app_bar_widget.dart';

class HomeOfflineDriverDataView extends StatelessWidget {
  final HomeController homeController;

  const HomeOfflineDriverDataView({super.key, required this.homeController});

  @override
  Widget build(BuildContext context) {
    final controller = homeController.homeDriverOfflineController;

    return Column(
      children: [
        AppBarWidget().content(title: 'Offline Data', isActionIcon: false),
        // Expanded(
        //   child: Container(
        //     alignment: Alignment.center,
        //     color: const Color.fromARGB(154, 255, 255, 255),
        //     child: Obx(
        //       () => RefreshIndicator(
        //         onRefresh: () async {
        //           if (controller.isLoading.value) return;
        //           controller.onRefreshTransaction();
        //         },
        //         child: CustomScrollView(slivers: [_buildContent(controller)]),
        //       ),
        //     ),
        //   ),
        // ),
      ],
    );
  }

  // Widget _buildContent(HomeDriverOfflineController ctrlr) {
  //   if (ctrlr.isLoading.value) {
  //     return const SliverFillRemaining(
  //       hasScrollBody: false,
  //       child: LoadingView(),
  //     );
  //   }

  //   if (ctrlr.listOrder.isEmpty) {
  //     return _buildEmpty();
  //   }
  //   return _buildList(ctrlr: ctrlr);
  // }

  // Widget _buildEmpty() {
  //   String message = 'Tidak ada offline';

  //   return SliverFillRemaining(
  //     hasScrollBody: false, // Mencegah stretching konten
  //     child: Center(child: Text(message)),
  //   );
  // }

  // Widget _buildList({required HomeDriverOfflineController ctrlr}) {
  //   return SliverList(
  //     delegate: SliverChildBuilderDelegate(childCount: ctrlr.listOrder.length, (
  //       context,
  //       index,
  //     ) {
  //       final order = ctrlr.listOrder[index];

  //       return _buildOrder(ritOrder: rit, controller: ctrlr);
  //     }),
  //   );
  // }

  // Widget _buildOrder({
  //   required OrderEntity entity,
  //   EdgeInsetsGeometry? margin,
  // }) {
  //   return Obx(
  //     () => CustomCardList(
  //       isAdaPenagihan: transaksiPenagihan?.includePiutang == true,
  //       onTapMaps: () => controller.onTapMaps(order: transaction),
  //       onTap: () {
  //         final buttonRIT = controller.buttonRIT.value;
  //         final arriveDriver = transaction.driver?.arriveDriver;

  //         if (controller.isView.value) {
  //           // controller.dialogService.showComingSoonSnackbar();
  //           return;
  //         }

  //         if (buttonRIT == EnumButtonRIT.acceptRIT) {
  //           return;
  //         }

  //         if (arriveDriver == true && invBelumDitagih?.isEmpty == true) {
  //           controller.dialogService.showError(
  //             'Informasi',
  //             'PO Sudah diselesaikan',
  //           );
  //           return;
  //         }

  //         if (buttonRIT == EnumButtonRIT.buttonConfirmChangePO) {
  //           controller.toggleOrder(transaction);
  //           return;
  //         }

  //         if (invBelumDitagih?.isNotEmpty == true &&
  //             buttonRIT == EnumButtonRIT.buttonArriveRIT) {
  //           _listDataSJ(
  //             noSjUtama: transaction.suratJalan ?? '',
  //             noInvUtama: transaction.invoice,
  //             statuSjUtama: arriveDriver == false,
  //             statusDriver: transaction.driver?.status ?? '',
  //             dataPiutang: invBelumDitagih ?? [],
  //           );
  //           return;
  //         }

  //         Get.toNamed(
  //           Routes.DETAIL_ORDER,
  //           arguments: {
  //             'invoice': transaction.invoice,
  //             'status_driver': transaction.driver?.status ?? '',
  //             'isSisipan': controller.isSisipan.value,
  //           },
  //         );
  //       },
  //       showSelection: false,
  //       isSelected: '',
  //       onCheckboxChanged: () {},
  //       orderEntity: transaction,
  //       buttonRIT: controller.buttonRIT.value,
  //       color: controller.colorRit.value.replaceAll('#', ''),
  //     ),
  //   );
  // }
}
