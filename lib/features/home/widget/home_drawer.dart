import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:fayouma/app/bloc/app_bloc.dart';
import 'package:fayouma/core/caching/caching.dart';
import 'package:fayouma/core/firebase/firebase.dart';
import 'package:fayouma/core/manager/di/di_manager.dart';
import 'package:fayouma/core/navigation/navigation.dart';
import 'package:fayouma/core/resources/app_styles.dart';
import 'package:fayouma/features/registration/cubit/auth_cubit.dart';
import 'package:fayouma/l10n/app_localizations.dart';

import '../../../../core/resources/app_colors.dart';

class HomeDrawer extends StatefulWidget {
  const HomeDrawer({super.key});

  @override
  State<HomeDrawer> createState() => _HomeDrawerState();
}

class _HomeDrawerState extends State<HomeDrawer> {
  String? userName;
  String? userImage;
  String? userType;
  bool isLogin = false;

  @override
  void initState() {
    super.initState();
    userType = Caching.instance?.readString(CachingKey.USER_TYPE);
    isLogin = Caching.instance?.readBoolean(CachingKey.IS_LOGIN) ?? false;
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    userName = await Caching.instance?.readSecret(CachingKey.USERNAME);
    userImage = await Caching.instance?.readSecret(CachingKey.AVATAR);
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final language = AppLocalizations.of(context)!;

    return BlocProvider(
        create: (context) =>
            AuthCubit(getIt.get<IFirebaseAuth>(), getIt.get<IFirebaseStore>()),
        child: BlocListener<AuthCubit, AuthState>(
          listener: (context, state) {
            if (state is AuthError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.message)),
              );
            }
          },
          child: Builder(builder: (context) {
            return Drawer(
              width: MediaQuery.of(context).size.width * 0.7,
              child: Column(
                children: [
                  Container(
                    height: 220.h,
                    width: double.infinity,
                    padding: EdgeInsets.only(top: 50.h, left: 20.w, right: 20.w),
                    decoration:  const BoxDecoration(
                      color: AppColors.primaryColor,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        CircleAvatar(
                          radius: 45.r,
                          backgroundColor: Colors.blue.withOpacity(0.3),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(40.r),
                            child: Container(
                              width: 80.r,
                              height: 80.r,
                              color: Colors.grey[200],
                              child: userImage != null && userImage!.isNotEmpty
                                  ? CachedNetworkImage(
                                imageUrl: userImage!,
                                fit: BoxFit.cover,
                                errorWidget: (context, url, error) => Icon(IconsaxPlusLinear.user, size: 40.sp, color: AppColors.primaryColor),
                              )
                                  : Icon(IconsaxPlusLinear.user, size: 40.sp, color: AppColors.primaryColor),
                            ),
                          ),
                        ),

                        SizedBox(height: 12.h),
                        Text(
                          userName ?? "",
                          style: AppStyles.styleBold20(context).copyWith(color: Colors.white),
                        ),
                        // Icon(Icons.star, color: Colors.yellow, size: 16.sp),
                        // SizedBox(width: 4.w),
                        // Text(
                        //   '4.8',
                        //   style: AppStyles.styleRegular14(context).copyWith(color: Colors.white),
                        // ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView(
                      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 20.h),
                      children: [
                        _buildDrawerItem(
                          context,
                          IconsaxPlusLinear.location_tick,
                          language.my_rides,
                          onTap: () => NavigationHelper.navigateTo(AppRoute.MY_RIDES),
                        ),
                        if (userType != null && userType!.isNotEmpty && userType != 'user')
                          _buildDrawerItem(
                            context,
                            IconsaxPlusLinear.wallet_3,
                            language.my_earnings,
                            onTap: () => NavigationHelper.navigateTo(AppRoute.MY_EARNINGS),
                          ),

                        _buildDrawerItem(
                          context,
                          IconsaxPlusLinear.setting_2,
                          language.settings,
                          onTap: () => NavigationHelper.navigateTo(AppRoute.APP_SETTINGS),
                        ),

                        _buildDrawerItem(
                          context,
                          IconsaxPlusLinear.global,
                          language.change_language,
                          onTap: () {
                            final currentLocale = context.read<AppBloc>().state.locale;
                            final newLocale = currentLocale.languageCode == 'ar'
                                ? const Locale('en')
                                : const Locale('ar');
                            context.read<AppBloc>().add(LocalizationChanged(newLocale));
                          },
                        ),

                        if (isLogin) ...[
                          _buildDrawerItem(
                            context,
                            IconsaxPlusLinear.logout,
                            language.logout,
                            onTap: () => context.read<AuthCubit>().signOut(),
                          ),
                        ] else ...[
                          _buildDrawerItem(
                            context,
                            IconsaxPlusLinear.login,
                            language.login,
                            onTap: () => NavigationHelper.navigateTo(AppRoute.LOGIN),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
        ));
  }

  Widget _buildDrawerItem(
      BuildContext context,
      IconData icon,
      String title, {
        Color? color,
        required VoidCallback onTap,
      }) {
    return ListTile(
      leading: Icon(icon, color: color ?? Colors.grey[700], size: 24.sp),
      title: Text(
        title,
        style: AppStyles.styleMedium16(context)
            .copyWith(color: color ?? Colors.black87),
      ),
      onTap: () {
        Navigator.pop(context);
        onTap();
      },
    );
  }
}
