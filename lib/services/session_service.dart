import 'package:shared_preferences/shared_preferences.dart';
import '../utils/logger.dart';

class SessionService {
  static const String _keyLastActiveTime = 'last_active_time';
  static const String _keyAutoSignOut = 'auto_sign_out_enabled';
  static const Duration _sessionTimeout = Duration(days: 30);

  static SessionService? _instance;
  static SessionService get instance => _instance ??= SessionService._();
  
  SessionService._();

  SharedPreferences? _prefs;

  Future<void> initialize() async {
    try {
      _prefs = await SharedPreferences.getInstance();
      AppLogger.info('SessionService initialized');
    } catch (e, stackTrace) {
      AppLogger.error('Failed to initialize SessionService', e, stackTrace);
    }
  }

  // Update last active time
  Future<void> updateLastActiveTime() async {
    try {
      await _prefs?.setInt(_keyLastActiveTime, DateTime.now().millisecondsSinceEpoch);
    } catch (e, stackTrace) {
      AppLogger.error('Failed to update last active time', e, stackTrace);
    }
  }

  // Check if session is expired
  bool isSessionExpired() {
    try {
      final lastActiveTime = _prefs?.getInt(_keyLastActiveTime);
      if (lastActiveTime == null) return false;

      final lastActive = DateTime.fromMillisecondsSinceEpoch(lastActiveTime);
      final now = DateTime.now();
      final difference = now.difference(lastActive);

      return difference > _sessionTimeout;
    } catch (e, stackTrace) {
      AppLogger.error('Failed to check session expiry', e, stackTrace);
      return false;
    }
  }

  // Get auto sign out preference
  bool isAutoSignOutEnabled() {
    try {
      return _prefs?.getBool(_keyAutoSignOut) ?? true;
    } catch (e, stackTrace) {
      AppLogger.error('Failed to get auto sign out preference', e, stackTrace);
      return true;
    }
  }

  // Set auto sign out preference
  Future<void> setAutoSignOutEnabled(bool enabled) async {
    try {
      await _prefs?.setBool(_keyAutoSignOut, enabled);
      AppLogger.info('Auto sign out preference updated: $enabled');
    } catch (e, stackTrace) {
      AppLogger.error('Failed to set auto sign out preference', e, stackTrace);
    }
  }

  // Clear session data
  Future<void> clearSession() async {
    try {
      await _prefs?.remove(_keyLastActiveTime);
      AppLogger.info('Session data cleared');
    } catch (e, stackTrace) {
      AppLogger.error('Failed to clear session data', e, stackTrace);
    }
  }

  // Get time until session expires
  Duration? getTimeUntilExpiry() {
    try {
      final lastActiveTime = _prefs?.getInt(_keyLastActiveTime);
      if (lastActiveTime == null) return null;

      final lastActive = DateTime.fromMillisecondsSinceEpoch(lastActiveTime);
      final expiryTime = lastActive.add(_sessionTimeout);
      final now = DateTime.now();

      if (expiryTime.isBefore(now)) return Duration.zero;
      return expiryTime.difference(now);
    } catch (e, stackTrace) {
      AppLogger.error('Failed to get time until expiry', e, stackTrace);
      return null;
    }
  }
}