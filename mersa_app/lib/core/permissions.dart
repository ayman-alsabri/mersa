import 'package:permission_handler/permission_handler.dart';

class PermissionHelper {
  /// Request the set of permissions commonly needed by the app.
  static Future<void> ensurePermissions() async {
    final permissions = [
      Permission.camera,
      Permission.photos,
      Permission.storage,
      Permission.locationWhenInUse,
      Permission.notification,
    ];

    for (final p in permissions) {
      try {
        final status = await p.status;
        if (!status.isGranted) {
          await p.request();
        }
      } catch (_) {
        // ignore errors per-permission to avoid blocking startup
      }
    }
  }
}
