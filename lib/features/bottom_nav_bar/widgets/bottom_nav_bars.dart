import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fayouma/features/chat/data/repo/chat_repository.dart';

import '../../../core/caching/caching.dart';
import '../../../core/resources/app_colors.dart';
import '../cubit/navigation_cubit.dart';

class UnAuthorizedBottomNavBar extends StatelessWidget {
  const UnAuthorizedBottomNavBar({
    super.key,
    required this.currentIndex,
  });

  final int currentIndex;

  @override
  Widget build(BuildContext context) {
    final bool isAr = Caching.instance?.readString(CachingKey.LANGUAGE) == 'ar';

    final List<_NavBarItemData> items = [
      _NavBarItemData(
        activeIcon: Icons.home_rounded,
        inactiveIcon: Icons.home_outlined,
        labelAr: 'الرئيسية',
        labelEn: 'Home',
      ),
      _NavBarItemData(
        activeIcon: Icons.contact_support_rounded,
        inactiveIcon: Icons.contact_support_outlined,
        labelAr: 'اتصل بنا',
        labelEn: 'Contact Us',
      ),
    ];

    return Container(
      margin: EdgeInsets.only(
        left: 20.w,
        right: 20.w,
        bottom: Platform.isIOS ? 28.h : 16.h,
      ),
      decoration: BoxDecoration(
        color: AppColors.primaryColor.withOpacity(0.92), // Deep teal (0xFF184F5A)
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(
          color: Colors.white.withOpacity(0.12),
          width: 1.w,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24.r),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 4.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(items.length, (index) {
                final item = items[index];
                final isSelected = currentIndex == index;

                return Expanded(
                  child: GestureDetector(
                    onTap: () => context.read<NavigationCubit>().updateIndex(index),
                    behavior: HitTestBehavior.opaque,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                      padding: EdgeInsets.symmetric(vertical: 6.h),
                      margin: EdgeInsets.symmetric(horizontal: 16.w),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.secondaryColor.withOpacity(0.12)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AnimatedScale(
                            scale: isSelected ? 1.15 : 1.0,
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeOutBack,
                            child: Icon(
                              isSelected ? item.activeIcon : item.inactiveIcon,
                              color: isSelected ? AppColors.secondaryColor : Colors.white.withOpacity(0.65),
                              size: 22.sp,
                            ),
                          ),
                          SizedBox(height: 3.h),
                          Text(
                            isAr ? item.labelAr : item.labelEn,
                            style: TextStyle(
                              fontSize: 10.sp,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              color: isSelected ? AppColors.secondaryColor : Colors.white.withOpacity(0.65),
                            ),
                          ),
                          SizedBox(height: 2.h),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            height: 3.h,
                            width: isSelected ? 16.w : 0,
                            decoration: BoxDecoration(
                              color: AppColors.secondaryColor,
                              borderRadius: BorderRadius.circular(1.5.r),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

class AuthorizedBottomNavBar extends StatefulWidget {
  const AuthorizedBottomNavBar({
    super.key,
    required this.currentIndex,
  });

  final int currentIndex;

  @override
  State<AuthorizedBottomNavBar> createState() => _AuthorizedBottomNavBarState();
}

class _AuthorizedBottomNavBarState extends State<AuthorizedBottomNavBar> {
  final ChatRepoImpl chatRepo = ChatRepoImpl();

  String currentUserId = '';
  String currentUserType = '';
  bool isLoadingUser = true;

  bool get isClient => currentUserType == 'user';
  bool get isDriver => currentUserType == 'driver' || currentUserType == 'admin';

  @override
  void initState() {
    super.initState();
    _loadCurrentUser();
  }

  Future<void> _loadCurrentUser() async {
    currentUserId =
        await Caching.instance!.readSecret(CachingKey.USER_ID) ?? '';
    currentUserType =
        Caching.instance!.readString(CachingKey.USER_TYPE);

    if (mounted) {
      setState(() {
        isLoadingUser = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isAr = Caching.instance?.readString(CachingKey.LANGUAGE) == 'ar';

    final List<_NavBarItemData> items = [
      _NavBarItemData(
        activeIcon: Icons.home_rounded,
        inactiveIcon: Icons.home_outlined,
        labelAr: 'الرئيسية',
        labelEn: 'Home',
      ),

      _NavBarItemData(
        activeIcon: Icons.calendar_month_rounded,
        inactiveIcon: Icons.calendar_month_outlined,
        labelAr: 'المخطط',
        labelEn: 'Planner',
      ),
      _NavBarItemData(
        activeIcon: Icons.favorite_rounded,
        inactiveIcon: Icons.favorite_outline_rounded,
        labelAr: 'المفضلة',
        labelEn: 'Favorites',
      ),
      _NavBarItemData(
        activeIcon: Icons.settings,
        inactiveIcon: Icons.settings,
        labelAr: 'الاعدادات',
        labelEn: 'Settings',
      ),
      _NavBarItemData(
        activeIcon: Icons.person_rounded,
        inactiveIcon: Icons.person_outline_rounded,
        labelAr: 'الملف الشخصي',
        labelEn: 'Profile',
      ),
    ];

    return Container(
      margin: EdgeInsets.only(
        left: 20.w,
        right: 20.w,
        bottom: Platform.isIOS ? 28.h : 16.h,
      ),
      decoration: BoxDecoration(
        color: AppColors.primaryColor.withOpacity(0.92), // Deep teal (0xFF184F5A)
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(
          color: Colors.white.withOpacity(0.12),
          width: 1.w,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24.r),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 4.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(items.length, (index) {
                final item = items[index];
                final isSelected = widget.currentIndex == index;

                return Expanded(
                  child: GestureDetector(
                    onTap: () => context.read<NavigationCubit>().updateIndex(index),
                    behavior: HitTestBehavior.opaque,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                      padding: EdgeInsets.symmetric(vertical: 6.h),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.secondaryColor.withOpacity(0.12)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AnimatedScale(
                            scale: isSelected ? 1.15 : 1.0,
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeOutBack,
                            child: Icon(
                              isSelected ? item.activeIcon : item.inactiveIcon,
                              color: isSelected ? AppColors.secondaryColor : Colors.white.withOpacity(0.65),
                              size: 22.sp,
                            ),
                          ),
                          SizedBox(height: 3.h),
                          Text(
                            isAr ? item.labelAr : item.labelEn,
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 9.sp,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              color: isSelected ? AppColors.secondaryColor : Colors.white.withOpacity(0.65),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(height: 2.h),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            height: 3.h,
                            width: isSelected ? 12.w : 0,
                            decoration: BoxDecoration(
                              color: AppColors.secondaryColor,
                              borderRadius: BorderRadius.circular(1.5.r),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavBarItemData {
  final IconData activeIcon;
  final IconData inactiveIcon;
  final String labelAr;
  final String labelEn;

  _NavBarItemData({
    required this.activeIcon,
    required this.inactiveIcon,
    required this.labelAr,
    required this.labelEn,
  });
}
