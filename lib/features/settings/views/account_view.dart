import 'package:cached_network_image/cached_network_image.dart';
import 'package:fayouma/core/caching/caching.dart';
import 'package:fayouma/core/firebase/firebase.dart';
import 'package:fayouma/core/manager/di/di_manager.dart';
import 'package:fayouma/core/navigation/navigation.dart';
import 'package:fayouma/features/registration/cubit/auth_cubit.dart';
import 'package:fayouma/app/bloc/app_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:fayouma/core/resources/app_colors.dart';
import 'package:fayouma/core/resources/app_styles.dart';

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
  bool isNotificationsEnabled = true;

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

    return BlocProvider(
      create: (context) =>
          AuthCubit(getIt.get<IFirebaseAuth>(), getIt.get<IFirebaseStore>()),
      child: Builder(builder: (context) {
        return Scaffold(
          backgroundColor: AppColors.scaffold,
          appBar: AppBar(
            backgroundColor: AppColors.primaryColor,
            elevation: 0,
            title: Text(
              language.profile,
              style: AppStyles.styleBold16(context).copyWith(color: Colors.white),
            ),
            // actions: [
            //   Transform.scale(
            //     scale: 0.9,
            //     child: Switch(
            //       value: isNotificationsEnabled,
            //       onChanged: (value) {
            //         setState(() {
            //           isNotificationsEnabled = value;
            //         });
            //       },
            //       activeColor: Colors.green,
            //       activeTrackColor: Colors.green.withOpacity(0.5),
            //     ),
            //   ),
            // ],

          ),
          body: Column(
            children: [
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async {
                    await init();
                  },
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        SizedBox(height: 30.h),
                        if (isLogin) ...{
                          Stack(
                            alignment: Alignment.center,
                            children: [
                              ClipOval(
                                child: userImage != null && userImage!.isNotEmpty
                                    ? CachedNetworkImage(
                                  imageUrl: userImage!,
                                  fit: BoxFit.cover,
                                  width: 120.w,
                                  height: 120.h,
                                  placeholder: (context, url) => const CircularProgressIndicator(),
                                  errorWidget: (context, url, error) => Icon(IconsaxPlusLinear.profile, size: 55.r),
                                )
                                    : Icon(IconsaxPlusLinear.profile, size: 55.r),
                              ),
                            ],
                          ),
                          SizedBox(height: 12.h),
                          // Row(
                          //   mainAxisAlignment: MainAxisAlignment.center,
                          //   children: [
                          //     const Icon(Icons.star, color: Colors.amber, size: 18),
                          //     SizedBox(width: 4.w),
                          //     Text(
                          //       "4.8",
                          //       style: AppStyles.styleMedium14(context),
                          //     ),
                          //   ],
                          // ),
                          SizedBox(height: 8.h),
                          Text(
                            userName ?? "",
                            style: AppStyles.styleBold14(context)
                                .copyWith(color: AppColors.primaryColor),
                          ),
                          SizedBox(height: 30.h),
                        } else ...{
                          // Guest mode placeholder or simple message
                          const Icon(IconsaxPlusLinear.profile, size: 80, color: Colors.grey),
                          SizedBox(height: 16.h),
                          Text(language.hello, style: AppStyles.styleBold20(context)),
                          SizedBox(height: 30.h),
                        },
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 20.w),
                          child: Column(
                            children: [
                              if (isLogin) ...[
                                _buildSettingsItem(
                                  context,
                                  icon: IconsaxPlusLinear.edit,
                                  title: language.edit_profile,
                                  onTap: () async {
                                    await NavigationHelper.navigateTo(AppRoute.EDIT_PROFILE);
                                    init();
                                  },

                                ),
                                if (userType != 'user')
                                  _buildSettingsItem(
                                    context,
                                    icon: IconsaxPlusLinear.car,
                                    title: language.my_car,
                                    subtitle: language.update_vehicle_info,
                                    onTap: () {
                                      NavigationHelper.navigateTo(AppRoute.MY_CAR);
                                    },

                                  ),

                                _buildSettingsItem(
                                  context,
                                 icon:  IconsaxPlusLinear.logout,
                                 title:  language.logout,
                                  onTap: () => context.read<AuthCubit>().signOut(),
                                ),
                                _buildSettingsItem(
                                  context,
                                  icon: IconsaxPlusLinear.trash,
                                  title: language.delete_account,
                                  titleColor: Colors.red,
                                  iconColor: Colors.red,
                                  onTap: () {
                                    // TODO: Show delete account confirmation
                                    context.read<AuthCubit>().signOut();
                                  },

                                ),
                              ],
                            ],
                          ),
                        ),
                        SizedBox(height: 50.h),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildSettingsItem(
      BuildContext context, {
        required IconData icon,
        required String title,
        String? subtitle,
        required VoidCallback onTap,
        Color? titleColor,
        Color? iconColor,
      }) {
    return Padding(
      padding: EdgeInsets.only(bottom: 16.h),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.r),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 4.h),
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
                  color: iconColor ?? AppColors.primaryColor,
                  size: 24.r,
                ),
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppStyles.styleMedium14(context).copyWith(
                        color: titleColor ?? AppColors.offBlackColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle,
                        style: AppStyles.styleRegular10(context).copyWith(
                          color: AppColors.lightGreyColor,
                        ),
                      ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                size: 22.r,
                color: Colors.grey.shade400,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
