import 'package:flutter/foundation.dart';

/// App configuration. Environment can be switched via --dart-define later.
/// TODO: Read kDebugMode or ENV from --dart-define (e.g. --dart-define=ENV=prod).
class AppConfig {
  AppConfig._();

  static bool get isDebug => kDebugMode;

  static const String appName = 'Merckz Print System';

  /// "DEV" or "PROD". TODO: Set from --dart-define ENV=prod in release builds.
  static String get environmentName => isDebug ? 'DEV' : 'PROD';
}
