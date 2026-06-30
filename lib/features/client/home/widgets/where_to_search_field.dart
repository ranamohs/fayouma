import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:fayouma/core/resources/app_styles.dart';
import 'package:fayouma/l10n/app_localizations.dart';

class WhereToSearchField extends StatelessWidget {
  final VoidCallback? onTap;
  const WhereToSearchField({super.key, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(IconsaxPlusLinear.location, color: Colors.black, size: 24.sp),
            SizedBox(width: 12.w),
            Text(
              AppLocalizations.of(context)!.where_to_go,
              style: AppStyles.styleMedium14(context).copyWith(color: Colors.grey),
            ),
            const Spacer(),
            Icon(IconsaxPlusLinear.search_normal_1, color: Colors.black, size: 24.sp),
          ],
        ),
      ),
    );
  }
}
