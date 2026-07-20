import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fayouma/features/chat/data/repo/chat_repository.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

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
    return Container(
      color: Colors.transparent,
      height: 90.h,
      alignment: Alignment.center,
      child: BottomNavigationBar(
        currentIndex: currentIndex,
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.transparent,
        elevation: 0,
        selectedItemColor: AppColors.secondaryColor,
        unselectedItemColor: Colors.white70,
        selectedFontSize: 11.sp,
        unselectedFontSize: 11.sp,
        selectedLabelStyle: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 11.sp,
          color: AppColors.secondaryColor,
          fontFamily: 'Cairo',
        ),
        unselectedLabelStyle: TextStyle(
          fontWeight: FontWeight.normal,
          fontSize: 11.sp,
          color: Colors.white70,
          fontFamily: 'Cairo',
        ),
        onTap: (index) => context.read<NavigationCubit>().updateIndex(index),
        items: [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_rounded, size: 24.sp),
            label: isAr ? 'الرئيسية' : 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.contact_support_rounded, size: 24.sp),
            label: isAr ? 'اتصل بنا' : 'Contact Us',
          ),
        ],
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

    return Container(
      color: Colors.transparent,
      height: 95.h,
      alignment: Alignment.bottomCenter,
      padding: EdgeInsets.only(bottom: 8.h),
      child: BottomNavigationBar(
        currentIndex: widget.currentIndex,
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.transparent,
        elevation: 0,
        selectedItemColor: AppColors.secondaryColor,
        unselectedItemColor: Colors.white70,
        selectedFontSize: 10.sp,
        unselectedFontSize: 10.sp,
        selectedLabelStyle: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 10.sp,
          color: AppColors.secondaryColor,
          fontFamily: 'Cairo',
        ),
        unselectedLabelStyle: TextStyle(
          fontWeight: FontWeight.normal,
          fontSize: 10.sp,
          color: Colors.white70,
          fontFamily: 'Cairo',
        ),
        onTap: (index) => context.read<NavigationCubit>().updateIndex(index),
        items: [
          BottomNavigationBarItem(
            icon: Icon(
              widget.currentIndex == 0 ? Icons.home_rounded : Icons.home_outlined,
              size: 24.sp,
            ),
            label: isAr ? 'الرئيسية' : 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(
              widget.currentIndex == 1 ? Icons.explore_rounded : Icons.explore_outlined,
              size: 24.sp,
            ),
            label: isAr ? 'استكشف' : 'Explore',
          ),
          BottomNavigationBarItem(
            icon: Icon(
              widget.currentIndex == 2 ? Icons.calendar_month_rounded : Icons.calendar_month_outlined,
              size: 24.sp,
            ),
            label: isAr ? 'المخطط' : 'Planner',
          ),
          BottomNavigationBarItem(
            icon: Icon(
              widget.currentIndex == 3 ? Icons.favorite_rounded : Icons.favorite_outline_rounded,
              size: 24.sp,
            ),
            label: isAr ? 'المفضلة' : 'Favorites',
          ),
          BottomNavigationBarItem(
            icon: Icon(
              widget.currentIndex == 4 ? Icons.person_rounded : Icons.person_outline_rounded,
              size: 24.sp,
            ),
            label: isAr ? 'الملف الشخصي' : 'Profile',
          ),
        ],
      ),
    );
  }
}
