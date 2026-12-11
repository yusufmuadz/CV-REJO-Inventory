import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/text_styles.dart';
import '../../../../routes/app_pages.dart';
import '../../../../shared/custom/custom_button.dart';
import '../../../../shared/custom/custom_card_list.dart';
import '../../../../utils/loading_custom.dart';
import '../../../list_order/data/models/transaction_penagihan_model.dart';
import '../../../list_order/domain/entities/list_order_entity.dart';
import '../controllers/rit_controller.dart';
import '../widgets/box_rit.dart';
import '../controllers/enums/enum_rit.dart';

class RitView extends StatelessWidget {
  final RitController controller;
  const RitView({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return _buildContent();
  }

  Widget _buildEmptyOrder() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('Tidak ada pesanan'),
          const SizedBox(height: 10),
          SizedBox(
            child: CustomButton.basicButton(
              title: 'Muat Ulang',
              color: const Color(0x954D7BF1),
              onPressed: () => controller.onRefreshTransaction(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    // 1. Buat ScrollController lokal di dalam fungsi buildContent
    final localScrollController = ScrollController();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Obx(
          () => Visibility(
            visible:
                controller.buttonRIT.value ==
                EnumButtonRIT.buttonConfirmChangePO,
            child: Container(
              margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Text(
                'Untuk melakukan perubahan urutan PO, klik sesuai urutan PO yang ingin diubah.',
                style: TextStyles.basicTextStyle(
                  fontSize: 12,
                  fontFamily: GoogleFonts.hankenGrotesk().fontFamily,
                  fontStyle: FontStyle.italic,
                  color: Colors.red,
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: PrimaryScrollController(
            controller: localScrollController,
            child: Builder(
              builder: (context) {
                // 2. Pasang listener DI DALAM Builder menggunakan context lokal yang sudah valid
                localScrollController.removeListener(
                  () {},
                ); // bersihkan listener lama jika ada rereder
                localScrollController.addListener(() {
                  // Kirim langsung localScrollController yang sedang aktif ke GetX
                  if (controller.isSisipan.value) return;
                  controller.onWidgetScroll(localScrollController);
                });

                return RefreshIndicator(
                  onRefresh: () async => controller.onRefreshTransaction(),
                  child: Obx(() {
                    final isShowPlus =
                        controller.loadState.value != LoadState.initial &&
                        controller.loadState.value != LoadState.idle;

                    if (controller.orders.isEmpty &&
                        controller.loadState.value != LoadState.initial) {
                      return _buildEmptyOrder();
                    }

                    return ReorderableListView.builder(
                      itemCount:
                          controller.orders.length + (isShowPlus ? 1 : 0),
                      physics: const AlwaysScrollableScrollPhysics(),
                      // 3. Pasang localScrollController ke ReorderableListView
                      scrollController: localScrollController,
                      padding: const EdgeInsets.fromLTRB(16, 15, 16, 16),
                      buildDefaultDragHandles:
                          false, // controller.buttonRIT.value == EnumButtonRIT.buttonConfirmChangePO
                      itemBuilder: (context, index) {
                        if (index == controller.orders.length) {
                          return _buildBottomIndicator(
                            // key: const ValueKey('bottom_indicator_key'),
                            controller.loadState.value,
                            controller.retryFetch,
                          );
                        }

                        return _buildOrder(
                          index: index,
                          margin: const EdgeInsets.only(bottom: 10),
                        );
                      },
                      footer: const SizedBox.shrink(),
                      proxyDecorator:
                          (
                            Widget child,
                            int index,
                            Animation<double> animation,
                          ) {
                            return AnimatedBuilder(
                              animation: animation,
                              builder: (BuildContext context, Widget? child) {
                                final double elevation = Tween<double>(
                                  begin: 0.0,
                                  end: 8.0,
                                ).evaluate(animation);

                                return Material(
                                  borderRadius: BorderRadius.circular(10.0),
                                  elevation: elevation,
                                  child: _buildOrder(index: index),
                                );
                              },
                            );
                          },
                      onReorder: (int oldIndex, int newIndex) {
                        controller.reorderOrders(oldIndex, newIndex);
                      },
                    );
                  }),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOrder({required int index, EdgeInsetsGeometry? margin}) {
    OrderEntity transaction = controller.orders[index];
    final transaksiPenagihan = transaction.transaksiPenagihan;
    final invBelumDitagih = transaksiPenagihan?.dataPiutang
        .where((element) => !element.statusTagih)
        .toList();

    return Container(
      key: ValueKey(transaction.invoice),
      margin: margin,
      child: Obx(
        () => CustomCardList(
          isTrackingDriver: controller.isView.value,
          dataPiutang: invBelumDitagih ?? [],
          isAdaPenagihan: transaksiPenagihan?.includePiutang == true,
          onTapMaps: () => controller.onTapMaps(order: transaction),
          onTap: () {
            final buttonRIT = controller.buttonRIT.value;
            final arriveDriver = transaction.driver?.arriveDriver;

            if (controller.isView.value) {
              // controller.dialogService.showComingSoonSnackbar();
              return;
            }

            if (buttonRIT == EnumButtonRIT.acceptRIT) {
              return;
            }

            if (arriveDriver == true && invBelumDitagih?.isEmpty == true) {
              controller.dialogService.showError(
                'Informasi',
                'PO Sudah diselesaikan',
              );
              return;
            }

            if (buttonRIT == EnumButtonRIT.buttonConfirmChangePO) {
              controller.toggleOrder(transaction);
              return;
            }

            if (invBelumDitagih?.isNotEmpty == true &&
                buttonRIT == EnumButtonRIT.buttonArriveRIT) {
              _listDataSJ(
                noSjUtama: transaction.suratJalan ?? '',
                noInvUtama: transaction.invoice,
                statuSjUtama: arriveDriver == false,
                statusDriver: transaction.driver?.status ?? '',
                dataPiutang: invBelumDitagih ?? [],
              );
              return;
            }

            Get.toNamed(
              Routes.DETAIL_ORDER,
              arguments: {
                'invoice': transaction.invoice,
                'status_driver': transaction.driver?.status ?? '',
                'isSisipan': controller.isSisipan.value,
              },
            );
          },
          showSelection: false,
          isSelected: '',
          onCheckboxChanged: () {},
          orderEntity: transaction,
          buttonRIT: controller.buttonRIT.value,
          color: controller.colorRit.value.replaceAll('#', ''),
        ),
      ),
    );
  }

  Widget _buildBottomIndicator(LoadState state, VoidCallback onRetry) {
    final uniqueKey = ValueKey('state_$state');

    switch (state) {
      case LoadState.loadingMore:
        return Padding(
          key: uniqueKey,
          padding: EdgeInsets.symmetric(vertical: 16),
          child: LoadingView(),
        );

      case LoadState.noMore:
        return Padding(
          key: uniqueKey,
          padding: EdgeInsets.symmetric(vertical: 16),
          child: Center(
            child: Text(
              '✨ Tidak ada data lagi',
              style: TextStyle(color: Colors.grey),
            ),
          ),
        );

      case LoadState.error:
        return Padding(
          key: uniqueKey,
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Center(
            child: ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh, size: 18),
              label: const Text('Coba Lagi'),
            ),
          ),
        );

      default:
        return const SizedBox.shrink();
    }
  }

  _openChangeRit() {
    controller.dialogService.defaultDialog(
      height: 0.5,
      title: 'RIT',
      singleButton: true,
      titleButton1: 'Kembali',
      titlePadding: const EdgeInsets.all(10),
      insetPadding: const EdgeInsets.all(20),
      contentPadding: const EdgeInsets.all(5),
      content: Obx(
        () => ListView.separated(
          itemCount: controller.listOrderController.listRit.length,
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          separatorBuilder: (context, index) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final item = controller.listOrderController.listRit[index];

            return InkWell(
              onTap: () => controller.changeRit(item),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: BoxRit(
                  rit: item.city,
                  dateRit: item.tanggalRit,
                  colorBox: const Color.fromARGB(255, 197, 221, 245),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  _listDataSJ({
    required String noSjUtama,
    required String noInvUtama,
    required bool statuSjUtama,
    required String statusDriver,
    required List<DataPiutang> dataPiutang,
  }) {
    controller.dialogService.defaultDialog(
      height: 0.5,
      title: 'SJ/INVOICE',
      singleButton: true,
      titleButton1: 'Kembali',
      titlePadding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
      insetPadding: const EdgeInsets.all(20),
      contentPadding: const EdgeInsets.all(5),
      content: Column(
        children: [
          Visibility(
            visible: statuSjUtama && noSjUtama.isNotEmpty, // true
            child: Container(
              margin: const EdgeInsets.only(bottom: 10),
              child: _buildDataSJ(
                noSJ: noSjUtama,
                noInvoice: noInvUtama,
                jenisSJ: 'UTAMA',
                statusDriver: statusDriver,
                colorJenisSJ: Colors.red,
              ),
            ),
          ),
          Expanded(
            child: ListView.separated(
              itemCount: dataPiutang.length,
              shrinkWrap: true,
              padding: EdgeInsets.zero,
              separatorBuilder: (context, index) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final item = dataPiutang[index];

                return _buildDataSJ(
                  noInvoice: item.idTransaksiPiutang,
                  noSJ: item.noSJ,
                  itemPiutang: item,
                  statusDriver: statusDriver,
                  isSjDriverCollector: true,
                  isSjUtamaSelesai: statuSjUtama && noSjUtama.isNotEmpty,
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDataSJ({
    required String noInvoice,
    required String noSJ,
    required String statusDriver,
    bool isSjUtamaSelesai = false,
    bool isSjDriverCollector = false,
    DataPiutang? itemPiutang,
    String jenisSJ = 'PENAGIHAN',
    Color colorJenisSJ = const Color(0xFF94A3B8),
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFEFEFEF)),
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: InkWell(
        onTap: () {
          if (isSjUtamaSelesai) {
            controller.dialogService.showErrorSnackbar(
              title: 'GAGAL!',
              'Silakan selesaikan SJ/Invoice utama terlebih dahulu!',
            );
            return;
          }
          Get.toNamed(
            Routes.DETAIL_ORDER,
            arguments: {
              'invoice': noInvoice,
              'status_driver': statusDriver,
              'isSisipan': controller.isSisipan.value,
              'isPenagihanDriver': jenisSJ == 'PENAGIHAN',
              'id_detail': itemPiutang?.pdrpId,
              'id_piutang': itemPiutang?.idPiutang,
              'no_route': itemPiutang?.noRoute,
              'nota_route': itemPiutang?.notaRoute,
              'isDriverCollector': true,
              'isSjDriverCollector': isSjDriverCollector,
            },
          );
        },
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      SizedBox(
                        width: 90,
                        child: Text(
                          'ID TRANSAKSI',
                          style: _textStyle(
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF757575),
                          ),
                        ),
                      ),
                      Text(
                        ' :  $noSJ',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    jenisSJ,
                    style: _textStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: colorJenisSJ,
                    ),
                  ),
                ],
              ),
            ),
            Icon(CupertinoIcons.arrow_right, size: 20),
          ],
        ),
      ),
    );
  }

  TextStyle _textStyle({
    double fontSize = 13,
    FontWeight fontWeight = FontWeight.w400,
    double? height,
    Color color = const Color(0xFF171717),
  }) {
    return TextStyle(
      color: color,
      fontSize: fontSize,
      fontFamily: 'Inter',
      fontWeight: fontWeight,
      height: height,
    );
  }
}
