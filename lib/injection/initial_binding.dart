import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import 'package:hive_ce/hive.dart';

import '../core/middlewares/session_manager.dart';
// import '../core/network/connectivity_network.dart';
import '../core/network/dio_client.dart';
import '../core/network/koneksi_check.dart';
import '../core/services/aws_image_service.dart';
import '../core/services/camera_service.dart';
import '../core/services/contact_service.dart';
import '../core/services/dialog_service.dart';
import '../core/services/hive_service.dart';
import '../core/services/location_stream_service.dart';
import '../core/services/route_stack_service.dart';
import '../core/services/storage_service.dart';
import '../features/rit_information/data/local/local_photo_storage_service.dart';
import '../features/rit_information/data/local/rit_local_datasource.dart';
import '../modules/helpers/api_request_handler.dart';
import '../modules/helpers/repository_request_handler.dart';
import 'injection_datasource.dart';
import 'injection_repository.dart';
import 'injection_usecase.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<RouteStackService>(RouteStackService(), permanent: true);
    _injectioDefault();
    injectionUsecase();
    injectionDataSource();
    injectionRepository();
  }

  void _injectioDefault() {
    Get.put<KoneksiCheck>(KoneksiCheck(), permanent: true);
    Get.lazyPut<FlutterSecureStorage>(() {
      debugPrint('✅ FlutterSecureStorage created');
      return FlutterSecureStorage();
    }, fenix: true);
    Get.lazyPut<TokenStorage>(() {
      debugPrint('✅ TokenStorage created');
      return TokenStorage(Get.find<FlutterSecureStorage>());
    }, fenix: true);

    // Register DialogService
    Get.lazyPut<DialogService>(() => DialogService(), fenix: true);

    // Jika pakai DIO
    Get.lazyPut<DioClient>(
      () => DioClient(Get.find<TokenStorage>()),
      fenix: true,
    );

    // Jika pakai AwsStorageService
    Get.lazyPut<AwsStorageService>(
      () => AwsStorageService(awsDio: Get.find<DioClient>().dio),
      fenix: true,
    );

    // Jika pakai LocationStreamService
    Get.lazyPut<LocationStreamService>(
      () => LocationStreamService(),
      fenix: true,
    );

    // Jika pakai ApiRequestHandler
    Get.lazyPut<ApiRequestHandler>(
      () => ApiRequestHandler(Get.find<DioClient>()),
      fenix: true,
    );

    // Jika pakai RepositoryRequestHandler
    Get.lazyPut<RepositoryRequestHandler>(
      () => RepositoryRequestHandler(),
      fenix: true,
    );

    // Khusus Untuk Simpan Data Keberangkatan & Handover
    Get.lazyPut(() => LocalPhotoStorageService());

    Get.lazyPut(
      () => RitLocalDatasource(
        hiveService: Get.find<HiveService>(),
        photoStorage: Get.find<LocalPhotoStorageService>(),
      ),
    );

    Get.lazyPut<ContactService>(() => ContactService(), fenix: true);
    Get.lazyPut<SessionManager>(() => SessionManager(), fenix: true);

    Get.lazyPut<CameraControllerService>(
      () => CameraControllerService(),
      fenix: true,
    );
  }
}
