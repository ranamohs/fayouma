import 'package:flutter/material.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:fayouma/l10n/app_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fayouma/core/resources/app_styles.dart';

import '../../../../core/resources/app_colors.dart';


class TripTypeTabs extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onTabSelected;
  const TripTypeTabs({super.key, required this.selectedIndex, required this.onTabSelected});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildTab(context, AppLocalizations.of(context)!.today, isSelected: selectedIndex == 0, index: 0),
          _buildTab(context, AppLocalizations.of(context)!.tomorrow, isSelected: selectedIndex == 1, index: 1),
          _buildTab(context, AppLocalizations.of(context)!.other, isSelected: selectedIndex == 2, index: 2, icon: IconsaxPlusLinear.calendar_2),
        ],
      ),
    );
  }

  Widget _buildTab(BuildContext context, String title, {bool isSelected = false, required int index, IconData? icon}) {
    return GestureDetector(
      onTap: () => onTabSelected(index),
      child: Container(
        width: 105.w,
        padding: EdgeInsets.symmetric(vertical: 10.h),
        decoration: BoxDecoration(
          color: isSelected ?  Color(0xFFE7EDFF) : AppColors.babyBlue,
          borderRadius: BorderRadius.circular(10.r),
          border: isSelected ? Border.all(color: Colors.blue[300]!, width: 1) : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 16.sp, color: Colors.black54),
              SizedBox(width: 4.w),
            ],
            Text(
              title,
              style: AppStyles.styleRegular10(context).copyWith(
                color: isSelected ? Colors.black : Colors.black54,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
