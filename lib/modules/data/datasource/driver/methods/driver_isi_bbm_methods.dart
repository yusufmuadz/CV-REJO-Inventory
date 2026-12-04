part of '../driver_datasource_impl.dart';

extension DriverIsiBbmMethods on DriverRemoteDataSourceImpl {
  // ============ POST SIMPAN ISI BBM DRIVER ============

  Future<ResponseModelBasic> _postSimpanIsiBBM(ParamsIsiBbm param) async {
    return apiRequest.execute<ResponseModelBasic>(
      request: () => dioClient.post(
        ApiEndpoints.isiBbm,
        data: _buildFormDataIsiBBM(param),
      ),
      parser: (parser) => ResponseModelBasic.fromMap(parser),
    );
  }

  // ============ BUILD FORM DATA ============
  Future<FormData> _buildFormDataIsiBBM(ParamsIsiBbm params) async {
    return FormData.fromMap({
      'no_rit': params.noRit,
      'tanggal_rit': params.dateRit,
      'km': params.fieldKm,
      'nopol': params.fieldNopol,
      'payment_type': params.paymentMethod ?? 'cash',
      'payment_nominal': params.paymentNominal ?? 0,
      'desc': params.fieldDesc,
      'lat': params.lat,
      'long': params.long,
      'file_segel_sebelum': await MultipartHelper.fromNullableXFile(
        params.imagesSealBefore?[0],
      ),
      'file_segel_sesudah': await MultipartHelper.fromNullableXFile(
        params.imagesSealAfter?[0],
      ),
      'file_bukti_pembayaran': await MultipartHelper.fromNullableXFile(
        params.imagesBuktiPembayaran?[0],
      ),
      'file_depan': await MultipartHelper.fromNullableXFile(
        params.imagesFrontTransportation?[0],
      ),
      'file_dispenser_awal': await MultipartHelper.fromNullableXFile(
        params.imagesDispenserAwal?[0],
      ),
      'file_dispenser_akhir': await MultipartHelper.fromNullableXFile(
        params.imagesDispenserAkhir?[0],
      ),
      'file_pengisian_full': await MultipartHelper.fromNullableXFile(
        params.imagesPengisianFull?[0],
      ),
    });
  }
}
