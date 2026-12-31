import 'dart:io';

import 'package:permission_handler/permission_handler.dart';

enum MediaPermissionResult {
  granted,
  denied,
  permanentlyDenied,
}

/// Handles camera and photo gallery permissions gracefully across Android & iOS.
class PermissionService {
  Future<MediaPermissionResult> requestCameraPermission() async {
    final status = await Permission.camera.request();
    return _mapStatus(status);
  }

  Future<MediaPermissionResult> requestGalleryPermission() async {
    if (Platform.isIOS) {
      final status = await Permission.photos.request();
      if (status.isLimited || status.isGranted) {
        return MediaPermissionResult.granted;
      }
      return _mapStatus(status);
    }

    // Android 13+ uses READ_MEDIA_IMAGES (`Permission.photos`), older uses storage.
    var status = await Permission.photos.request();
    if (status.isGranted || status.isLimited) {
      return MediaPermissionResult.granted;
    }
    if (status.isPermanentlyDenied) {
      return MediaPermissionResult.permanentlyDenied;
    }
    status = await Permission.storage.request();
    return _mapStatus(status);
  }

  Future<bool> openDeviceAppSettings() => openAppSettings();

  MediaPermissionResult _mapStatus(PermissionStatus status) {
    if (status.isGranted || status.isLimited) {
      return MediaPermissionResult.granted;
    }
    if (status.isPermanentlyDenied) {
      return MediaPermissionResult.permanentlyDenied;
    }
    return MediaPermissionResult.denied;
  }
}
