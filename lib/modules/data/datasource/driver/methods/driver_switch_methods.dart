part of '../driver_datasource_impl.dart';

extension DriverSwitchMethods on DriverRemoteDataSourceImpl {
  // ============ POST SWITCH DRIVER ============

  Future<ResponseModelBasic> _postSwitchDriver(ParamsAddAssistant param) async {
    return apiRequest.execute<ResponseModelBasic>(
      request: () => dioClient.post(
        ApiEndpoints.changeDriver,
        data: _buildFormDataSwitchDriver(param),
      ),
      parser: (parser) => ResponseModelBasic.fromMap(parser),
    );
  }

  // ============ BUILD FORM DATA ============
  Future<FormData> _buildFormDataSwitchDriver(ParamsAddAssistant params) async {
    return FormData.fromMap({
      "no_rit": params.district,
      "tanggal_rit": _formatRitDate(
        params.dateRIT ?? DateTime.now().toString(),
      ),
      "iddriver": params.idDriver,
      "idmobil": params.idKendaraan,
      "keterangan": params.desc,
    });
  }
}
