import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fayouma/l10n/app_localizations.dart';

import '../resources/app_styles.dart';

class ErrorDialog extends StatelessWidget {
  final String title;
  final String message;
  final VoidCallback? onClose;

  const ErrorDialog({
    super.key,
    required this.title,
    required this.message,
    this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      child: Padding(
        padding: EdgeInsets.all(24.r),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                  onClose?.call();
                },
                child: const Icon(Icons.close, color: Colors.grey),
              ),
            ),
            Text(
              title,
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 24.h),
            Container(
              padding: EdgeInsets.all(16.r),
              decoration: const BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.close, color: Colors.white, size: 40.sp),
            ),
            SizedBox(height: 24.h),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppStyles.styleMedium14(context).copyWith(color: Colors.black) ,
            ),
            SizedBox(height: 24.h),
          ],
        ),
      ),
    );
  }

  static Future<void> show(
      BuildContext context, {
        String? title,
        required String message,
        VoidCallback? onClose,
      }) {
    final language = AppLocalizations.of(context)!;
    return showDialog(
      context: context,
      builder: (context) => ErrorDialog(
        title: title ?? language.error,
        message: message,
        onClose: onClose,
      ),
    );
  }
}
