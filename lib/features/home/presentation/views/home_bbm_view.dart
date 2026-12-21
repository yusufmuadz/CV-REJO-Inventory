import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../shared/order/search_widget.dart';
import '../../../../shared/text_field/textfield_shared.dart';
import '../../../../utils/loading_custom.dart';
import '../../../../utils/thousand_formatter.dart';
import '../../domain/entities/bbm_entity.dart';
import '../controllers/home_bbm_controller.dart';
import '../controllers/home_controller.dart';
import '../widgets/home_app_bar/app_bar_widget.dart';
import '../widgets/home_bbm/bbm_input_sheet.dart';

class HomeBbmView extends StatelessWidget {
  final HomeController homeController;

  const HomeBbmView({super.key, required this.homeController});

  @override
  Widget build(BuildContext context) {
    final controller = homeController.homeBbmController;

    return Column(
      children: [
        AppBarWidget().content(
          title: 'Isi BBM',
          controller: homeController,
          onTap: () {
            // if (kDebugMode) {
            //   controller.testGetCurrentLocationStream();
            //   return;
            // }
            // homeController.dialogService.showComingSoonSnackbar();
            debugPrint('🟡 BBM POPUP CONTROLLER: ${controller.hashCode}');
            if (controller.listRit.isEmpty ||
                controller.errorMessageGetRit.isNotEmpty) {
              controller.getRit();
            }
            BbmInputSheet.show(
              homeController: homeController,
              isPreviewMode: false,
            );
          },
        ),
        const SizedBox(height: 10.0),
        Obx(
          () => _buildSearch(context: context, controller: controller),
          // SharedSearchWidget(
          //     onTap: () =>
          //         controller.datePickerOnChanged(context, isInput: false),
          //     widgetDate: Visibility(
          //       visible: controller.dateList.isNotEmpty,
          //       child: Text(
          //         controller.dateList.value,
          //         style: TextStyles.basicTextStyle(
          //           fontSize: 16,
          //           fontFamily: GoogleFonts.hankenGrotesk().fontFamily,
          //           fontWeight: FontWeight.w500,
          //           color: const Color(0xFF151C27),
          //         ),
          //       ),
          //     ),
          //   ),
          //   // Padding(
          //   //   padding: const EdgeInsets.symmetric(horizontal: 16.0),
          //   //   child: SharedTextField(
          //   //     readOnly: true,
          //   //     fillColor: Colors.white,
          //   //     controller: TextEditingController(
          //   //       text: controller.dateList.value,
          //   //     ),

          //   //     suffixIcon: const Icon(
          //   //       Icons.calendar_today_outlined,
          //   //       size: 18,
          //   //       color: Color(0xFF524439),
          //   //     ),
          //   //   ),
          //   // ),
        ),
        const SizedBox(height: 1.0),
        Expanded(
          child: Obx(() {
            if (controller.isLoading.value ||
                controller.loadState.value == LoadState.initial) {
              return const LoadingView();
            }

            return _buildContent(controller: controller);
            // ListView.separated(
            //   itemBuilder: (context, index) {

            //     return
            //   },
            //   separatorBuilder: (context, index) => const SizedBox(height: 10),
            //   padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            //   itemCount: controller.listBbm.length,
            // );
          }),
        ),
      ],
    );
  }

