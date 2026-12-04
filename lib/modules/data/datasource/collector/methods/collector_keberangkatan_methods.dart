part of '../collector_datasource_impl.dart';

extension CollectorKeberangkatanMethods on CollectorRemoteDataSourceImpl {
  // ============ POST SIMPAN KEBERANGKATAN & HANDOVER COLLECTOR ============
  Future<ResponseModelBasic> _postSimpanDataCollector(ParamsRit param) async {
    final isHandover = param.isArriveOffice == true;
    return apiRequest.execute<ResponseModelBasic>(
      request: () => dioClient.post(
        isHandover
            ? ApiEndpoints.arriveAtOfficeCollector
            : ApiEndpoints.saveDataCollector,
        data: _buildCollectorFormData(param, isHandover: isHandover),
        contentType: Headers.multipartFormDataContentType,
      ),
      parser: (parser) => ResponseModelBasic.fromMap(parser),
    );
  }

  // ======== BUILD COLLECTOR FORM DATA ========

  Future<FormData> _buildCollectorFormData(
    ParamsRit params, {
    bool isHandover = false,
  }) async {
    final frontTruckImage = params.frontTruckImage;
    final leftTruckImage = params.leftTruckImage;
    final rightTruckImage = params.rightTruckImage;
    final backTruckImage = params.backTruckImage;

    final invoiceImages = params.invoiceImages ?? [];

    return FormData.fromMap({
      'no_rute': params.routeRit,
      'nota_rute': params.notaRoute,
      'lat': params.lat,
      'long': params.long,
      'km': params.km,
      'file_kilometer': await params.kmImage.multipart,

      if (isHandover) 'penerima_berkas': params.recipient,

      if (isHandover)
        'file_dokumen': await MultipartHelper.fromNullableXFile(
          params.travelDocImage,
        )
      else if (invoiceImages.isNotEmpty)
        'file_dokumen': await MultipartHelper.fromNullableXFile(
          invoiceImages.first,
        ),

      if (frontTruckImage?.path.isNotEmpty ?? false)
        'file_depan': await MultipartHelper.fromNullableXFile(frontTruckImage),

      if (leftTruckImage?.path.isNotEmpty ?? false)
        'file_kiri': await MultipartHelper.fromNullableXFile(leftTruckImage),

      if (rightTruckImage?.path.isNotEmpty ?? false)
        'file_kanan': await MultipartHelper.fromNullableXFile(rightTruckImage),

      if (backTruckImage?.path.isNotEmpty ?? false)
        'file_belakang': await MultipartHelper.fromNullableXFile(
          backTruckImage,
        ),

      if (isHandover && (params.fileBuktiBayar?.path.isNotEmpty ?? false))
        'file_bukti': await MultipartHelper.fromNullableXFile(
          params.fileBuktiBayar,
        ),

      if (isHandover && (params.fileBoxImage?.path.isNotEmpty ?? false))
        'file_kotak_berkas': await MultipartHelper.fromNullableXFile(
          params.fileBoxImage,
        ),
    });
  }
}
