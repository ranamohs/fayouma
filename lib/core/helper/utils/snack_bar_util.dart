import 'package:fayouma/core/navigation/navigation.dart';
import 'package:flutter/material.dart';

class SnackBarUtil {
  static void show(String message,
      {Duration duration = const Duration(seconds: 3)}) {
    final context = NavigationHelper.navigatorKey.currentContext;

    if (context != null) {
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          duration: duration,
        ),
      );
    }
  }
}
