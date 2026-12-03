import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';

enum NotificationPermissionState { granted, denied, blocked }

/// Wraps the platform notification permission so UI code depends on a
/// provider instead of calling the plugin directly.
class NotificationPermissionService {
  const NotificationPermissionService();

  Future<NotificationPermissionState> status() async {
    return _map(await Permission.notification.status);
  }

  Future<NotificationPermissionState> request() async {
    return _map(await Permission.notification.request());
  }

  Future<void> openSettings() => openAppSettings();

  NotificationPermissionState _map(PermissionStatus status) {
    if (status.isGranted || status.isLimited) {
      return NotificationPermissionState.granted;
    }
    if (status.isPermanentlyDenied) {
      return NotificationPermissionState.blocked;
    }
    return NotificationPermissionState.denied;
  }
}

final notificationPermissionProvider = Provider<NotificationPermissionService>(
  (ref) => const NotificationPermissionService(),
);
