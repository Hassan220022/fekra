import 'package:flutter/material.dart';
import '../utils/logger.dart';
import 'session_service.dart';

class AppLifecycleService extends WidgetsBindingObserver {
  static AppLifecycleService? _instance;
  static AppLifecycleService get instance => _instance ??= AppLifecycleService._();
  
  AppLifecycleService._();

  final SessionService _sessionService = SessionService.instance;
  VoidCallback? _onSessionExpired;

  void initialize({VoidCallback? onSessionExpired}) {
    _onSessionExpired = onSessionExpired;
    WidgetsBinding.instance.addObserver(this);
    AppLogger.info('AppLifecycleService initialized');
  }

  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    AppLogger.info('AppLifecycleService disposed');
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    
    AppLogger.info('App lifecycle state changed: $state');
    
    switch (state) {
      case AppLifecycleState.resumed:
        _handleAppResumed();
        break;
      case AppLifecycleState.paused:
        _handleAppPaused();
        break;
      case AppLifecycleState.inactive:
        _handleAppInactive();
        break;
      case AppLifecycleState.detached:
        _handleAppDetached();
        break;
      case AppLifecycleState.hidden:
        _handleAppHidden();
        break;
    }
  }

  void _handleAppResumed() {
    AppLogger.info('App resumed');
    
    // Check if session is expired when app is resumed
    if (_sessionService.isAutoSignOutEnabled() && _sessionService.isSessionExpired()) {
      AppLogger.info('Session expired, triggering sign out');
      _onSessionExpired?.call();
    } else {
      // Update last active time
      _sessionService.updateLastActiveTime();
    }
  }

  void _handleAppPaused() {
    AppLogger.info('App paused');
    // Update last active time when app is paused
    _sessionService.updateLastActiveTime();
  }

  void _handleAppInactive() {
    AppLogger.info('App inactive');
    // App is inactive (e.g., during a phone call)
  }

  void _handleAppDetached() {
    AppLogger.info('App detached');
    // App is detached from the engine
  }

  void _handleAppHidden() {
    AppLogger.info('App hidden');
    // App is hidden (iOS specific)
  }

  // Manual method to update activity
  void updateActivity() {
    _sessionService.updateLastActiveTime();
  }

  // Check session status
  bool isSessionValid() {
    return !(_sessionService.isAutoSignOutEnabled() && _sessionService.isSessionExpired());
  }

  // Get session info
  Map<String, dynamic> getSessionInfo() {
    return {
      'isAutoSignOutEnabled': _sessionService.isAutoSignOutEnabled(),
      'isSessionExpired': _sessionService.isSessionExpired(),
      'timeUntilExpiry': _sessionService.getTimeUntilExpiry()?.inMinutes,
    };
  }
}