import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

class BbmEntity {
  final String isiAwal;
  final String inputNopol;
  final DateTime date;
  final String? desc;
  final String rit;
  final String routeRit;
  final String? nominal;
  final String? typePembayaran;

  final String? imagePathAwalSegel;
  final String? imagePathSegelBaru;
  final String? imagePathNota;
  final String? imagePathFront;
  final String? imagePathDispenserAwal;
  final String? imagePathTangkiFull;
  final String? imagePathDispenserAkhir;

  final List<XFile> mediaFilesFront;
  final List<XFile> mediaFilesAwalSegel;
  final List<XFile> mediaFilesDispenserAwalPengisian;
  final List<XFile> mediaFilesPengisianTangkiFull;
  final List<XFile> mediaFilesDispenserAkhirPengisian;
  final List<XFile> mediaFilesSegelBaru;
  final List<XFile> mediaFilesNota;

  BbmEntity({
    this.desc,
    this.nominal,
    this.typePembayaran,
    this.imagePathFront,
    this.imagePathAwalSegel,
    this.imagePathDispenserAwal,
    this.imagePathTangkiFull,
    this.imagePathDispenserAkhir,
    this.imagePathSegelBaru,
    this.imagePathNota,
    required this.isiAwal,
    required this.inputNopol,
    required this.date,
    required this.rit,
    required this.routeRit,
    required this.mediaFilesFront,
    required this.mediaFilesAwalSegel,
    required this.mediaFilesDispenserAwalPengisian,
    required this.mediaFilesPengisianTangkiFull,
    required this.mediaFilesDispenserAkhirPengisian,
    required this.mediaFilesSegelBaru,
    required this.mediaFilesNota,
  });

  factory BbmEntity.fromJson(Map<String, dynamic> json) {
    String getData({required String value}) {
      String? data = json[value];

      // if (json['content'] != null) {
      //   data ??= json['content'][value];
      // }

      return data ?? '-';
    }

    String getDataImage({required String value}) {
      String? data;

      if (value != 'foto_pengisian') {
        if (json['foto_pengisian'] != null) {
          data ??= json['foto_pengisian'][value];
        }
      } else {
        data ??= json['foto_pengisian']['foto_pengisian'];
      }

      return data ?? '-';
    }

    return BbmEntity(
      isiAwal: getData(value: 'km'),
      inputNopol: getData(value: 'nopol'),
      nominal: getData(value: 'nominal'),
      typePembayaran: getData(value: 'payment_type'),
      date: json['tanggal_pengisian'] != null
          ? DateTime.parse(getData(value: 'tanggal_pengisian'))
          : DateTime.now(),
      rit: getData(value: 'rit'),
      routeRit: getData(value: 'route'),
      desc: getData(value: 'keterangan'),
      imagePathFront: getDataImage(value: 'foto_depan'),
      imagePathAwalSegel: getDataImage(value: 'foto_tangki_sebelum'),
      imagePathSegelBaru: getDataImage(value: 'foto_tangki_sesudah'),
      imagePathDispenserAwal: getDataImage(value: 'foto_dispenser_awal'),
      imagePathTangkiFull: getDataImage(value: 'foto_pengisian'),
      imagePathDispenserAkhir: getDataImage(value: 'foto_dispenser_akhir'),
      imagePathNota: getDataImage(value: 'foto_bukti_bayar'),
      mediaFilesFront: [],
      mediaFilesAwalSegel: [],
      mediaFilesDispenserAwalPengisian: [],
      mediaFilesPengisianTangkiFull: [],
      mediaFilesDispenserAkhirPengisian: [],
      mediaFilesSegelBaru: [],
      mediaFilesNota: [],
    );
  }
}
