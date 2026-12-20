import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fayouma/core/caching/caching.dart';
import 'package:fayouma/core/resources/app_styles.dart';
import 'package:fayouma/core/resources/images.dart';
import 'package:fayouma/core/resources/app_colors.dart';

class HomeAppBar extends StatefulWidget {
  const HomeAppBar({super.key});

  @override
  State<HomeAppBar> createState() => _HomeAppBarState();
}

class _HomeAppBarState extends State<HomeAppBar> {
  String? userName;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    userName = await Caching.instance?.readSecret(CachingKey.USERNAME);
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {
              Scaffold.of(context).openDrawer();
            },
            child: Image.asset(
              AppImages.pngs.logo,
              height: 48.h,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) =>
                  Icon(Icons.menu, size: 28.sp),
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Text("👋 ", style: TextStyle(fontSize: 16.sp)),
                    SizedBox(width: 5.w),
                    Text(
                      isArabic(context) ? "أهلًا" : "Hello",
                      style: AppStyles.styleRegular14(context).copyWith(
                        color: Colors.grey[700],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(width: 5.w),
                    Flexible(
                      child: Text(
                        userName ?? (isArabic(context) ? "زائر" : "Guest"),
                        style: AppStyles.styleBold14(
                          context,
                        ).copyWith(color: AppColors.secondaryColor),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 2.h),
                Text(
                  isArabic(context)
                      ? "جاهز لمغامرتك الجاية؟"
                      : "Ready for your next adventure?",
                  style: AppStyles.styleRegular10(
                    context,
                  ).copyWith(color: Colors.grey[600], fontSize: 11.sp),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => Scaffold.of(context).openDrawer(),
            icon: const Icon(Icons.menu),
          ),
          // Container(
          //   decoration: BoxDecoration(
          //     color: Colors.white.withOpacity(0.7),
          //     shape: BoxShape.circle,
          //     boxShadow: [
          //       BoxShadow(
          //         color: Colors.black.withOpacity(0.05),
          //         blurRadius: 8,
          //         offset: const Offset(0, 2),
          //       ),
          //     ],
          //   ),
          //   child: IconButton(
          //     onPressed: () {},
          //     icon: Icon(
          //       Icons.notifications_none_outlined,
          //       color: AppColors.primaryColor,
          //       size: 24.sp,
          //     ),
          //   ),
          // ),
        ],
      ),
    );
  }
}
