import 'package:permission_handler/permission_handler.dart';
import '../utils/logger.dart';

class PermissionService {
  static PermissionService? _instance;
  static PermissionService get instance => _instance ??= PermissionService._();
  
  PermissionService._();

  // Check microphone permission status
  Future<PermissionStatus> getMicrophonePermissionStatus() async {
    try {
      final status = await Permission.microphone.status;
      AppLogger.info('Microphone permission status: $status');
      return status;
    } catch (e, stackTrace) {
      AppLogger.error('Failed to get microphone permission status', e, stackTrace);
      return PermissionStatus.denied;
    }
  }

  // Request microphone permission
  Future<PermissionStatus> requestMicrophonePermission() async {
    try {
      AppLogger.info('Requesting microphone permission');
      final status = await Permission.microphone.request();
      AppLogger.info('Microphone permission result: $status');
      return status;
    } catch (e, stackTrace) {
      AppLogger.error('Failed to request microphone permission', e, stackTrace);
      return PermissionStatus.denied;
    }
  }

  // Check if microphone permission is granted
  Future<bool> isMicrophonePermissionGranted() async {
    final status = await getMicrophonePermissionStatus();
    return status == PermissionStatus.granted;
  }

  // Ensure microphone permission is granted
  Future<bool> ensureMicrophonePermission() async {
    try {
      final currentStatus = await getMicrophonePermissionStatus();
      
      if (currentStatus == PermissionStatus.granted) {
        return true;
      }
      
      if (currentStatus == PermissionStatus.denied) {
        final requestResult = await requestMicrophonePermission();
        return requestResult == PermissionStatus.granted;
      }
      
      if (currentStatus == PermissionStatus.permanentlyDenied) {
        AppLogger.warning('Microphone permission permanently denied');
        return false;
      }
      
      return false;
    } catch (e, stackTrace) {
      AppLogger.error('Failed to ensure microphone permission', e, stackTrace);
      return false;
    }
  }

  // Open app settings - Use permission_handler's openAppSettings function
  Future<bool> openSystemSettings() async {
    try {
      AppLogger.info('Opening app settings');
      return await openAppSettings();
    } catch (e, stackTrace) {
      AppLogger.error('Failed to open app settings', e, stackTrace);
      return false;
    }
  }

  // Get user-friendly permission message
  String getPermissionMessage(PermissionStatus status) {
    switch (status) {
      case PermissionStatus.granted:
        return 'Microphone access granted';
      case PermissionStatus.denied:
        return 'Microphone access is required to record your ideas. Please grant permission to continue.';
      case PermissionStatus.restricted:
        return 'Microphone access is restricted on this device.';
      case PermissionStatus.limited:
        return 'Microphone access is limited. Full access is recommended for best experience.';
      case PermissionStatus.permanentlyDenied:
        return 'Microphone access has been permanently denied. Please enable it in Settings to record ideas.';
      case PermissionStatus.provisional:
        return 'Microphone access is provisional. Please confirm to continue.';
    }
  }

  // Check storage permission (for saving audio files)
  Future<bool> ensureStoragePermission() async {
    try {
      // On newer Android versions, we don't need explicit storage permission
      // for app-specific directories
      return true;
    } catch (e, stackTrace) {
      AppLogger.error('Failed to ensure storage permission', e, stackTrace);
      return false;
    }
  }
}
