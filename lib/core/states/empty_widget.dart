import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:fayouma/core/resources/app_styles.dart';
import 'package:fayouma/core/resources/images.dart';
import 'package:fayouma/l10n/app_localizations.dart';

class EmptyWidget extends StatelessWidget {
  final String? image;
  final String? title;
  final String? subtitle;

  const EmptyWidget({
    super.key,
    this.image,
    this.title,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final language = AppLocalizations.of(context)!;
    return Padding(
      padding: EdgeInsets.all(24.w),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SvgPicture.asset(
            image ?? AppImages.svgs.emptyTrips,
            height: 200.h,
          ),
          SizedBox(height: 24.h),
          Text(
            title ?? language.create_trips,
            style: AppStyles.styleMedium12(context).copyWith(color: Colors.black),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 6.h),
          Text(
            subtitle ?? language.location_service_desc,
            style: AppStyles.styleRegular10(context).copyWith(color: Colors.grey),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
