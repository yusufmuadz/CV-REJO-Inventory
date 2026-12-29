import 'package:camera/camera.dart';

import '../../domain/params/post_rit_param.dart';

class ParamsRitHiveMapper {
  /// Entity -> Hive
  static Map<String, dynamic> toHive(ParamsRit data) {
    return {
      'isArriveOffice': data.isArriveOffice,
      'isRitAdaPenagihan': data.isRitAdaPenagihan,
      'recipient': data.recipient,
      'rit': data.rit,
      'routeRit': data.routeRit,
      'dateRit': data.dateRit,
      'notaRoute': data.notaRoute,
      'km': data.km,
      'lat': data.lat,
      'long': data.long,
      'dateTimeSave': data.dateTimeSave,

      'kmImage': data.kmImage.path,
      'frontTruckImage': data.frontTruckImage?.path,
      'backTruckImage': data.backTruckImage?.path,
      'rightTruckImage': data.rightTruckImage?.path,
      'leftTruckImage': data.leftTruckImage?.path,
      'overAllTruckImage': data.overAllTruckImage?.path,
      'tankTruckImage': data.tankTruckImage?.path,
      'pocketImage': data.pocketImage?.path,
      'travelDocImage': data.travelDocImage?.path,
      'receiptMoneyImage': data.receiptMoneyImage?.path,
      'fileBoxImage': data.fileBoxImage?.path,
      'fileBuktiBayar': data.fileBuktiBayar?.path,

      'invoiceImages': data.invoiceImages?.map((e) => e.path).toList(),
    };
  }

  /// Hive -> Entity
  static ParamsRit fromHive(Map<dynamic, dynamic> data) {
    XFile? toXFile(dynamic path) {
      if (path == null) return null;
      return XFile(path.toString());
    }

    return ParamsRit(
      isArriveOffice: data['isArriveOffice'] as bool,
      isRitAdaPenagihan: data['isRitAdaPenagihan'] as bool?,
      recipient: data['recipient'] as String?,
      rit: data['rit'] as String,
      routeRit: data['routeRit'] as String?,
      dateRit: data['dateRit'] as String,
      notaRoute: data['notaRoute'] as String?,
      km: data['km'] as String,
      lat: data['lat'] as String?,
      long: data['long'] as String?,
      dateTimeSave: data['dateTimeSave'] as String?,

      kmImage: XFile(data['kmImage'] as String),
      frontTruckImage: toXFile(data['frontTruckImage']),
      backTruckImage: toXFile(data['backTruckImage']),
      rightTruckImage: toXFile(data['rightTruckImage']),
      leftTruckImage: toXFile(data['leftTruckImage']),
      overAllTruckImage: toXFile(data['overAllTruckImage']),
      tankTruckImage: toXFile(data['tankTruckImage']),
      pocketImage: toXFile(data['pocketImage']),
      travelDocImage: toXFile(data['travelDocImage']),
      receiptMoneyImage: toXFile(data['receiptMoneyImage']),
      fileBoxImage: toXFile(data['fileBoxImage']),
      fileBuktiBayar: toXFile(data['fileBuktiBayar']),

      invoiceImages: (data['invoiceImages'] as List?)
          ?.map((e) => XFile(e.toString()))
          .toList(),
    );
  }

  static List<String> getImagePaths(Map<dynamic, dynamic> data) {
    final paths = <String>[];

    const imageKeys = [
      'kmImage',
      'frontTruckImage',
      'backTruckImage',
      'rightTruckImage',
      'leftTruckImage',
      'overAllTruckImage',
      'tankTruckImage',
      'pocketImage',
      'travelDocImage',
      'receiptMoneyImage',
      'fileBoxImage',
      'fileBuktiBayar',
    ];

    for (final key in imageKeys) {
      final path = data[key]?.toString();

      if (path != null && path.isNotEmpty) {
        paths.add(path);
      }
    }

    final invoices = data['invoiceImages'] as List?;

    if (invoices != null) {
      for (final path in invoices) {
        if (path != null && path.toString().isNotEmpty) {
          paths.add(path.toString());
        }
      }
    }

    return paths;
  }
}
