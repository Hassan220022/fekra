import 'package:flutter/material.dart';
import '../utils/logger.dart';

class NavigationService {
  static NavigationService? _instance;
  static NavigationService get instance => _instance ??= NavigationService._();
  
  NavigationService._();

  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  NavigatorState? get navigator => navigatorKey.currentState;
  BuildContext? get context => navigatorKey.currentContext;

  // Navigation methods
  Future<T?> pushNamed<T extends Object?>(
    String routeName, {
    Object? arguments,
  }) async {
    AppLogger.info('Navigating to: $routeName');
    return navigator?.pushNamed<T>(routeName, arguments: arguments);
  }

  Future<T?> pushReplacementNamed<T extends Object?, TO extends Object?>(
    String routeName, {
    Object? arguments,
    TO? result,
  }) async {
    AppLogger.info('Replacing route with: $routeName');
    return navigator?.pushReplacementNamed<T, TO>(
      routeName,
      arguments: arguments,
      result: result,
    );
  }

  Future<T?> pushNamedAndRemoveUntil<T extends Object?>(
    String newRouteName,
    bool Function(Route<dynamic>) predicate, {
    Object? arguments,
  }) async {
    AppLogger.info('Pushing and removing until: $newRouteName');
    return navigator?.pushNamedAndRemoveUntil<T>(
      newRouteName,
      predicate,
      arguments: arguments,
    );
  }

  void pop<T extends Object?>([T? result]) {
    AppLogger.info('Popping current route');
    navigator?.pop<T>(result);
  }

  void popUntil(bool Function(Route<dynamic>) predicate) {
    AppLogger.info('Popping until predicate is met');
    navigator?.popUntil(predicate);
  }

  bool canPop() {
    return navigator?.canPop() ?? false;
  }

  // Show dialogs
  Future<T?> showDialogWithResult<T>({
    required Widget Function(BuildContext) builder,
    bool barrierDismissible = true,
  }) async {
    if (context == null) return null;
    
    return showDialog<T>(
      context: context!,
      barrierDismissible: barrierDismissible,
      builder: builder,
    );
  }

  // Show bottom sheets
  Future<T?> showBottomSheetWithResult<T>({
    required Widget Function(BuildContext) builder,
    bool isScrollControlled = false,
  }) async {
    if (context == null) return null;
    
    return showModalBottomSheet<T>(
      context: context!,
      isScrollControlled: isScrollControlled,
      builder: builder,
    );
  }

  // Show snackbars
  void showSnackBar({
    required String message,
    Duration duration = const Duration(seconds: 4),
    SnackBarAction? action,
    Color? backgroundColor,
  }) {
    if (context == null) return;
    
    ScaffoldMessenger.of(context!).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: duration,
        action: action,
        backgroundColor: backgroundColor,
      ),
    );
  }

  void hideCurrentSnackBar() {
    if (context == null) return;
    ScaffoldMessenger.of(context!).hideCurrentSnackBar();
  }

  // Route information
  String? get currentRouteName {
    return ModalRoute.of(context!)?.settings.name;
  }

  Map<String, dynamic>? get currentRouteArguments {
    return ModalRoute.of(context!)?.settings.arguments as Map<String, dynamic>?;
  }
}

// Route names constants
class Routes {
  static const String welcome = '/welcome';
  static const String signIn = '/sign-in';
  static const String signUp = '/sign-up';
  static const String home = '/home';
  static const String ideaDetail = '/idea-detail';
  static const String recording = '/recording';
  static const String categories = '/categories';
  static const String profile = '/profile';
  static const String settings = '/settings';
}