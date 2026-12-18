import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../../core/theme/app_theme.dart';
import '../../../../../core/theme/text_styles.dart';
import '../../../../../shared/images/custom_image.dart';
import '../../../../../shared/text_field/textfield_shared.dart';
import '../../controllers/home_bbm_controller.dart';
import '../../controllers/home_controller.dart';

class BbmForm extends StatefulWidget {
  final HomeController homeController;

  final bool isPreviewMode;

  final String? isiAwal;
  final String? inputNopol;
  final String? date;
  final String? desc;
  final String? nominal;
  final String? paymentMethod;

  final List<XFile>? filesFront;
  final List<XFile>? filesAwalSegel;
  final List<XFile>? filesDispenserAwalPengisian;
  final List<XFile>? filesPengisianTangkiFull;
  final List<XFile>? filesDispenserAkhirPengisian;
  final List<XFile>? filesSegelBaru;
  final List<XFile>? filesNota;

  const BbmForm({
    super.key,
    required this.homeController,
    required this.isPreviewMode,
    this.isiAwal,
    this.inputNopol,
    this.date,
    this.desc,
    this.nominal,
    this.paymentMethod,
    this.filesFront,
    this.filesAwalSegel,
    this.filesDispenserAwalPengisian,
    this.filesPengisianTangkiFull,
    this.filesDispenserAkhirPengisian,
    this.filesSegelBaru,
    this.filesNota,
  });

  @override
  State<BbmForm> createState() => _BbmFormState();
}

class _BbmFormState extends State<BbmForm> {
  late bool isPreviewMode;

  HomeController get homeController => widget.homeController;
  HomeBbmController get controller => widget.homeController.homeBbmController;

  RxString get date => controller.date;

  TextEditingController get isiAwalController => controller.isiAwalController;
  TextEditingController get inputNopolController =>
      controller.inputNopolController;
  TextEditingController get descController => controller.descController;
  TextEditingController get nominalController => controller.nominalController;
  TextEditingController get paymentMethodController =>
      controller.paymentMethodController;

  RxList<XFile> get mediaFileListFront => controller.mediaFileListFront;
  RxList<XFile> get mediaFilesAwalSegel => controller.mediaFilesAwalSegel;
  RxList<XFile> get mediaFilesDispenserAwalPengisian =>
      controller.mediaFilesDispenserAwalPengisian;
  RxList<XFile> get mediaFilesPengisianTangkiFull =>
      controller.mediaFilesPengisianTangkiFull;
  RxList<XFile> get mediaFilesDispenserAkhirPengisian =>
      controller.mediaFilesDispenserAkhirPengisian;
  RxList<XFile> get mediaFilesSegelBaru => controller.mediaFilesSegelBaru;
  RxList<XFile> get mediaFilesNota => controller.mediaFilesNota;

  @override
  initState() {
    super.initState();

    // date.value =
    //     widget.date ?? DateFormat('dd MMMM yyyy').format(DateTime.now());

    isPreviewMode = widget.isPreviewMode;

    if (widget.isPreviewMode) {
      isiAwalController.text = widget.isiAwal ?? '';
      inputNopolController.text = widget.inputNopol ?? '';
      descController.text = widget.desc ?? '';
      nominalController.text = widget.nominal ?? '';
      paymentMethodController.text = widget.paymentMethod ?? '';

      if (widget.filesFront != null && widget.filesFront!.isNotEmpty) {
        mediaFileListFront.value = widget.filesFront!;
      }

      if (widget.filesAwalSegel != null && widget.filesAwalSegel!.isNotEmpty) {
        mediaFilesAwalSegel.value = widget.filesAwalSegel!;
      }

      if (widget.filesDispenserAwalPengisian != null &&
          widget.filesDispenserAwalPengisian!.isNotEmpty) {
        mediaFilesDispenserAwalPengisian.value =
            widget.filesDispenserAwalPengisian!;
      }

      if (widget.filesPengisianTangkiFull != null &&
          widget.filesPengisianTangkiFull!.isNotEmpty) {
        mediaFilesPengisianTangkiFull.value = widget.filesPengisianTangkiFull!;
      }

      if (widget.filesDispenserAkhirPengisian != null &&
          widget.filesDispenserAkhirPengisian!.isNotEmpty) {
        mediaFilesDispenserAkhirPengisian.value =
            widget.filesDispenserAkhirPengisian!;
      }

      if (widget.filesSegelBaru != null && widget.filesSegelBaru!.isNotEmpty) {
        mediaFilesSegelBaru.value = widget.filesSegelBaru!;
      }

      if (widget.filesNota != null && widget.filesNota!.isNotEmpty) {
        mediaFilesNota.value = widget.filesNota!;
      }
    }
  }

