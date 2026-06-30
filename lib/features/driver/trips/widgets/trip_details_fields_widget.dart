
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:fayouma/core/resources/app_colors.dart';
import 'package:fayouma/core/resources/app_styles.dart';
import 'package:fayouma/core/widgets/custom_text_field.dart';

import '../../../../l10n/app_localizations.dart';

class TripDetailsFields extends StatelessWidget {
  final TextEditingController dateController;
  final TextEditingController seatsController;
  final VoidCallback onPickDate;
  final bool isToday;
  final Function(bool?) onTodayChanged;

  const TripDetailsFields({
    super.key,
    required this.dateController,
    required this.seatsController,
    required this.onPickDate,
    required this.isToday,
    required this.onTodayChanged,
  });

  @override
  Widget build(BuildContext context) {
    final language = AppLocalizations.of(context)!;
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(language.date, style: AppStyles.styleSemiBold14(context)),
                  SizedBox(height: 8.h),
                  CustomTextField(
                    controller: dateController,
                    hintText: 'YYYY-MM-DD HH:MM',
                    readOnly: true,
                    onTap: onPickDate,
                    prefixIcon: Icon(IconsaxPlusLinear.calendar, color: AppColors.primaryColor, size: 20.w),
                    borderRadius: 12.r,
                  ),
                ],
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(language.seats, style: AppStyles.styleSemiBold14(context)),
                  SizedBox(height: 8.h),
                  CustomTextField(
                    controller: seatsController,
                    hintText: '1',
                    keyboardType: TextInputType.number,
                    prefixIcon: Icon(IconsaxPlusLinear.user, color: AppColors.primaryColor, size: 20.w),
                    borderRadius: 12.r,
                  ),
                ],
              ),
            ),
          ],
        ),
        SizedBox(height: 8.h),
        GestureDetector(
          onTap: () => onTodayChanged(!isToday),
          child: Row(
            children: [
              Checkbox(
                value: isToday,
                onChanged: onTodayChanged,
                activeColor: AppColors.primaryColor,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4.r)),
              ),
              Text(language.today_question, style: AppStyles.styleMedium14(context).copyWith(color: Colors.black87)),
            ],
          ),
        ),
      ],
    );
  }
}
