
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:fayouma/core/navigation/navigation.dart';
import 'package:fayouma/core/resources/app_colors.dart';
import 'package:fayouma/core/resources/app_styles.dart';
import 'package:fayouma/features/driver/trips/data/trip_setting_model.dart';
import 'package:fayouma/l10n/app_localizations.dart';


class TripSettingGridCard extends StatelessWidget {
  final TripSettingModel trip;
  const TripSettingGridCard({super.key, required this.trip});

  @override
  Widget build(BuildContext context) {
    final language = AppLocalizations.of(context)!;
    return GestureDetector(
      onTap: () {
        NavigationHelper.navigateTo(
          AppRoute.CLIENT_TRIP_SETTINGS_DETAILS,
          arguments: {
            'settingId': trip.id,
            'title': '${trip.startPoint} → ${trip.endPoint}',
          },
        );
      },
      child: Container(
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: Colors.grey.withOpacity(0.1)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(8.w),
                  decoration: BoxDecoration(
                    color: AppColors.primaryColor.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    IconsaxPlusBold.routing_2,
                    color: AppColors.primaryColor,
                    size: 20.w,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: AppColors.secondaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Text(
                    '${trip.price} ${language.egp}',
                    style: AppStyles.styleSemiBold12(context).copyWith(
                      color: AppColors.secondaryColor,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            Row(
              children: [
                Icon(IconsaxPlusLinear.location, color: AppColors.primaryColor, size: 14.w),
                SizedBox(width: 4.w),
                Expanded(
                  child: Text(
                    trip.startPoint,
                    style: AppStyles.styleSemiBold12(context).copyWith(color: Colors.black),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
              child: Container(
                height: 12.h,
                width: 1.w,
                color: Colors.grey.shade300,
              ),
            ),
            Row(
              children: [
                Icon(IconsaxPlusLinear.location, color: Colors.red, size: 14.w),
                SizedBox(width: 4.w),
                Expanded(
                  child: Text(
                    trip.endPoint,
                    style: AppStyles.styleSemiBold12(context).copyWith(color: Colors.black),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
