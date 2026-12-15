import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../routes/app_pages.dart';
import '../../../../shared/rit/shared_card_rit.dart';
import '../../../../utils/loading_custom.dart';
import '../../../list_order/domain/entities/rit_list_entity.dart';
import '../controllers/home_controller.dart';
import '../controllers/home_driver_offline_controller.dart';
import '../widgets/home_app_bar/app_bar_widget.dart';

class HomeOfflineDriverView extends StatelessWidget {
  final HomeController homeController;

  const HomeOfflineDriverView({super.key, required this.homeController});

  @override
  Widget build(BuildContext context) {
    final controller = homeController.HomeDriverOfflineController;

    return Column(
      children: [
        AppBarWidget().content(title: 'Offline Data', isActionIcon: false),
        Expanded(
          child: Container(
            alignment: Alignment.center,
            color: const Color.fromARGB(154, 255, 255, 255),
            child: Obx(
              () => RefreshIndicator(
                onRefresh: () async {
                  if (controller.isLoading.value) return;
                  controller.onRefreshTransaction();
                },
                child: CustomScrollView(slivers: [_buildContent(controller)]),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildContent(HomeDriverOfflineController ctrlr) {
    if (ctrlr.loadState.value == LoadState.initial && ctrlr.isLoading.value) {
      return const SliverFillRemaining(
        hasScrollBody: false,
        child: LoadingView(),
      );
    }

    if (ctrlr.listRit.isEmpty) {
      return _buildEmpty();
    }
    return _buildList(ctrlr: ctrlr);
  }

  Widget _buildEmpty() {
    String message = 'Tidak ada pesanan';

    return SliverFillRemaining(
      hasScrollBody: false, // Mencegah stretching konten
      child: Center(child: Text(message)),
    );
  }

  Widget _buildList({required HomeDriverOfflineController ctrlr}) {
    final isPlusOne =
        ctrlr.loadState.value != LoadState.initial &&
        ctrlr.loadState.value != LoadState.idle;

    return SliverList(
      delegate: SliverChildBuilderDelegate(
        childCount: ctrlr.listRit.length + (isPlusOne ? 1 : 0),
        (context, index) {
          if (index == ctrlr.listRit.length) {
            return _buildBottomIndicator(
              ctrlr.loadState.value,
              ctrlr.retryFetch,
            );
          }

          final rit = ctrlr.listRit[index];

          return _buildRit(ritOrder: rit, controller: ctrlr);
        },
      ),
    );
  }

  Widget _buildRit({
    required HomeDriverOfflineController controller,
    required RitListEntity ritOrder,
  }) {
    final colorRIT = int.parse('0xFF${ritOrder.color.replaceAll('#', '')}');
    final isSelection = false.obs;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 5),
      child: SharedCardRIT(
        isTracking: true,
        isSelected: false,
        totalPO: ritOrder.totalPO,
        totalOnProgressPO: '0',
        noRIT: ritOrder.city,
        dateRIT: ritOrder.tanggalRit,
        colorRIT: colorRIT,
        routeRIT: ritOrder.route,
        driverName: ritOrder.driverName,
        statusArmada: ritOrder.statusArmada,
        namaArmada: ritOrder.namaArmada,
        nopolArmada: ritOrder.nopolArmada,
        ritBerangkat: ritOrder.ritBerangkat,
        ritPulang: ritOrder.ritPulang,
        isSelection: isSelection,
        onTap: () {
          Get.toNamed(
            Routes.RIT_INFORMATION,
            arguments: {
              'invoice': '',
              'city': ritOrder.city,
              'colorRit': ritOrder.color,
              'tanggalRit': ritOrder.tanggalRit,
              'routeFrom': 'listOrder',
              'isRitToday': false,
              'routeRit': ritOrder.route.isEmpty
                  ? '-'
                  : ritOrder.route.join(', '),
              'isView': true,
            },
          );
          // controller.isRoute.value = false;
          // controller.getOrder(noRoute: '${index + 1}');
        },
        onTapSeePO: () {},
      ),
    );
  }
}
