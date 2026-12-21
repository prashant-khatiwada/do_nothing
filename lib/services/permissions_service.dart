import 'package:permission_handler/permission_handler.dart' show Permission, PermissionStatus;
import 'package:permission_handler/permission_handler.dart' as ph;
import 'package:do_nothing/utils/logger.dart';
import 'package:do_nothing/utils/result.dart';

class PermissionsService {
  /// Check if microphone permission is granted
  Future<bool> isMicrophoneGranted() async {
    final status = await Permission.microphone.status;
    return status.isGranted;
  }

  /// Request microphone permission with explanation
  Future<Result<bool>> requestMicrophonePermission() async {
    try {
      final status = await Permission.microphone.status;
      
      if (status.isGranted) {
        AppLogger.d('Microphone permission already granted');
        return success(true);
      }

      if (status.isPermanentlyDenied) {
        AppLogger.w('Microphone permission permanently denied');
        return failure('Microphone permission is permanently denied. Please enable it in Settings.');
      }

      // Request permission
      final result = await Permission.microphone.request();
      
      if (result.isGranted) {
        AppLogger.d('Microphone permission granted');
        return success(true);
      } else if (result.isDenied) {
        AppLogger.w('Microphone permission denied');
        return failure('Microphone permission is required for sound detection. Please grant permission to continue.');
      } else if (result.isPermanentlyDenied) {
        AppLogger.w('Microphone permission permanently denied');
        return failure('Microphone permission is permanently denied. Please enable it in Settings > Do Nothing > Microphone.');
      }

      return failure('Unknown permission status');
    } catch (e, stackTrace) {
      AppLogger.e('Error requesting microphone permission', e, stackTrace);
      return failure('Error requesting microphone permission: $e');
    }
  }

  /// Open app settings (delegates to permission_handler)
  Future<bool> openAppSettings() async {
    try {
      // Use permission_handler's openAppSettings function
      return await ph.openAppSettings();
    } catch (e, stackTrace) {
      AppLogger.e('Error opening app settings', e, stackTrace);
      return false;
    }
  }
  
  /// Get permission status message
  String getPermissionStatusMessage(PermissionStatus status) {
    switch (status) {
      case PermissionStatus.granted:
        return 'Granted';
      case PermissionStatus.denied:
        return 'Denied';
      case PermissionStatus.restricted:
        return 'Restricted';
      case PermissionStatus.limited:
        return 'Limited';
      case PermissionStatus.permanentlyDenied:
        return 'Permanently Denied';
      default:
        return 'Unknown';
    }
  }

  /// Check all required permissions
  Future<Map<String, bool>> checkAllPermissions() async {
    return {
      'microphone': await isMicrophoneGranted(),
      // Motion sensors don't require permissions
    };
  }
}

