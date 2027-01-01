/// Central place for app metadata. Keep in sync with `version:` in pubspec.yaml.
class AppInfo {
  AppInfo._();

  static const String name = 'ACLEDA Mobile';
  static const String version = '1.1.0';
  static const int buildNumber = 2;

  static String get fullVersion => 'Version $version ($buildNumber)';
}
