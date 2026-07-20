import 'package:fayouma/core/caching/caching.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fayouma/core/resources/app_colors.dart';
import '../../contact_us/contact_us_view.dart';
import '../../home/views/home_view.dart';
import '../../settings/views/account_view.dart';

class UnAuthorizedViews extends StatelessWidget {
  const UnAuthorizedViews({
    super.key,
    required this.currentIndex,
  });
  final int currentIndex;
  @override
  Widget build(BuildContext context) {
    return IndexedStack(
      index: currentIndex,
      children: const [
        HomeView(),
        ContactUsView(),
      ],
    );
  }
}

class AuthorizedViews extends StatelessWidget {
  AuthorizedViews({
    super.key,
    required this.currentIndex,
  });
  final int currentIndex;
  final bool isClient = Caching.instance!.readString(CachingKey.USER_TYPE) == "user";

  @override
  Widget build(BuildContext context) {
    return IndexedStack(
      index: currentIndex,
      children: [
        const HomeView(),
        const _PlaceholderView(
          title: "Explore",
          icon: Icons.explore_outlined,
          description: "Discover Fayoum's top attractions and secret spots.",
        ),
        const _PlaceholderView(
          title: "Planner",
          icon: Icons.calendar_month_outlined,
          description: "Plan and customize your upcoming trips and schedule.",
        ),
        const _PlaceholderView(
          title: "Favorites",
          icon: Icons.favorite_outline_rounded,
          description: "Your curated list of must-visit places and events.",
        ),
        AccountView(),
      ],
    );
  }
}

class _PlaceholderView extends StatelessWidget {
  final String title;
  final IconData icon;
  final String description;

  const _PlaceholderView({
    required this.title,
    required this.icon,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    final bool isAr = Caching.instance?.readString(CachingKey.LANGUAGE) == 'ar';
    String displayTitle = title;
    String displayDesc = description;

    if (isAr) {
      if (title == "Explore") {
        displayTitle = "استكشف";
        displayDesc = "اكتشف أفضل المعالم السياحية والوجهات في الفيوم.";
      } else if (title == "Planner") {
        displayTitle = "المخطط";
        displayDesc = "خطط وجدول رحلاتك القادمة بكل سهولة.";
      } else if (title == "Favorites") {
        displayTitle = "المفضلة";
        displayDesc = "قائمتك المفضلة من الأماكن والأنشطة.";
      }
    }

    return Container(
      width: double.infinity,
      height: double.infinity,
      color: Colors.transparent, // Background transparent so overall wavy background shows
      child: Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: EdgeInsets.all(20.r),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.9),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 15,
                    )
                  ],
                ),
                child: Icon(
                  icon,
                  size: 48.sp,
                  color: AppColors.secondaryColor,
                ),
              ),
              SizedBox(height: 16.h),
              Text(
                displayTitle,
                style: TextStyle(
                  fontSize: 22.sp,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Cairo',
                  color: AppColors.primaryColor,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                displayDesc,
                style: TextStyle(
                  fontSize: 13.sp,
                  color: Colors.black54,
                  fontFamily: 'Cairo',
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
