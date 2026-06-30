import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import '../../navigation/navigation.dart';

class BottomSheetUtil {
  static void showFullScreen(Widget content, String title) {
    final context = NavigationHelper.navigatorKey.currentContext;

    if (context != null) {
      // Check if there's an existing bottom sheet and close it if necessary
      Navigator.of(context).popUntil((route) => route.isFirst);

      showModalBottomSheet(
        context: context,
        useSafeArea: true,
        isScrollControlled: true,
        builder: (BuildContext context) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    IconButton(
                      onPressed: () => NavigationHelper.goBack(),
                      icon: const Icon(IconsaxPlusLinear.arrow_left),
                    ),
                  ],
                ),
                SizedBox(height: 16.h),
                Expanded(child: content),
              ],
            ),
          );
        },
      );
    }
  }

  static void show(Widget content, String title) {
    final context = NavigationHelper.navigatorKey.currentContext;

    if (context != null) {
      // Check if there's an existing bottom sheet and close it if necessary
      Navigator.of(context).popUntil((route) => route.isFirst);

      showModalBottomSheet(
        context: context,
        useSafeArea: true,
        builder: (BuildContext context) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                SizedBox(height: 16.h),
                Expanded(child: content),
              ],
            ),
          );
        },
      );
    }
  }
}
