import 'package:camera/camera.dart';

import '../../../../core/constants/hive_keys.dart';
import '../../../../core/services/hive_service.dart';
import '../../domain/params/post_rit_param.dart';
import '../models/params_rit_hive_mapper.dart';
import 'local_photo_storage_service.dart';

class RitLocalDatasource {
  final HiveService _hiveService;
  final LocalPhotoStorageService _photoStorage;

  RitLocalDatasource({
    required HiveService hiveService,
    required LocalPhotoStorageService photoStorage,
  }) : _hiveService = hiveService,
       _photoStorage = photoStorage;

  Future<void> save(ParamsRit params) async {
    final savedPaths = <String>[];

    Future<XFile> savePhoto(XFile photo, String name) async {
      final result = await _photoStorage.save(
        source: photo,
        directory: 'rit/${params.rit}/${params.dateRit}',
        fileName: '${name}_${DateTime.now().microsecondsSinceEpoch}',
      );

      savedPaths.add(result.path);
      return result;
    }

    Future<XFile?> saveOptionalPhoto(XFile? photo, String name) async {
      if (photo == null) return null;
      return savePhoto(photo, name);
    }

    try {
      final savedParams = ParamsRit(
        isArriveOffice: params.isArriveOffice,
        isRitAdaPenagihan: params.isRitAdaPenagihan,
        recipient: params.recipient,
        rit: params.rit,
        routeRit: params.routeRit,
        dateRit: params.dateRit,
        notaRoute: params.notaRoute,
        km: params.km,
        lat: params.lat,
        long: params.long,
        dateTimeSave: params.dateTimeSave,

        kmImage: await savePhoto(params.kmImage, 'km'),

        frontTruckImage: await saveOptionalPhoto(
          params.frontTruckImage,
          'front',
        ),
        backTruckImage: await saveOptionalPhoto(params.backTruckImage, 'back'),
        rightTruckImage: await saveOptionalPhoto(
          params.rightTruckImage,
          'right',
        ),
        leftTruckImage: await saveOptionalPhoto(params.leftTruckImage, 'left'),
        overAllTruckImage: await saveOptionalPhoto(
          params.overAllTruckImage,
          'overall',
        ),
        tankTruckImage: await saveOptionalPhoto(params.tankTruckImage, 'tank'),
        pocketImage: await saveOptionalPhoto(params.pocketImage, 'pocket'),
        travelDocImage: await saveOptionalPhoto(
          params.travelDocImage,
          'travel_doc',
        ),
        receiptMoneyImage: await saveOptionalPhoto(
          params.receiptMoneyImage,
          'receipt_money',
        ),
        fileBoxImage: await saveOptionalPhoto(params.fileBoxImage, 'box'),
        fileBuktiBayar: await saveOptionalPhoto(
          params.fileBuktiBayar,
          'bukti_bayar',
        ),

        invoiceImages: params.invoiceImages == null
            ? null
            : await Future.wait(
                params.invoiceImages!.asMap().entries.map(
                  (entry) => savePhoto(entry.value, 'invoice_${entry.key}'),
                ),
              ),
      );

      await _hiveService.write(
        HiveKeys.paramsRitDriver,
        ParamsRitHiveMapper.toHive(savedParams),
      );
    } catch (e) {
      // Rollback foto jika penyimpanan Hive gagal.
      await _photoStorage.deleteAll(savedPaths);
      rethrow;
    }
  }

  ParamsRit? get() {
    final data = _hiveService.read<Map<dynamic, dynamic>>(
      HiveKeys.paramsRitDriver,
    );

    if (data == null) return null;

    return ParamsRitHiveMapper.fromHive(data);
  }

  Future<void> delete() async {
    final data = _hiveService.read<Map<dynamic, dynamic>>(
      HiveKeys.paramsRitDriver,
    );

    if (data == null) return;

    // Ambil seluruh path foto.
    final imagePaths = ParamsRitHiveMapper.getImagePaths(data);

    // Hapus foto dari Directory.
    await _photoStorage.deleteAll(imagePaths);

    // Hapus metadata dari Hive.
    await _hiveService.delete(HiveKeys.paramsRitDriver);
  }
}