  @override
  dispose() {
    if (!isPreviewMode) {
      // controller.clearForm();
    }

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: controller.formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Obx(
            () => _buildTitleField(
              isDate: true,
              isReadOnly: true,
              title: 'Tanggal laporan',
              controller: TextEditingController(text: date.value),
              onTap: () => controller.datePickerOnChanged(context),
            ),
          ),
          const SizedBox(height: 15),
          _buildDropdownRit(),
          const SizedBox(height: 15),
          _buildTitleField(
            isNumber: true,
            isReadOnly: isPreviewMode,
            title: 'Isi KM Awal',
            controller: isiAwalController,
          ),
          const SizedBox(height: 15),
          _buildTitleField(
            isReadOnly: isPreviewMode,
            title: 'Nomor Polisi / Nopol',
            controller: inputNopolController,
          ),
          const SizedBox(height: 15),
          _buildTitleField(
            isNumber: true,
            isReadOnly: isPreviewMode,
            title: 'Nominal',
            controller: nominalController,
          ),
          const SizedBox(height: 15),
          _buildTitleField(
            isReadOnly: isPreviewMode,
            title: 'Tipe Pembayaran',
            controller: paymentMethodController,
          ),
          const SizedBox(height: 15),
          CustomImage().buildContentImage(
            maxImage: 1,
            title: 'Depan',
            readOnly: isPreviewMode,
            isPreview: isPreviewMode,
            mediaFileList: mediaFileListFront,
          ),
          const SizedBox(height: 15),
          CustomImage().buildContentImage(
            maxImage: 1,
            title: 'Awal Segel',
            readOnly: isPreviewMode,
            isPreview: isPreviewMode,
            mediaFileList: mediaFilesAwalSegel,
          ),
          const SizedBox(height: 15),
          CustomImage().buildContentImage(
            maxImage: 1,
            title: 'Dispenser Awal Pengisian(angka:0)',
            readOnly: isPreviewMode,
            isPreview: isPreviewMode,
            mediaFileList: mediaFilesDispenserAwalPengisian,
          ),
          const SizedBox(height: 15),
          CustomImage().buildContentImage(
            maxImage: 1,
            title: 'Pengisian Tangki Full',
            readOnly: isPreviewMode,
            isPreview: isPreviewMode,
            mediaFileList: mediaFilesPengisianTangkiFull,
          ),
          const SizedBox(height: 15),
          CustomImage().buildContentImage(
            maxImage: 1,
            title: 'Dispenser Akhir Pengisian',
            readOnly: isPreviewMode,
            isPreview: isPreviewMode,
            mediaFileList: mediaFilesDispenserAkhirPengisian,
          ),
          const SizedBox(height: 15),
          CustomImage().buildContentImage(
            maxImage: 1,
            title: 'Segel Baru',
            readOnly: isPreviewMode,
            isPreview: isPreviewMode,
            mediaFileList: mediaFilesSegelBaru,
          ),
          const SizedBox(height: 15),
          CustomImage().buildContentImage(
            maxImage: 1,
            title: 'Nota',
            readOnly: isPreviewMode,
            isPreview: isPreviewMode,
            mediaFileList: mediaFilesNota,
          ),
        ],
      ),
    );
  }

  Widget _buildDropdownRit() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Nomor RIT',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.38,
                ),
              ),
            ),
            Expanded(
              child: Container(
                margin: const EdgeInsets.only(left: 10),
                child: Text(
                  'Rute',
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.38,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        Obx(() {
          final rute = controller.selectedRouteRit.value;

          return Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppTheme.divider),
                    borderRadius: BorderRadius.circular(10),
                    color: widget.isPreviewMode
                        ? const Color(0xFFf0f3ff)
                        : Colors.white,
                  ),
                  child: DropdownButton<String>(
                    isExpanded: true,
                    value:
                        controller.listRit.any(
                          (element) =>
                              element.city == controller.selectedRit.value,
                        )
                        ? controller.selectedRit.value
                        : null,
                    hint: Text(
                      'Pilih RIT',
                      style: TextStyles.basicTextStyle(
                        fontFamily: GoogleFonts.hankenGrotesk().fontFamily,
                        fontSize: 15,
                        fontWeight: FontWeight.w400,
                        letterSpacing: 0.48,
                        color: const Color(0xFF9FA2B4),
                      ),
                    ),
                    underline: Container(),
                    items: controller.listRit
                        .map(
                          (element) => DropdownMenuItem<String>(
                            value: element.city,
                            child: Text(
                              'RIT - ${element.city}',
                              style: GoogleFonts.hankenGrotesk(
                                color: Colors.black,
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                                letterSpacing: 0.50,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                    onChanged:
                        widget.isPreviewMode || controller.listRit.isEmpty
                        ? null
                        : (value) {
                            final selectedRit = controller.listRit.firstWhere(
                              (element) => element.city == value,
                            );

                            controller.selectedRit.value = value ?? '';
                            controller.selectedRouteRit.value = selectedRit
                                .route
                                .join(', ');
                          },
                  ),
                ),
              ),
              Expanded(
                child: Container(
                  margin: const EdgeInsets.only(left: 10),
                  child: SharedTextField(
                    isDense: false,
                    readOnly: true,
                    fillColor: const Color(0xFFf0f3ff),
                    hintText: '-',
                    controller: TextEditingController(
                      text: rute.isNotEmpty ? rute : '-',
                    ),
                  ),
                ),
              ),
            ],
          );
        }),
      ],
    );
  }

  Widget _buildTitleField({
    required bool isReadOnly,
    required String title,
    required TextEditingController controller,
    bool? isDate = false,
    bool? isDesc = false,
    bool? isNumber = false,
    bool? isMandatory = false,
    VoidCallback? onTap,
  }) {
    String titleField = '$title*';
    String hintText = 'Masukkan $title';
    TextInputType? keyboardType;
    Color fillColor = Colors.white70;
    List<TextInputFormatter>? inputFormatters;

    if (isNumber == true) {
      keyboardType = TextInputType.number;
      inputFormatters = [FilteringTextInputFormatter.digitsOnly];
    }

    if (isReadOnly) {
      fillColor = const Color(0xFFf0f3ff);
    }

    if (!widget.isPreviewMode && isReadOnly && onTap != null) {
      fillColor = Colors.white;
    }

    if (isDesc == true) {
      titleField = title;
      hintText = 'Masukkan keterangan kendala (opsional)';
    }

    if (isMandatory == false) {
      titleField = title;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          titleField,
          style: TextStyle(
            color: Colors.black,
            fontSize: 15,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.38,
          ),
        ),
        const SizedBox(height: 5),
        SharedTextField(
          isDense: isDesc,
          readOnly: isReadOnly,
          maxLines: isDesc == true ? 4 : null,
          fillColor: fillColor,
          controller: controller,
          hintText: hintText,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          onTap: onTap,
          contentPadding: isDesc == true ? const EdgeInsets.all(12) : null,
          suffixIcon: isDate == false
              ? null
              : const Icon(
                  Icons.calendar_today_outlined,
                  size: 18,
                  color: Color(0xFF524439),
                ),
          validator: isReadOnly || isDesc == true || isMandatory == false
              ? null
              : (String? p1) {
                  if (p1 == null || p1.isEmpty) {
                    return 'Masukkan $title terlebih dahulu';
                  }
                  return null;
                },
        ),
      ],
    );
  }
}
