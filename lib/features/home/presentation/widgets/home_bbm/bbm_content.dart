import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../../shared/custom/custom_button.dart';
import '../../../../../shared/popup/shared_header_popup.dart';
import '../../../../list_order/domain/entities/rit_list_entity.dart';
import '../../../domain/entities/bbm_entity.dart';
import '../../controllers/home_bbm_controller.dart';
import '../../controllers/home_controller.dart';
import 'bbm_form.dart';

class BbmContent extends StatelessWidget {
  final HomeController homeController;
  final bool? isPreviewMode;

  final String? isiAwal;
  final String? inputNopol;
  final String? date;
  final String? desc;
  final String? rit;
  final String? routeRit;
  final String? nominal;
  final String? typePembayaran;
  final String mesageErrorGetRit;

  final String? imagePathFront;
  final String? imagePathAwalSegel;
  final String? imagePathDispenserAwalPengisian;
  final String? imagePathPengisianTangkiFull;
  final String? imagePathDispenserAkhirPengisian;
  final String? imagePathSegelBaru;
  final String? imagePathNota;

  final List<XFile>? filesFront;
  final List<XFile>? filesAwalSegel;
  final List<XFile>? filesDispenserAwalPengisian;
  final List<XFile>? filesPengisianTangkiFull;
  final List<XFile>? filesDispenserAkhirPengisian;
  final List<XFile>? filesSegelBaru;
  final List<XFile>? filesNota;

  const BbmContent({
    super.key,
    required this.homeController,
    this.mesageErrorGetRit = '',
    this.isPreviewMode,
    this.isiAwal,
    this.inputNopol,
    this.date,
    this.desc,
    this.rit,
    this.routeRit,
    this.nominal,
    this.typePembayaran,
    this.imagePathFront,
    this.imagePathAwalSegel,
    this.imagePathDispenserAwalPengisian,
    this.imagePathPengisianTangkiFull,
    this.imagePathDispenserAkhirPengisian,
    this.imagePathSegelBaru,
    this.imagePathNota,
    this.filesFront,
    this.filesAwalSegel,
    this.filesDispenserAwalPengisian,
    this.filesPengisianTangkiFull,
    this.filesDispenserAkhirPengisian,
    this.filesSegelBaru,
    this.filesNota,
  });

  @override
  Widget build(BuildContext context) {
    final controller = homeController.homeBbmController;

    return Padding(
      padding: EdgeInsets.fromLTRB(15, 22, 15, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SharedHeaderPopup(title: 'Masukkan Informasi BBM'),
          Container(
            height: 1,
            width: double.infinity,
            margin: const EdgeInsets.only(top: 10),
            color: Colors.grey.shade100,
          ),
          Expanded(
            child: mesageErrorGetRit.isNotEmpty
                ? Center(
                    child: Text(
                      mesageErrorGetRit,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.red, fontSize: 14),
                    ),
                  )
                : SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 13),
                        BbmForm(
                          homeController: homeController,
                          isPreviewMode: isPreviewMode ?? false,
                          isiAwal: isiAwal,
                          inputNopol: inputNopol,
                          date: date,
                          desc: desc,
                          rit: rit,
                          routeRit: routeRit,
                          nominal: nominal,
                          paymentMethod: typePembayaran,
                          imagePathFront: imagePathFront,
                          imagePathAwalSegel: imagePathAwalSegel,
                          imagePathSegelBaru: imagePathSegelBaru,
                          imagePathDispenserAwalPengisian:
                              imagePathDispenserAwalPengisian,
                          imagePathPengisianTangkiFull:
                              imagePathPengisianTangkiFull,
                          imagePathDispenserAkhirPengisian:
                              imagePathDispenserAkhirPengisian,
                          imagePathNota: imagePathNota,
                          filesFront: filesFront,
                          filesAwalSegel: filesAwalSegel,
                          filesDispenserAwalPengisian:
                              filesDispenserAwalPengisian,
                          filesPengisianTangkiFull: filesPengisianTangkiFull,
                          filesDispenserAkhirPengisian:
                              filesDispenserAkhirPengisian,
                          filesSegelBaru: filesSegelBaru,
                          filesNota: filesNota,
                        ),
                      ],
                    ),
                  ),
          ),
          // const Spacer(),
          const SizedBox(height: 15),
          Visibility(
            visible: isPreviewMode == false,
            child: SizedBox(
              width: double.infinity,
              child: CustomButton.basicButton(
                title: mesageErrorGetRit.isNotEmpty ? 'Coba Lagi' : 'Simpan',
                color: mesageErrorGetRit.isNotEmpty
                    ? Colors.red
                    : const Color(0xFF2ED471),
                onPressed: () {
                  if (mesageErrorGetRit.isNotEmpty) {
                    controller.getRit();
                    return;
                  }

                  final dateFormat = DateTime.now();

                  controller.addBbm(
                    BbmEntity(
                      isiAwal: controller.isiAwalController.text,
                      inputNopol: controller.inputNopolController.text,
                      date: dateFormat,
                      desc: controller.descController.text,
                      rit: controller.selectedRit.value,
                      routeRit: controller.selectedRouteRit.value,
                      mediaFilesFront: controller.mediaFileListFront.toList(),
                      mediaFilesAwalSegel: controller.mediaFilesAwalSegel
                          .toList(),
                      mediaFilesDispenserAwalPengisian: controller
                          .mediaFilesDispenserAwalPengisian
                          .toList(),
                      mediaFilesPengisianTangkiFull: controller
                          .mediaFilesPengisianTangkiFull
                          .toList(),
                      mediaFilesDispenserAkhirPengisian: controller
                          .mediaFilesDispenserAkhirPengisian
                          .toList(),
                      mediaFilesSegelBaru: controller.mediaFilesSegelBaru
                          .toList(),
                      mediaFilesNota: controller.mediaFilesNota.toList(),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
