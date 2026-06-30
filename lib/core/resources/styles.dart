import 'package:fayouma/core/navigation/navigation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AppStyles {
  static final _context = NavigationHelper.navigatorKey.currentContext!;
  static BoxDecoration buildBoxDecoration() {
    return BoxDecoration(
      color: Theme.of(_context).colorScheme.onSecondary,
      borderRadius: BorderRadius.circular(13.r),
    );
  }
}
