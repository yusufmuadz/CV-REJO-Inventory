part of '../driver_datasource_impl.dart';

extension DriverSimpanDataDriverMethods on DriverRemoteDataSourceImpl {
  // ============ POST SIMPAN DATA KEBERANGKATAN & HANDOVER DRIVER ============
  Future<ResponseModelBasic> _postSimpanDataDriver(ParamsRit param) async {
    return apiRequest.execute<ResponseModelBasic>(
      request: () => dioClient.post(
        param.isArriveOffice == true
            ? ApiEndpoints.arriveAtOffice
            : ApiEndpoints.saveDataDriver,
        data: _buildDriverFormData(param),
      ),
      parser: (parser) => ResponseModelBasic.fromMap(parser),
    );
  }

  // ============ FORMAT TANGGAL ============
  String _formatRitDate(String date) {
    if (date.isEmpty) return '';

    return DateFormat('yyyy-MM-dd').format(DateTime.parse(date));
  }

  // ============ BUILD DRIVER FORM DATA ============
  Future<FormData> _buildDriverFormData(ParamsRit params) async {
    final isArriveOffice = params.isArriveOffice == true;
    final date = _formatRitDate(params.dateRit);

    return FormData.fromMap({
      'nama_penerima': params.recipient,
      'rit': params.rit,
      'tanggal_rit': isArriveOffice ? params.dateRit : date,
      'km': params.km,
      'foto_km': await params.kmImage.multipart,

      'foto_truck_depan': await MultipartHelper.fromNullableXFile(
        params.frontTruckImage,
      ),
      'foto_truck_kiri': await MultipartHelper.fromNullableXFile(
        params.leftTruckImage,
      ),
      'foto_truck_kanan': await MultipartHelper.fromNullableXFile(
        params.rightTruckImage,
      ),
      'foto_truck_belakang': await MultipartHelper.fromNullableXFile(
        params.backTruckImage,
      ),
      'foto_truck_overall': await MultipartHelper.fromNullableXFile(
        params.overAllTruckImage,
      ),
      'foto_truck_tangki': await MultipartHelper.fromNullableXFile(
        params.tankTruckImage,
      ),
      'foto_truck_sj': await MultipartHelper.fromNullableXFile(
        params.travelDocImage,
      ),
      'foto_truck_uang': await MultipartHelper.fromNullableXFile(
        params.pocketImage,
      ),

      if (isArriveOffice) ...{
        'foto_bukti_tf': await MultipartHelper.fromNullableXFile(
          params.receiptMoneyImage,
        ),
        'foto_kotak_berkas': await MultipartHelper.fromNullableXFile(
          params.fileBoxImage,
        ),
      },
    });
  }
}
