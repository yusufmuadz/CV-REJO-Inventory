import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';

import 'dialog_service.dart';

class LocationStreamService extends GetxService with WidgetsBindingObserver {
  StreamSubscription<Position>? _subscription;
  StreamSubscription<ServiceStatus>? _gpsStatusSubscription;

  Future<void>? _startFuture;
  int _trackingGeneration = 0;

  bool _isLocationDialogOpen = false;
  bool _gpsDialogShown = false;
  bool _permissionDialogShown = false;

  final dialogService = Get.find<DialogService>();

  final Rxn<Position> currentPosition = Rxn<Position>();

  final RxBool isGpsEnabled = false.obs;
  final RxBool isTracking = false.obs;
  final RxBool isInitializing = false.obs;
  final RxBool shouldTrack = false.obs;

  final Rxn<DateTime> lastUpdateTime = Rxn<DateTime>();
  final RxString locationError = ''.obs;

  final StreamController<Position> _positionController =
      StreamController<Position>.broadcast();

  bool get isStreamActive => isTracking.value;

  bool get hasReceivedLocation => lastUpdateTime.value != null;

  bool get isLocationFresh {
    final lastUpdate = lastUpdateTime.value;

    if (lastUpdate == null) return false;

    final age = DateTime.now().difference(lastUpdate);

    return age >= Duration.zero && age <= const Duration(seconds: 15);
  }

  // ============================================================
  // INITIALIZATION
  // ============================================================

  @override
  void onInit() {
    super.onInit();

    WidgetsBinding.instance.addObserver(this);

    listenGpsStatus();

    checkGpsStatus().catchError((error) {
      debugPrint('[GPS] Initial check error: $error');
    });
  }

  // ============================================================
  // APP LIFECYCLE
  // ============================================================

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      debugPrint('[GPS] App resumed');

