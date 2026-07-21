import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:fayouma/app/bloc/app_bloc.dart';
import 'package:fayouma/core/navigation/navigation.dart';
import 'package:fayouma/core/resources/app_colors.dart';
import 'package:fayouma/core/resources/app_styles.dart';

import '../../../l10n/app_localizations.dart';

class AppSettingsView extends StatelessWidget {
  const AppSettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    final language = AppLocalizations.of(context)!;
    final isAr = Localizations.localeOf(context).languageCode == 'ar';

    return Scaffold(
      backgroundColor: AppColors.scaffold,
      appBar: AppBar(
        backgroundColor: AppColors.primaryColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
          onPressed: () => NavigationHelper.goBack(),
        ),
        title: Text(
          language.settings,
          style: AppStyles.styleBold20(context).copyWith(color: AppColors.white),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(IconsaxPlusLinear.setting_2, color: Colors.white),
            onPressed: () {},
          ),
          SizedBox(width: 10.w),
        ],
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
        child: Column(
          children: [
            // _buildSettingsItem(
            //   context,
            //   icon: IconsaxPlusLinear.global,
            //   title: language.change_language,
            //   onTap: () {
            //     final currentLocale = context.read<AppBloc>().state.locale;
            //     final newLocale = currentLocale.languageCode == 'ar'
            //         ? const Locale('en')
            //         : const Locale('ar');
            //     context.read<AppBloc>().add(LocalizationChanged(newLocale));
            //   },
            //   isAr: isAr,
            // ),
            _buildSettingsItem(
              context,
              icon: IconsaxPlusLinear.shield_tick,
              title: language.privacy_policy,
              onTap: () => NavigationHelper.navigateTo(
                AppRoute.DEFAULT_PAGE,
                arguments: {
                  'pageName': 'privacy-policy',
                  'title': language.privacy_policy,
                },
              ),
            ),
            _buildSettingsItem(
              context,
              icon: IconsaxPlusLinear.info_circle,
              title: language.about_us,
              onTap: () => NavigationHelper.navigateTo(
                AppRoute.DEFAULT_PAGE,
                arguments: {
                  'pageName': 'about-us',
                  'title': language.about_us,
                },
              ),

            ),
            _buildSettingsItem(
              context,
              icon: IconsaxPlusLinear.document_text_1,
              title: language.terms_and_conditions,
              onTap: () => NavigationHelper.navigateTo(
                AppRoute.DEFAULT_PAGE,
                arguments: {
                  'pageName': 'terms-and-conditions',
                  'title': language.terms_and_conditions,
                },
              ),

            ),

            _buildSettingsItem(
              context,
             icon:  IconsaxPlusLinear.global,
              title: language.change_language,
              onTap: () {
                final currentLocale = context.read<AppBloc>().state.locale;
                final newLocale = currentLocale.languageCode == 'ar'
                    ? const Locale('en')
                    : const Locale('ar');
                context.read<AppBloc>().add(LocalizationChanged(newLocale));


              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsItem(
      BuildContext context, {
        required IconData icon,
        required String title,
        required VoidCallback onTap,
      }) {
    return Padding(
      padding: EdgeInsets.only(bottom: 16.h),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.r),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 8.h),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(10.r),
                decoration: BoxDecoration(
                  color: AppColors.offWhiteColor,
                  borderRadius: BorderRadius.circular(12.r),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 5,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Icon(
                  icon,
                  color: AppColors.primaryColor,
                  size: 24.r,
                ),
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: Text(
                  title,
                  style: AppStyles.styleMedium16(context).copyWith(
                    color: AppColors.offBlackColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                size: 16.r,
                color: Colors.grey.shade400,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
