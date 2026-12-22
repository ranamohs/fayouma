import 'package:fayouma/core/widgets/travel_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:fayouma/l10n/app_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:fayouma/core/navigation/navigation.dart';
import 'package:fayouma/core/resources/app_colors.dart';
import 'package:fayouma/core/resources/images.dart';

class SelectRoleView extends StatelessWidget {
  const SelectRoleView({super.key});

  @override
  Widget build(BuildContext context) {
    return TravelScaffold(
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            SizedBox(
              height: 500.h,
              width: double.infinity,
              child: SvgPicture.asset(
                AppImages.svgs.selectRole,
                fit: BoxFit.cover,
              ),
            ),

            Text(
              AppLocalizations.of(context)!.select_role,
              style: TextStyle(
                fontSize: 26.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.primaryColor,
              ),
            ),

            SizedBox(height: 24.h),

            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: Column(
                children: [
                  _buildRoleButton(
                    context,
                    title: AppLocalizations.of(context)!.driver,
                    color: AppColors.primaryColor,
                    onTap: () {
                      NavigationHelper.navigateTo(
                        AppRoute.SIGN_UP,
                        arguments: 'driver',
                      );
                    },
                  ),

                  SizedBox(height: 14.h),

                  _buildRoleButton(
                    context,
                    title: AppLocalizations.of(context)!.client,
                    color: AppColors.lightBlueColor,
                    onTap: () {
                      NavigationHelper.navigateTo(
                        AppRoute.SIGN_UP,
                        arguments: 'user',
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoleButton(
      BuildContext context, {
        required String title,
        required Color color,
        required VoidCallback onTap,
      }) {
    return Container(
      width: double.infinity,
      height: 58.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.3),
            blurRadius: 15,
            spreadRadius: 1,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),
          elevation: 0,
        ),
        child: Text(
          title,
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}