  Widget _buildContent({required HomeBbmController controller}) {
    final localScrollController = ScrollController();

    final isPlusOne =
        controller.loadState.value == LoadState.loadingMore ||
        controller.loadState.value == LoadState.error ||
        controller.loadState.value == LoadState.noMore;

    return RefreshIndicator(
      onRefresh: () async => controller.getBbm(isRefresh: true),
      child: PrimaryScrollController(
        controller: localScrollController,
        child: Builder(
          builder: (context) {
            localScrollController.removeListener(() {});

            localScrollController.addListener(() {
              // Kirim instance scroll aktif ke fungsi di GetX Controller Anda
              controller.onWidgetScroll(localScrollController);
            });

            return CustomScrollView(
              // 3. Pasang localScrollController ke CustomScrollView Anda
              controller: localScrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                if (controller.listBbm.isEmpty)
                  _buildEmptyOrder()
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 10.0, 16, 8.0),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        childCount:
                            controller.listBbm.length + (isPlusOne ? 1 : 0),
                        (context, index) {
                          if (index == controller.listBbm.length) {
                            return _buildBottomIndicator(
                              controller.loadState.value,
                              controller.retryFetchBbm,
                            );
                          }

                          return _buildBbm(
                            item: controller.listBbm[index],
                            controller: controller,
                          );
                        },
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildBbm({
    required BbmEntity item,
    required HomeBbmController controller,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: () {
          controller.errorMessageGetRit.value = '';
          BbmInputSheet.show(
            isPreviewMode: true,
            date: DateFormat('dd MMMM yyyy').format(item.date),
            desc: item.desc,
            isiAwal: item.isiAwal,
            inputNopol: item.inputNopol,
            nominal: item.nominal,
            typePembayaran: item.typePembayaran,
            rit: item.rit,
            routeRit: item.routeRit,
            imagePathFront: item.imagePathFront,
            imagePathAwalSegel: item.imagePathAwalSegel,
            imagePathDispenserAwalPengisian: item.imagePathDispenserAwal,
            imagePathPengisianTangkiFull: item.imagePathTangkiFull,
            imagePathDispenserAkhirPengisian: item.imagePathDispenserAkhir,
            imagePathSegelBaru: item.imagePathSegelBaru,
            imagePathNota: item.imagePathNota,
            homeController: homeController,
          );
        },
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(width: 1, color: const Color(0xFFE5E7EB)),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'RIT - ${item.rit}',
                style: TextStyles.basicTextStyle(
                  fontFamily: GoogleFonts.inter().fontFamily,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF151C27),
                ),
              ),
              const SizedBox(height: 5),
              Text(
                '${DateFormat('dd MMMM yyyy').format(item.date)} • ${DateFormat('HH:mm').format(item.date)}',
                style: GoogleFonts.hankenGrotesk(
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                  color: Color(0xFF524439),
                ),
              ),
              const Divider(
                thickness: 1.8,
                height: 24,
                color: Color(0xFFF3F4F6),
              ),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Nopol',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        color: Color(0xFFE7CEC6),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Container(
                      margin: const EdgeInsets.only(left: 10),
                      child: Text(
                        'Nominal',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          color: Color(0xFFE7CEC6),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      item.inputNopol,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF1F2937),
                      ),
                      // TextStyles.basicTextStyle(
                      //   fontFamily: GoogleFonts.inter().fontFamily,
                      // ),
                    ),
                  ),
                  Expanded(
                    child: Container(
                      margin: const EdgeInsets.only(left: 10),
                      child: Text(
                        item.nominal != '-'
                            ? 'Rp. ${formatNumber(int.parse(item.nominal ?? '0'))}'
                            : item.nominal ?? '-',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1F2937),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFDCFCE7),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'SELESAI',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.5,
                        color: Color(0xFF15803D),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Icon(
                    Icons.arrow_forward_ios,
                    size: 15,
                    color: Color(0xFF857467),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyOrder() {
    return SliverFillRemaining(
      hasScrollBody: false, // Mencegah stretching konten
      child: Center(child: Text('Belum ada data isi BBM')),
    );
  }

  Widget _buildBottomIndicator(LoadState state, VoidCallback onRetry) {
    switch (state) {
      case LoadState.loadingMore:
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 16),
          child: LoadingView(),
        );

      case LoadState.noMore:
        return const Padding(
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

  Widget _buildSearch({
    required BuildContext context,
    required HomeBbmController controller,
  }) {
    return InkWell(
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      onTap: () => controller.datePickerOnChanged(context, isInput: false),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          border: Border.all(color: AppTheme.divider),
          borderRadius: BorderRadius.circular(8),
          color: Colors.white,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Visibility(
              visible: controller.dateList.isNotEmpty,
              child: Text(
                controller.dateList.value,
                style: TextStyles.basicTextStyle(
                  fontSize: 16,
                  fontFamily: GoogleFonts.hankenGrotesk().fontFamily,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF151C27),
                ),
              ),
            ),
            const Icon(
              Icons.calendar_today_outlined,
              size: 18,
              color: Color(0xFF524439),
            ),
          ],
        ),
      ),
    );
  }
}
