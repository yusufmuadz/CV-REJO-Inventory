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
  final String mesageErrorGetRit;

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
                        ),
                      ],
                    ),
                  ),
          ),
          // const Spacer(),
          const SizedBox(height: 15),
          SizedBox(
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
                  BbmEntitity(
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
        ],
      ),
    );
  }
}
