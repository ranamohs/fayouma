import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fayouma/core/resources/app_styles.dart';
import 'package:fayouma/core/resources/app_colors.dart';

class HomeCategories extends StatelessWidget {
  const HomeCategories({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isAr = isArabic(context);

    final List<Map<String, dynamic>> categories = [
      {
        "title": isAr ? "سفاري" : "Safari",
        "icon": Icons.directions_car_filled_outlined,
        "color": const Color(0xFFFBF1DE),
        "iconColor": const Color(0xFFC58E23),
      },
      {
        "title": isAr ? "بحيرات" : "Lakes",
        "icon": Icons.water_outlined,
        "color": const Color(0xFFE2F0F7),
        "iconColor": const Color(0xFF2B7FA6),
      },
      {
        "title": isAr ? "تراث" : "Heritage",
        "icon": Icons.account_balance_outlined,
        "color": const Color(0xFFFBECE8),
        "iconColor": const Color(0xFFC35436),
      },
      {
        "title": isAr ? "طبيعة" : "Nature",
        "icon": Icons.forest_outlined,
        "color": const Color(0xFFE6F3EC),
        "iconColor": const Color(0xFF358C5A),
      },
      {
        "title": isAr ? "طعام" : "Food",
        "icon": Icons.restaurant_outlined,
        "color": const Color(0xFFFCF0EA),
        "iconColor": const Color(0xFFD67341),
      },
      {
        "title": isAr ? "أنشطة" : "Activities",
        "icon": Icons.rowing_outlined,
        "color": const Color(0xFFEBEBFA),
        "iconColor": const Color(0xFF5A5AB5),
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isAr ? "الفئات" : "Categories",
                style: AppStyles.styleBold14(context).copyWith(
                  color: Colors.black,
                  fontSize: 16.sp,
                ),
              ),
              InkWell(
                onTap: () {},
                child: Row(
                  children: [
                    Text(
                      isAr ? "عرض الكل" : "See All",
                      style: AppStyles.styleBold14(context).copyWith(
                        color: AppColors.secondaryColor,
                        fontSize: 12.sp,
                      ),
                    ),
                    Icon(
                      Icons.chevron_right,
                      color: AppColors.secondaryColor,
                      size: 16.sp,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        // Categories Horizontal List
        SizedBox(
          height: 110.h,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: 12.w),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final cat = categories[index];
              return Padding(
                padding: EdgeInsets.symmetric(horizontal: 6.w),
                child: Column(
                  children: [
                    Container(
                      width: 64.w,
                      height: 64.h,
                      decoration: BoxDecoration(
                        color: cat["color"],
                        borderRadius: BorderRadius.circular(20.r),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.02),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Icon(
                        cat["icon"],
                        color: cat["iconColor"],
                        size: 28.sp,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      cat["title"],
                      style: AppStyles.styleBold14(context).copyWith(
                        color: Colors.black87,
                        fontSize: 11.sp,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
