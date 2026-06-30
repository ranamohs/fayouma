import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fayouma/l10n/app_localizations.dart';

class SuccessDialog extends StatelessWidget {
  final String title;
  final Widget content;
  final VoidCallback? onClose;

  const SuccessDialog({
    super.key,
    required this.title,
    required this.content,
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
                color: Colors.green,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.check, color: Colors.white, size: 40.sp),
            ),
            SizedBox(height: 24.h),
            content,
            SizedBox(height: 24.h),
          ],
        ),
      ),
    );
  }

  static Future<void> show(
      BuildContext context, {
        required String title,
        required Widget content,
        VoidCallback? onClose,
        Duration? autoDismissDuration,
      }) {
    final Future<void> dialogFuture = showDialog(
      context: context,
      builder: (context) => SuccessDialog(
        title: title,
        content: content,
        onClose: onClose,
      ),
    );

    bool isDismissed = false;

    if (autoDismissDuration != null) {
      Future.delayed(autoDismissDuration, () {
        if (context.mounted && !isDismissed) {
          Navigator.of(context, rootNavigator: true).pop();
          onClose?.call();
        }
      });
    }

    return dialogFuture.then((_) => isDismissed = true);
  }

  static Future<void> showPasswordResetSuccess(
      BuildContext context, {
        required VoidCallback onClose,
      }) {
    final language = AppLocalizations.of(context)!;
    return show(
      context,
      title: language.successful,
      content: RichText(
        textAlign: TextAlign.center,
        text: TextSpan(
          style: TextStyle(fontSize: 14.sp, color: Colors.grey),
          children: [
            TextSpan(text: language.password_reset_success_desc1),
            TextSpan(
              text: language.password_reset_success_desc2,
              style: TextStyle(color: Colors.blue[300]),
            ),
            TextSpan(text: language.password_reset_success_desc3),
            TextSpan(
              text: language.password_reset_success_desc4,
              style: TextStyle(color: Colors.blue[300]),
            ),
          ],
        ),
      ),
      onClose: onClose,
    );
  }
}
