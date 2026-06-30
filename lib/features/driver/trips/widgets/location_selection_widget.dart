
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:fayouma/core/resources/app_colors.dart';
import 'package:fayouma/core/widgets/custom_text_field.dart';
import '../../../../l10n/app_localizations.dart';

class LocationSelectionWidget extends StatelessWidget {
  final TextEditingController fromController;
  final TextEditingController toController;
  final VoidCallback onPickFrom;
  final VoidCallback onPickTo;
  final Function(String) onFromChanged;
  final Function(String) onToChanged;

  const LocationSelectionWidget({
    super.key,
    required this.fromController,
    required this.toController,
    required this.onPickFrom,
    required this.onPickTo,
    required this.onFromChanged,
    required this.onToChanged,
  });

  @override
  Widget build(BuildContext context) {
    final language = AppLocalizations.of(context)!;
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          Column(
            children: [
              CustomTextField(
                controller: fromController,
                hintText: language.enter_pickup_location,
                onChanged: onFromChanged,
                prefixIcon: Icon(IconsaxPlusBold.location, color: AppColors.primaryColor, size: 20.w),
                suffixIcon: IconButton(
                  icon: Icon(IconsaxPlusLinear.map_1, color: AppColors.primaryColor, size: 20.w),
                  onPressed: onPickFrom,
                ),
                borderRadius: 12.r,
                borderColor: Colors.grey.shade200,
              ),
              SizedBox(height: 12.h),
              CustomTextField(
                controller: toController,
                hintText: language.enter_destination,
                onChanged: onToChanged,
                prefixIcon: Icon(IconsaxPlusBold.location, color: AppColors.secondaryColor, size: 20.w),
                suffixIcon: IconButton(
                  icon: Icon(IconsaxPlusLinear.map_1, color: AppColors.primaryColor, size: 20.w),
                  onPressed: onPickTo,
                ),
                borderRadius: 12.r,
                borderColor: Colors.grey.shade200,
              ),
            ],
          ),
          Positioned(
            left: 26.w,
            top: 45.h,
            bottom: 45.h,
            child: Container(
              width: 2.w,
              color: Colors.grey.shade200,
            ),
          ),
        ],
      ),
    );
  }
}
