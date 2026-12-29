import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../../../../core/middlewares/app_role.dart';
import '../../../../../routes/app_pages.dart';
import '../../controllers/home_controller.dart';
import 'home_card_widget.dart';

class HomeBoxWidget extends StatelessWidget {
  final HomeController controller;
  const HomeBoxWidget({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final transController = controller.homeTransactionsController;
    String title1 = 'Total\nPesanan';
    String title2 = 'History\nPesanan';
    String subtitle1 = 'Sedang Berjalan';
    String subtitle2 = 'Telah dikerjakan';
    IconData icon1 = Icons.inventory_2_outlined;

    if (AppRole.isCollector) {
      title1 = 'Invoice Dalam Tangan';
      title2 = 'History Invoice';
      subtitle1 = 'Invoice';
      subtitle2 = 'Invoice';
      icon1 = Icons.description_outlined;
    }

    return Obx(
      () => Row(
        children: [
          Expanded(
            child: HomeCardWidget(
              icon: icon1,
              title: title1,
              subtitle: subtitle1,
              value: transController.totalOrder.value,
              iconColor: const Color(0xFF15803D),
              bgIconColor: const Color(0xFFDCFCE7),
              onTap: () async {
                // controller.checkOfflineData();
                controller.routeTo();
              },
            ),
          ),
          const SizedBox(width: 8),
          Visibility(
            visible: !AppRole.isCollector,
            child: Expanded(
              child: HomeCardWidget(
                isPast: true,
                icon: CupertinoIcons.cube_box,
                title: 'Total\nPesanan',
                subtitle: 'Pesanan Lampau',
                value: 0,
                iconColor: const Color(0xFFC2410C),
                bgIconColor: const Color(0xFFFFEDD5),
                onTap: () {
                  controller.routeTo(ritToday: false);
                },
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: HomeCardWidget(
              icon: Icons.history_rounded,
              title: title2,
              subtitle: subtitle2,
              value: transController.totalOrderHistory.value,
              iconColor: const Color(0xFF1D4ED8),
              bgIconColor: const Color(0xFFDBEAFE),
              onTap: () {
                // if (AppRole.isCollector) {
                //   controller.dialogService.showComingSoonSnackbar();
                //   GetStorage().remove('noInvoice');
                //   GetStorage().remove('user');
                //   GetStorage().remove('city');
                //   GetStorage().remove('colorRit');
                //   GetStorage().remove('tanggalRit');
                //   GetStorage().remove('isRitToday');
                //   GetStorage().remove('isAcceptRIT');
                //   GetStorage().remove('isTakeToTheRoad');
                //   GetStorage().remove('status_driver');
                //   GetStorage().remove('status_checker2');
                //   GetStorage().remove('buttonRIT');
                //   GetStorage().remove('buttonEndingDriver');
                //   GetStorage().remove('resetDate');
                //   GetStorage().remove('routeRit');
                //   GetStorage().remove('buttonINV');
                //   return;
                // }
                Get.toNamed(Routes.LIST_HISTORY_ORDER);
              },
            ),
          ),
        ],
      ),
    );
  }
}
