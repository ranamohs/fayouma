import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fayouma/core/resources/app_styles.dart';
import 'package:fayouma/core/resources/app_colors.dart';

class HomeRecommended extends StatelessWidget {
  const HomeRecommended({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isAr = isArabic(context);

    final List<Map<String, dynamic>> items = [
      {
        "title": isAr ? "وادي الريان" : "Wadi El Rayan",
        "rating": "4.9",
        "reviews": "68",
        "distance": "12 km",
        "bestTime": isAr ? "الأفضل عند الغروب" : "Best at Sunset",
        "image": "https://images.unsplash.com/photo-1547036967-23d11aacaee0?q=80&w=300&auto=format&fit=crop",
      },
      {
        "title": isAr ? "البحيرة السحرية" : "Magic Lake",
        "rating": "4.8",
        "reviews": "54",
        "distance": "18 km",
        "bestTime": isAr ? "الأفضل بعد الظهر" : "Best in Afternoon",
        "image": "https://images.unsplash.com/photo-1470071459604-3b5ec3a7fe05?q=80&w=300&auto=format&fit=crop",
      },
      {
        "title": isAr ? "قرية تونس" : "Tunis Village",
        "rating": "4.7",
        "reviews": "36",
        "distance": "22 km",
        "bestTime": isAr ? "الأفضل في الصباح" : "Best in Morning",
        "image": "https://images.unsplash.com/photo-1518495973542-4542c06a5843?q=80&w=300&auto=format&fit=crop",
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
                "Famous places",
                style: AppStyles.styleBold14(context).copyWith(
                  color: AppColors.primaryColor,
                  fontSize: 16.sp,
                ),
              ),
              InkWell(
                onTap: () {},
                child: Row(
                  children: [
                    Text("See All",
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
        // Horizontal List
        SizedBox(
          height: 200.h,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: 12.w),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              return Padding(
                padding: EdgeInsets.symmetric(horizontal: 6.w),
                child: Container(
                  width: 160.w,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20.r),
                    image: DecorationImage(
                      image: NetworkImage(item["image"]),
                      fit: BoxFit.cover,
                    ),
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20.r),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withOpacity(0.1),
                          Colors.black.withOpacity(0.75),
                        ],
                      ),
                    ),
                    padding: EdgeInsets.all(12.r),
                    child: Stack(
                      children: [
                        Positioned(
                          top: 0,
                          right: 0,
                          child: Icon(
                            Icons.favorite_border_rounded,
                            color: Colors.white,
                            size: 20.sp,
                          ),
                        ),
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                item["title"],
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13.sp,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              SizedBox(height: 2.h),
                              Row(
                                children: [
                                  Icon(
                                    Icons.star_rounded,
                                    color: Colors.amber,
                                    size: 14.sp,
                                  ),
                                  SizedBox(width: 2.w),
                                  Text(
                                    "${item["rating"]} (${item["reviews"]} ${isAr ? "تقييم" : "reviews"})",
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 9.sp,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 6.h),
                              Row(
                                children: [
                                  Icon(
                                    Icons.location_on_outlined,
                                    color: Colors.white70,
                                    size: 11.sp,
                                  ),
                                  SizedBox(width: 2.w),
                                  Text(
                                    item["distance"],
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 9.sp,
                                    ),
                                  ),
                                  Spacer(),
                                  Icon(
                                    Icons.wb_sunny_outlined,
                                    color: Colors.white70,
                                    size: 11.sp,
                                  ),
                                  SizedBox(width: 2.w),
                                  Expanded(
                                    child: Text(
                                      item["bestTime"],
                                      style: TextStyle(
                                        color: Colors.white70,
                                        fontSize: 8.sp,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
