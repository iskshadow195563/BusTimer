import 'dart:async';

import 'package:geolocator/geolocator.dart';

class DeviceLocation {
  const DeviceLocation({
    required this.latitude,
    required this.longitude,
    required this.accuracyMeters,
  });

  final double latitude;
  final double longitude;
  final double accuracyMeters;
}

enum LocationFailureType {
  serviceDisabled,
  permissionDenied,
  permissionDeniedForever,
  timeout,
  unavailable,
}

class LocationFailure implements Exception {
  const LocationFailure(this.type, this.message);

  final LocationFailureType type;
  final String message;
}

abstract interface class LocationService {
  Future<DeviceLocation> getCurrentLocation();
  Future<bool> openRelevantSettings(LocationFailureType failureType);
}

class GeolocatorLocationService implements LocationService {
  const GeolocatorLocationService();

  @override
  Future<DeviceLocation> getCurrentLocation() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const LocationFailure(
        LocationFailureType.serviceDisabled,
        '定位服務已關閉，請開啟 GPS 後再定位。',
      );
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      throw const LocationFailure(
        LocationFailureType.permissionDenied,
        '未獲定位權限，請允許定位以自動尋找最近車站。',
      );
    }
    if (permission == LocationPermission.deniedForever) {
      throw const LocationFailure(
        LocationFailureType.permissionDeniedForever,
        '定位權限已被永久拒絕，請到系統設定允許定位。',
      );
    }

    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 0,
          timeLimit: Duration(seconds: 15),
        ),
      );
      return DeviceLocation(
        latitude: position.latitude,
        longitude: position.longitude,
        accuracyMeters: position.accuracy,
      );
    } on TimeoutException {
      throw const LocationFailure(
        LocationFailureType.timeout,
        '暫時未能取得準確位置，請到較空曠位置後再定位。',
      );
    } on LocationServiceDisabledException {
      throw const LocationFailure(
        LocationFailureType.serviceDisabled,
        '定位服務已關閉，請開啟 GPS 後再定位。',
      );
    } on PermissionDeniedException {
      throw const LocationFailure(
        LocationFailureType.permissionDenied,
        '未獲定位權限，請允許定位以自動尋找最近車站。',
      );
    } on Object {
      throw const LocationFailure(
        LocationFailureType.unavailable,
        '目前未能讀取裝置位置，請稍後再定位。',
      );
    }
  }

  @override
  Future<bool> openRelevantSettings(LocationFailureType failureType) {
    if (failureType == LocationFailureType.serviceDisabled) {
      return Geolocator.openLocationSettings();
    }
    return Geolocator.openAppSettings();
  }
}
