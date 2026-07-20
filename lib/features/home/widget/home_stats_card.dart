import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fayouma/core/resources/app_styles.dart';

class HomeStatsCard extends StatelessWidget {
  const HomeStatsCard({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isAr = isArabic(context);

    final List<Map<String, dynamic>> stats = [
      {
        "value": "50+",
        "label": isAr ? "معلم سياحي" : "Attractions",
        "icon": Icons.account_balance_outlined,
        "color": const Color(0xFFC35436),
      },
      {
        "value": "10",
        "label": isAr ? "بحيرات" : "Lakes",
        "icon": Icons.water_outlined,
        "color": const Color(0xFF2B7FA6),
      },
      {
        "value": "30+",
        "label": isAr ? "جولات" : "Tours",
        "icon": Icons.directions_car_filled_outlined,
        "color": const Color(0xFFC58E23),
      },
      {
        "value": "4.9",
        "label": isAr ? "تقييم" : "Rating",
        "icon": Icons.star_rounded,
        "color": Colors.amber,
      },
    ];

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 8.w),
        decoration: BoxDecoration(
          color: const Color(0xFFFAF4E8), // Beautiful soft light peach background
          borderRadius: BorderRadius.circular(20.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: IntrinsicHeight(
          child: Row(
            children: List.generate(stats.length, (index) {
              final stat = stats[index];
              return Expanded(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            stat["icon"],
                            color: stat["color"],
                            size: 22.sp,
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            stat["value"],
                            style: AppStyles.styleBold14(context).copyWith(
                              color: Colors.black,
                              fontSize: 14.sp,
                            ),
                          ),
                          Text(
                            stat["label"],
                            style: AppStyles.styleRegular10(context).copyWith(
                              color: Colors.grey[600],
                              fontSize: 9.sp,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                    if (index < stats.length - 1)
                      VerticalDivider(
                        color: Colors.grey[300],
                        thickness: 1.w,
                        indent: 8.h,
                        endIndent: 8.h,
                      ),
                  ],
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
