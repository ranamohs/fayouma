
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fayouma/core/resources/app_colors.dart';
import 'package:fayouma/core/resources/app_styles.dart';

import '../../../../l10n/app_localizations.dart';

class TripTypeSelector extends StatelessWidget {
  final String selectedType;
  final Function(String) onSelected;

  const TripTypeSelector({
    super.key,
    required this.selectedType,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final language = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          language.trip_type,
          style: AppStyles.styleSemiBold16(context).copyWith(color: AppColors.primaryColor),
        ),
        SizedBox(height: 12.h),
        Row(
          children: [
            _buildTypeCard(context, 'booking', language),
            SizedBox(width: 12.w),
            _buildTypeCard(context, 'VIP', language, isDisabled: true),
            SizedBox(width: 12.w),
            _buildTypeCard(context, 'internal', language, isDisabled: true),
          ],
        ),
      ],
    );
  }

  Widget _buildTypeCard(BuildContext context, String type, AppLocalizations language, {bool isDisabled = false}) {
    final isSelected = selectedType == type;
    return Expanded(
      child: GestureDetector(
        onTap: isDisabled ? null : () => onSelected(type),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 12.h),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primaryColor : Colors.white,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(
              color: isSelected ? AppColors.primaryColor : Colors.grey.shade200,
              width: 1.5,
            ),
            boxShadow: [
              if (isSelected)
                BoxShadow(
                  color: AppColors.primaryColor.withOpacity(0.2),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
            ],
          ),
          child: Center(
            child: Text(
              type.toUpperCase(),
              style: AppStyles.styleBold13(context).copyWith(
                color: isDisabled
                    ? Colors.grey.shade400
                    : (isSelected ? Colors.white : AppColors.primaryColor),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