      if (shouldTrack.value) {
        _refreshAndRestart();
      }
    }
  }

  Future<void> _refreshAndRestart() async {
    try {
      final enabled = await checkGpsStatus();

      if (!enabled || !shouldTrack.value) return;

      await startTracking();
    } catch (e) {
      debugPrint('[GPS] Resume tracking error: $e');
    }
  }

  // ============================================================
  // GPS STATUS LISTENER
  // ============================================================

  void listenGpsStatus() {
    _gpsStatusSubscription?.cancel();

    _gpsStatusSubscription = Geolocator.getServiceStatusStream().listen(
      (status) async {
        final enabled = status == ServiceStatus.enabled;

        isGpsEnabled.value = enabled;

        debugPrint('========== GPS STATUS LISTEN ==========');
        debugPrint('[GPS] Status       : $status');
        debugPrint('[GPS] Enabled      : $enabled');
        debugPrint('[GPS] Should Track : ${shouldTrack.value}');
        debugPrint('[GPS] Is Tracking  : ${isTracking.value}');

        if (!enabled) {
          locationError.value = 'GPS_MATI';

          await stopTracking(keepTrackingIntent: true);

          debugPrint('[GPS] GPS OFF -> STREAM STOPPED');

          if (shouldTrack.value) {
            await _showGpsDisabledDialog();
          }
        } else {
          locationError.value = '';
          _gpsDialogShown = false;

          debugPrint('[GPS] GPS ON -> CHECK AUTO RESTART');

          if (shouldTrack.value) {
            try {
              await startTracking();

              debugPrint('[GPS] Auto restart: ${isTracking.value}');
            } catch (e) {
              debugPrint('[GPS] Auto restart error: $e');
            }
          }
        }

        debugPrint('[GPS] Should Track: ${shouldTrack.value}');
        debugPrint('[GPS] Stream Active: ${isTracking.value}');
        debugPrint('=======================================');
      },
      onError: (error) {
        locationError.value = error.toString();

        debugPrint('[GPS] Status listener error: $error');
      },
    );
  }

  // ============================================================
  // CHECK GPS STATUS
  // ============================================================

  Future<bool> checkGpsStatus() async {
    final enabled = await Geolocator.isLocationServiceEnabled();

    isGpsEnabled.value = enabled;

    if (!enabled) {
      locationError.value = 'GPS_MATI';

      await stopTracking(keepTrackingIntent: true);

      if (shouldTrack.value) {
        await _showGpsDisabledDialog();
      }
    } else {
      locationError.value = '';
      _gpsDialogShown = false;
    }

    return enabled;
  }

  // ============================================================
  // LOCATION DIALOG
  // ============================================================

  Future<void> _showLocationDialog({
    required String title,
    required String message,
    required String buttonText,
    required Future<void> Function() onAction,
  }) async {
    if (_isLocationDialogOpen || !Get.isRegistered<NavigatorState>()) {
      // GetX normally manages its navigator internally.
      // The dialog is shown below when a navigator is available.
    }

    if (_isLocationDialogOpen || Get.overlayContext == null) {
      return;
    }

    _isLocationDialogOpen = true;

    try {
      await dialogService.showError(
        title,
        message,
        // singleButton: false,
        // titleButton1: 'Nanti',
        titleButton1: buttonText,
        onPressed1: () async {
          Get.back();
          await onAction();
        },
        // onPressed2: () async {
        //   Get.back();
        //   await onAction();
        // },
      );
      // await Get.dialog<void>(
      //   AlertDialog(
      //     title: Text(title),
      //     content: Text(message),
      //     actions: [
      //       TextButton(
      //         onPressed: () {
      //           Get.back();
      //         },
      //         child: const Text('Nanti'),
      //       ),
      //       ElevatedButton(
      //         onPressed: () async {
      //           Get.back();
      //           await onAction();
      //         },
      //         child: Text(buttonText),
      //       ),
      //     ],
      //   ),
      //   barrierDismissible: false,
      // );
    } finally {
      _isLocationDialogOpen = false;
    }
  }

  // ============================================================
  // GPS DISABLED DIALOG
  // ============================================================

  Future<void> _showGpsDisabledDialog() async {
    if (_gpsDialogShown) return;

    _gpsDialogShown = true;

    await _showLocationDialog(
      title: 'GPS Tidak Aktif',
      message:
          'GPS perangkat sedang tidak aktif. '
          'Aktifkan GPS agar aplikasi dapat mengambil lokasi.',
      buttonText: 'Aktifkan GPS',
      onAction: () async {
        await Geolocator.openLocationSettings();
      },
    );
  }

  // ============================================================
  // PERMISSION DENIED DIALOG
  // ============================================================

  Future<void> _showPermissionDeniedDialog({
    required bool permanentlyDenied,
  }) async {
    if (_permissionDialogShown) return;

    _permissionDialogShown = true;

    await _showLocationDialog(
      title: 'Izin Lokasi Dibutuhkan',
      message: permanentlyDenied
          ? 'Izin lokasi ditolak secara permanen. '
                'Silakan buka pengaturan aplikasi dan aktifkan izin lokasi.'
          : 'Aplikasi membutuhkan izin lokasi untuk '
                'mengambil koordinat pengiriman.',
      buttonText: 'Pengaturan Aplikasi',
      onAction: () async {
        await Geolocator.openAppSettings();
      },
    );
  }

  // ============================================================
  // START TRACKING
  // ============================================================

  Future<void> startTracking() async {
    shouldTrack.value = true;

    if (isTracking.value) return;

    final existingFuture = _startFuture;

    if (existingFuture != null) {
      await existingFuture;
      return;
    }

    final future = _startTrackingInternal();
    _startFuture = future;

    try {
      await future;
    } finally {
      if (identical(_startFuture, future)) {
        _startFuture = null;
      }
    }
  }

  Future<void> _startTrackingInternal() async {
    if (isTracking.value || isInitializing.value) return;

    isInitializing.value = true;

    locationError.value = '';

    final generation = _trackingGeneration;

    try {
      // CHECK GPS
      final enabled = await Geolocator.isLocationServiceEnabled();

      isGpsEnabled.value = enabled;

      if (!enabled) {
        locationError.value = 'GPS_MATI';

        await _showGpsDisabledDialog();

        throw Exception('GPS_MATI');
      }

      // CHECK PERMISSION
      var permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        final permanentlyDenied =
            permission == LocationPermission.deniedForever;

        locationError.value = permanentlyDenied
            ? 'PERMISSION_PERMANEN'
            : 'PERMISSION_DITOLAK';

        await _showPermissionDeniedDialog(permanentlyDenied: permanentlyDenied);

        throw Exception(locationError.value);
      }

      if (permission == LocationPermission.unableToDetermine) {
        locationError.value = 'PERMISSION_TIDAK_DAPAT_DITENTUKAN';

        throw Exception(locationError.value);
      }

      _permissionDialogShown = false;

      if (!_canContinueStarting(generation)) return;

      // GET LAST KNOWN POSITION
      final lastPosition = await Geolocator.getLastKnownPosition();

      if (!_canContinueStarting(generation)) return;

      if (lastPosition != null) {
        currentPosition.value = lastPosition;
      }

      // START POSITION STREAM
      _subscription =
          Geolocator.getPositionStream(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.high,
              distanceFilter: 5,
            ),
          ).listen(
            (Position position) {
              currentPosition.value = position;
              lastUpdateTime.value = DateTime.now();

              if (!_positionController.isClosed) {
                _positionController.add(position);
              }

              debugPrint('========== LOCATION STREAM LISTEN ==========');
              debugPrint('[GPS] Stream Active: ${isTracking.value}');
              debugPrint('[GPS] Latitude: ${position.latitude}');
              debugPrint('[GPS] Longitude: ${position.longitude}');
              debugPrint('[GPS] Accuracy: ${position.accuracy} m');
              debugPrint('[GPS] Timestamp: ${position.timestamp}');
              debugPrint('=============================================');
            },
            onError: (error) {
              locationError.value = error.toString();
              isTracking.value = false;

              debugPrint('[GPS] Position stream error: $error');

              _subscription?.cancel();
              _subscription = null;
            },
            onDone: () {
              isTracking.value = false;
              _subscription = null;

              debugPrint('[GPS] Position stream DONE');
            },
          );

      isTracking.value = true;

      debugPrint('[GPS] Location stream STARTED');
      debugPrint('[GPS] Stream Active: ${isTracking.value}');
    } catch (e) {
      isTracking.value = false;

      debugPrint('[GPS] Start tracking error: $e');

      rethrow;
    } finally {
      isInitializing.value = false;
    }
  }

  bool _canContinueStarting(int generation) {
    return shouldTrack.value && generation == _trackingGeneration;
  }

  // ============================================================
  // GET LATEST POSITION
  // ============================================================

  Future<Position> getLatestPosition({
    Duration maxAge = const Duration(seconds: 15),
    double maxAccuracy = 50,
    Duration timeout = const Duration(seconds: 8),
  }) async {
    final gpsEnabled = await checkGpsStatus();

    if (!gpsEnabled) {
      throw Exception('GPS_MATI');
    }

    var cachedPosition = currentPosition.value;

    if (_isUsable(cachedPosition, maxAge: maxAge, maxAccuracy: maxAccuracy)) {
      return cachedPosition!;
    }

    if (!isTracking.value) {
      await startTracking();
    }

    // Periksa ulang cache setelah stream mulai.
    cachedPosition = currentPosition.value;

    if (_isUsable(cachedPosition, maxAge: maxAge, maxAccuracy: maxAccuracy)) {
      return cachedPosition!;
    }

    try {
      return await _positionController.stream
          .firstWhere(
            (position) =>
                _isUsable(position, maxAge: maxAge, maxAccuracy: maxAccuracy),
          )
          .timeout(timeout);
    } on TimeoutException {
      final fallback = currentPosition.value;

      if (_isUsable(
        fallback,
        maxAge: const Duration(minutes: 5),
        maxAccuracy: 100,
      )) {
        return fallback!;
      }

      throw Exception('GPS_TIMEOUT');
    }
  }

  bool _isUsable(
    Position? position, {
    required Duration maxAge,
    required double maxAccuracy,
  }) {
    if (position == null) return false;

    final age = DateTime.now().difference(position.timestamp);

    return age >= Duration.zero &&
        age <= maxAge &&
        position.accuracy <= maxAccuracy;
  }

  // ============================================================
  // STOP TRACKING
  // ============================================================

  Future<void> stopTracking({bool keepTrackingIntent = false}) async {
    debugPrint('[GPS] stopTracking CALLED');
    debugPrint('[GPS] keepTrackingIntent: $keepTrackingIntent');

    if (!keepTrackingIntent) {
      shouldTrack.value = false;
    }

    _trackingGeneration++;

    await _subscription?.cancel();

    _subscription = null;
    isTracking.value = false;

    debugPrint('[GPS] Location stream STOPPED');
    debugPrint('[GPS] Should Track: ${shouldTrack.value}');
    debugPrint('[GPS] Stream Active: ${isTracking.value}');
  }

  // ============================================================
  // DISPOSE
  // ============================================================

  Future<void> _disposeStreams() async {
    await stopTracking();

    await _gpsStatusSubscription?.cancel();
    _gpsStatusSubscription = null;

    await _positionController.close();
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);

    unawaited(_disposeStreams());

    super.onClose();
  }
}
