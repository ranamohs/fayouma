import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:fayouma/app/bloc/app_bloc.dart';
import 'package:fayouma/core/navigation/navigation.dart';
import 'package:fayouma/core/resources/app_colors.dart';
import 'package:fayouma/core/resources/app_styles.dart';

import '../../../core/resources/images.dart';
import '../../../l10n/app_localizations.dart';

class AppSettingsView extends StatefulWidget {
  const AppSettingsView({super.key});

  @override
  State<AppSettingsView> createState() => _AppSettingsViewState();
}

class _AppSettingsViewState extends State<AppSettingsView> {
  bool _notificationsEnabled = true;

  @override
  Widget build(BuildContext context) {
    final language = AppLocalizations.of(context)!;
    final isAr = Localizations.localeOf(context).languageCode == 'ar';

    return Container(
      decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage(AppImages.pngs.homeBg),
          fit: BoxFit.cover,
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: AppColors.primaryColor,
          title: Text(
            language.settings,
            style: AppStyles.styleBold20(context).copyWith(
              color: AppColors.white,
              fontSize: 18.sp,
            ),
          ),
          centerTitle: false,
          actions: [
            Icon(IconsaxPlusLinear.setting_2, color: Colors.white.withOpacity(0.8)),
            SizedBox(width: 20.w),
          ],
        ),
        body: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionHeader(isAr ? "تفضيلات التطبيق" : "APP PREFERENCES"),
                SizedBox(height: 10.h),
                _buildGroupedCard([
                  _buildSettingsTile(
                    context,
                    icon: IconsaxPlusLinear.global,
                    iconBgColor: AppColors.secondaryColor.withOpacity(0.12),
                    iconColor: AppColors.secondaryColor,
                    title: language.change_language,
                    trailing: Container(
                      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                      decoration: BoxDecoration(
                        color: AppColors.primaryColor.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Text(
                        isAr ? "العربية 🇸🇦" : "English 🇬🇧",
                        style: AppStyles.styleBold14(context).copyWith(
                          color: AppColors.primaryColor,
                          fontSize: 11.sp,
                        ),
                      ),
                    ),
                    onTap: () {
                      final currentLocale = context.read<AppBloc>().state.locale;
                      final newLocale = currentLocale.languageCode == 'ar'
                          ? const Locale('en')
                          : const Locale('ar');
                      context.read<AppBloc>().add(LocalizationChanged(newLocale));
                    },
                  ),
                  _buildDivider(),
                  _buildSettingsTile(
                    context,
                    icon: IconsaxPlusLinear.notification,
                    iconBgColor: Colors.blue.withOpacity(0.12),
                    iconColor: Colors.blue,
                    title: isAr ? "الإشعارات الفورية" : "Push Notifications",
                    trailing: SizedBox(
                      height: 24.h,
                      child: Switch(
                        value: _notificationsEnabled,
                        activeColor: AppColors.secondaryColor,
                        activeTrackColor: AppColors.secondaryColor.withOpacity(0.35),
                        inactiveThumbColor: Colors.grey.shade400,
                        inactiveTrackColor: Colors.grey.shade200,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        onChanged: (value) {
                          setState(() {
                            _notificationsEnabled = value;
                          });
                        },
                      ),
                    ),
                    onTap: () {
                      setState(() {
                        _notificationsEnabled = !_notificationsEnabled;
                      });
                    },
                  ),
                ]),

                SizedBox(height: 24.h),

                // Section: Legal & Information
                _buildSectionHeader(isAr ? "معلومات وقوانين" : "LEGAL & INFORMATION"),
                SizedBox(height: 10.h),
                _buildGroupedCard([
                  _buildSettingsTile(
                    context,
                    icon: IconsaxPlusLinear.shield_tick,
                    iconBgColor: Colors.green.withOpacity(0.12),
                    iconColor: Colors.green,
                    title: language.privacy_policy,
                    onTap: () => NavigationHelper.navigateTo(
                      AppRoute.DEFAULT_PAGE,
                      arguments: {
                        'pageName': 'privacy-policy',
                        'title': language.privacy_policy,
                      },
                    ),
                  ),
                  _buildDivider(),
                  _buildSettingsTile(
                    context,
                    icon: IconsaxPlusLinear.info_circle,
                    iconBgColor: Colors.orange.withOpacity(0.12),
                    iconColor: Colors.orange,
                    title: language.about_us,
                    onTap: () => NavigationHelper.navigateTo(
                      AppRoute.DEFAULT_PAGE,
                      arguments: {
                        'pageName': 'about-us',
                        'title': language.about_us,
                      },
                    ),
                  ),
                  _buildDivider(),
                  _buildSettingsTile(
                    context,
                    icon: IconsaxPlusLinear.document_text_1,
                    iconBgColor: Colors.purple.withOpacity(0.12),
                    iconColor: Colors.purple,
                    title: language.terms_and_conditions,
                    onTap: () => NavigationHelper.navigateTo(
                      AppRoute.DEFAULT_PAGE,
                      arguments: {
                        'pageName': 'terms-and-conditions',
                        'title': language.terms_and_conditions,
                      },
                    ),
                  ),
                ]),


              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.w),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14.sp,
          fontWeight: FontWeight.bold,
          color: AppColors.primaryColor.withOpacity(0.7),
          letterSpacing: 1.0,


        ),
      ),
    );
  }

  Widget _buildGroupedCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16.r),
        child: Column(
          children: children,
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Divider(
      height: 1,
      thickness: 1,
      color: Colors.grey.shade100,
      indent: 52.w,
    );
  }

  Widget _buildSettingsTile(
      BuildContext context, {
        required IconData icon,
        required Color iconBgColor,
        required Color iconColor,
        required String title,
        Widget? trailing,
        required VoidCallback onTap,
      }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(8.r),
                decoration: BoxDecoration(
                  color: iconBgColor,
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Icon(
                  icon,
                  color: iconColor,
                  size: 20.r,
                ),
              ),
              SizedBox(width: 14.w),
              Expanded(
                child: Text(
                  title,
                  style: AppStyles.styleMedium16(context).copyWith(
                    color: AppColors.offBlackColor,
                    fontSize: 13.5.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              trailing ??
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 14.r,
                    color: Colors.grey.shade400,
                  ),
            ],
          ),
        ),
      ),
    );
  }
}
