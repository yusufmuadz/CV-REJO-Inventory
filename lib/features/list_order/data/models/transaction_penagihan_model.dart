class TransactionPengihanModel {
  final bool includePiutang;
  final List<DataPiutang> dataPiutang;

  TransactionPengihanModel({
    required this.includePiutang,
    required this.dataPiutang,
  });

  factory TransactionPengihanModel.fromJson(Map<String, dynamic> json) {
    return TransactionPengihanModel(
      includePiutang: json['include_piutang'],
      dataPiutang: json['data_piutang'] == null
          ? []
          : List<DataPiutang>.from(
              json['data_piutang'].map((x) => DataPiutang.fromJson(x)),
            ),
    );
  }
}

class DataPiutang {
  final String prpId;
  final String pdrpId;
  final String noSJ;
  final String noRoute;
  final String notaRoute;
  final String namaRoute;
  final String tanggalTagih;
  final String idTransaksiPiutang;
  final String idPiutang;
  final String statusPiutang;
  final bool statusSampai;
  final bool statusTagih;

  DataPiutang({
    required this.prpId,
    required this.pdrpId,
    required this.noSJ,
    required this.noRoute,
    required this.notaRoute,
    required this.namaRoute,
    required this.tanggalTagih,
    required this.idTransaksiPiutang,
    required this.idPiutang,
    required this.statusPiutang,
    required this.statusSampai,
    required this.statusTagih,
  });

  factory DataPiutang.fromJson(Map<String, dynamic> json) {
    return DataPiutang(
      prpId: json['prp_id'] ?? '',
      pdrpId: json['pdrp_id'] ?? '',
      noSJ: json['no_sj'] ?? '',
      noRoute: json['no_rute'] ?? '',
      notaRoute: json['nota_rute'] ?? '',
      namaRoute: json['nama_rute'] ?? '',
      tanggalTagih: json['tanggal_tagih'] ?? '',
      idTransaksiPiutang: json['idtransaksipiutang'] ?? '',
      idPiutang: json['id_piutang'] ?? '',
      statusPiutang: json['statuspiutang'] ?? '',
      statusSampai: json['statussampai'] ?? false,
      statusTagih: json['statustagih'] ?? false,
    );
  }
}
