/// App version for Profile footer. TODO: Use package_info_plus for real versionName/versionCode.
class VersionHelper {
  VersionHelper._();

  /// Version string shown in UI (e.g. "1.0.0 (1)").
  static String get versionLabel => _versionName;
  static const String _versionName = '1.0.0+1';
}
