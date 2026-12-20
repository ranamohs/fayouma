import '../views/directory_map.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fayouma/core/resources/app_styles.dart';
import 'package:fayouma/core/resources/app_colors.dart';

class HomeSearchBar extends StatelessWidget {
  const HomeSearchBar({super.key});

  @override
  Widget build(BuildContext context) {

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      child: Container(
        height: 50.h,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.9),
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: TextField(textInputAction:TextInputAction.search,onSubmitted:(v)=>browse(context,v),
          textAlignVertical: TextAlignVertical.center,
          decoration: InputDecoration(
            hintText: Localizations.localeOf(context).languageCode=="ar"?"ابحث باسم المكان أو المنطقة":"Search attractions, tours, lakes...",
            hintStyle: AppStyles.styleRegular12(context).copyWith(
              color: Colors.grey[400],
              fontSize: 12.sp,
            ),
            prefixIcon: Icon(
              Icons.search,
              color: AppColors.secondaryColor,
              size: 22.sp,
            ),

            border: InputBorder.none,
            contentPadding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 16.w),
          ),
        ),
      ),
    );
  }
}
