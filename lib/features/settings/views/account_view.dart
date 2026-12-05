import 'package:cached_network_image/cached_network_image.dart';
import 'package:fayouma/core/caching/caching.dart';
import 'package:fayouma/core/firebase/firebase.dart';
import 'package:fayouma/core/manager/di/di_manager.dart';
import 'package:fayouma/core/navigation/navigation.dart';
import 'package:fayouma/features/registration/cubit/auth_cubit.dart';
import 'package:fayouma/features/settings/widgets/settings_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:fayouma/core/resources/app_colors.dart';
import 'package:fayouma/core/resources/app_styles.dart';

import '../../../core/resources/images.dart';
import '../../../l10n/app_localizations.dart';

class AccountView extends StatefulWidget {
  const AccountView({super.key});

  @override
  State<AccountView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<AccountView> with RouteAware {
  final bool isLogin = Caching.instance!.readBoolean(CachingKey.IS_LOGIN);
  String? userType;
  String? userName;
  String? email;
  String? userImage;

  @override
  void initState() {
    super.initState();
    init();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final modalRoute = ModalRoute.of(context);
    if (modalRoute is ModalRoute<void>) {
      NavigationHelper.routeObserver.subscribe(this, modalRoute);
    }
  }

  @override
  void dispose() {
    NavigationHelper.routeObserver.unsubscribe(this);
    super.dispose();
  }

  @override
  void didPopNext() {
    init();
  }

  init() async {
    userName = await Caching.instance!.readSecret(CachingKey.USERNAME);
    email = await Caching.instance!.readSecret(CachingKey.EMAIL);
    userImage = await Caching.instance!.readSecret(CachingKey.AVATAR);
    userType = Caching.instance!.readString(CachingKey.USER_TYPE);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final language = AppLocalizations.of(context)!;
    final isAr = Localizations.localeOf(context).languageCode == 'ar';

    return BlocProvider(
      create: (context) =>
          AuthCubit(getIt.get<IFirebaseAuth>(), getIt.get<IFirebaseStore>()),
      child: Builder(builder: (context) {
        return Container(
          decoration: BoxDecoration(
            image: DecorationImage(
              image: AssetImage(AppImages.pngs.homeBg),
              fit: BoxFit.cover,
            ),
          ),
          child: Scaffold(
            backgroundColor:Colors.transparent,
            appBar: AppBar(
              backgroundColor: AppColors.primaryColor,
              elevation: 0,
              title: Text(
                language.profile,
                style: AppStyles.styleBold16(context).copyWith(color: Colors.white),
              ),
              centerTitle: true,
            ),
            body: RefreshIndicator(
              color: AppColors.secondaryColor,
              onRefresh: () async {
                await init();
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.h),
                  child: Column(
                    children: [
                      // Simple & Minimalist Profile Header
                      _buildMinimalHeader(context, language),
                      SizedBox(height: 30.h),

                      if (isLogin) ...[
                        // Grouped Settings List
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16.r),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.02),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(16.r),
                            child: Column(
                              children: [
                                SettingsTile(
                                  icon: IconsaxPlusLinear.edit,
                                  iconBgColor: AppColors.primaryColor.withOpacity(0.08),
                                  iconColor: AppColors.primaryColor,
                                  title: language.edit_profile,
                                  subtitle: language.edit_profile_subtitle,
                                  onTap: () async {
                                    await NavigationHelper.navigateTo(AppRoute.EDIT_PROFILE);
                                    init();
                                  },
                                ),
                                _buildDivider(),
                                SettingsTile(
                                  icon: IconsaxPlusLinear.logout,
                                  iconBgColor: AppColors.secondaryColor.withOpacity(0.12),
                                  iconColor: AppColors.secondaryColor,
                                  title: language.logout,
                                  subtitle: language.logout_subtitle,
                                  onTap: () => context.read<AuthCubit>().signOut(),
                                ),
                                _buildDivider(),
                                SettingsTile(
                                  icon: IconsaxPlusLinear.trash,
                                  iconBgColor: Colors.red.withOpacity(0.08),
                                  iconColor: Colors.red,
                                  title: language.delete_account,
                                  subtitle: language.delete_account_subtitle,
                                  onTap: () => _showDeleteConfirmation(context, isAr, language),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ] else ...[
                        // Simple Minimal Guest Mode Info & Login Button
                        _buildMinimalGuestCard(context, language),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildMinimalHeader(BuildContext context, AppLocalizations language) {
    if (!isLogin) {
      return Column(
        children: [
          Container(
            padding: EdgeInsets.all(16.r),
            decoration: BoxDecoration(
              color: AppColors.primaryColor.withOpacity(0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(
              IconsaxPlusLinear.profile,
              size: 60.r,
              color: AppColors.primaryColor,
            ),
          ),
          SizedBox(height: 12.h),
          Text(
            language.guest_welcome,
            style: AppStyles.styleBold14(context).copyWith(
              color: AppColors.primaryColor,
              fontSize: 15.sp,
            ),
          ),
        ],
      );
    }

    return Column(
      children: [
        // Profile picture with very thin gold border
        Container(
          padding: EdgeInsets.all(3.r),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: AppColors.secondaryColor,
              width: 1.5.r,
            ),
          ),
          child: CircleAvatar(
            radius: 46.r,
            backgroundColor: Colors.grey.shade100,
            backgroundImage: userImage != null && userImage!.isNotEmpty
                ? CachedNetworkImageProvider(userImage!)
                : null,
            child: userImage == null || userImage!.isEmpty
                ? Icon(IconsaxPlusLinear.profile, size: 36.r, color: Colors.grey.shade500)
                : null,
          ),
        ),
        SizedBox(height: 12.h),

        // User Name
        Text(
          userName ?? "",
          style: AppStyles.styleBold16(context).copyWith(
            color: AppColors.primaryColor,
            fontSize: 16.sp,
          ),
        ),
        SizedBox(height: 4.h),

        // Email
        Text(
          email ?? "",
          style: AppStyles.styleRegular12(context).copyWith(
            color: Colors.grey.shade600,
            fontSize: 12.sp,
          ),
        ),
      ],
    );
  }

  Widget _buildMinimalGuestCard(BuildContext context, AppLocalizations language) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            language.join_fayouma_family,
            style: AppStyles.styleRegular12(context).copyWith(
              color: Colors.grey.shade600,
              fontSize: 12.sp,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 20.h),
          SizedBox(
            width: double.infinity,
            height: 44.h,
            child: ElevatedButton(
              onPressed: () {
                NavigationHelper.navigateTo(AppRoute.LOGIN);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.secondaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
                elevation: 0,
              ),
              child: Text(
                language.login,
                style: AppStyles.styleBold14(context).copyWith(
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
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

  void _showDeleteConfirmation(BuildContext context, bool isAr, AppLocalizations language) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
          title: Text(
            language.delete_account_confirm_title,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14.sp,
              color: Colors.red,
              fontFamily: 'Cairo',
            ),
          ),
          content: Text(
            language.delete_account_confirm_desc,
            style: TextStyle(
              fontSize: 12.sp,
              color: Colors.grey.shade700,
              fontFamily: 'Cairo',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(
                language.cancel_action,
                style: const TextStyle(color: Colors.grey, fontFamily: 'Cairo'),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                context.read<AuthCubit>().signOut();
              },
              child: Text(
                language.confirm_delete,
                style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontFamily: 'Cairo'),
              ),
            ),
          ],
        );
      },
    );
  }
}
