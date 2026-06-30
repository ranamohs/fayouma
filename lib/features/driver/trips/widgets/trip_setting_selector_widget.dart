
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:fayouma/core/resources/app_colors.dart';
import 'package:fayouma/core/resources/app_styles.dart';
import 'package:fayouma/features/driver/trips/data/trip_setting_model.dart';

import '../../../../l10n/app_localizations.dart';

class TripSettingSelector extends StatelessWidget {
  final List<TripSettingModel> settings;
  final TripSettingModel? selectedSetting;
  final Function(TripSettingModel) onSelected;

  const TripSettingSelector({
    super.key,
    required this.settings,
    required this.selectedSetting,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final language = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          language.setting_trip,
          style: AppStyles.styleSemiBold16(context).copyWith(color: AppColors.primaryColor),
        ),
        SizedBox(height: 12.h),
        SizedBox(
          height: 100.h,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: settings.length,
            separatorBuilder: (context, index) => SizedBox(width: 12.w),
            itemBuilder: (context, index) {
              final setting = settings[index];
              final isSelected = selectedSetting?.id == setting.id;
              return GestureDetector(
                onTap: () => onSelected(setting),
                child: Container(
                  width: 160.w,
                  padding: EdgeInsets.all(12.w),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.primaryColor : Colors.white,
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(
                      color: isSelected ? AppColors.primaryColor : Colors.grey.shade200,
                      width: 1.5,
                    ),
                    boxShadow: [
                      if (!isSelected)
                        BoxShadow(
                          color: Colors.black.withOpacity(0.03),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${setting.startPoint} → ${setting.endPoint}',
                        style: AppStyles.styleBold13(context).copyWith(
                          color: isSelected ? Colors.white : AppColors.primaryColor,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${setting.price} ${language.egp}',
                            style: AppStyles.styleBold16(context).copyWith(
                              color: isSelected ? AppColors.secondaryColor : AppColors.primaryColor,
                            ),
                          ),
                          Icon(
                            isSelected ? IconsaxPlusBold.tick_circle : IconsaxPlusLinear.add_circle,
                            color: isSelected ? AppColors.secondaryColor : Colors.grey.shade400,
                            size: 20.w,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
