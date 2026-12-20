class Config {
  /// to store the environment variable u have to
  /// run this command line `flutter run --dart-define=SOME_VAR=SOME_VALUE`
  /// in our case here the [SOME_VAR] will equal [BASE_URL]
  /// just like that and replace the [SOME_VALUE] with the real value
  // static const String BASE_URL = String.fromEnvironment('BASE_URL');
  static const String BASE_URL = String.fromEnvironment('BASE_URL',
      defaultValue: 'https://fayoum.codeenginners.online/api');
  static const String APP_VERSION = '1.0.0';
  static const String APP_NAME = 'fayouma';
}

