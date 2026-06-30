import 'package:flutter/material.dart';
import 'package:talker_flutter/talker_flutter.dart';

class MyTalker {
  MyTalker._privateConstructor();

  static final MyTalker instance = MyTalker._privateConstructor();

  // Talker instance
  Talker? _talker;

  // Initialization method
  void init() {
    _talker ??= TalkerFlutter.init();
    _talker!.info("Talker initialized Successfully");
  }

  // Get Talker instance
  Talker get talker {
    _talker ??= TalkerFlutter.init();
    return _talker!;
  }

  // Convenience methods for logging
  void info(String message) => talker.info(message);
  void debug(String message) => talker.debug(message);
  void warning(String message) => talker.warning(message);
  void error(String message, {Object? error, StackTrace? stackTrace}) =>
      talker.error(message, error, stackTrace);
  void critical(String message) => talker.critical(message);

  // Custom method to get TalkerScreen widget
  Widget getTalkerScreen() {
    return TalkerScreen(talker: talker);
  }

  // Method to handle exceptions and errors
  void handleException(Exception exception, [StackTrace? stackTrace]) {
    talker.handle(exception, stackTrace, 'Exception occurred:');
  }
}
