import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fayouma/core/resources/app_styles.dart';
import 'package:fayouma/core/resources/app_colors.dart';

class HomeTripCollections extends StatelessWidget {
  const HomeTripCollections({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isAr = isArabic(context);

    final List<Map<String, dynamic>> collections = [
      {
        "title": isAr ? "مغامرة الصحراء" : "Desert Adventure",
        "places": isAr ? "٤ أماكن" : "4 Places",
        "badgeIcon": Icons.wb_sunny_outlined,
        "badgeColor": Colors.orange,
        "extraCount": "+12",
        "image": "https://images.unsplash.com/photo-1509316975850-ff9c5deb0cd9?q=80&w=300&auto=format&fit=crop",
      },
      {
        "title": isAr ? "جولة البحيرات" : "Lakes Tour",
        "places": isAr ? "٣ أماكن" : "3 Places",
        "badgeIcon": Icons.water_outlined,
        "badgeColor": Colors.blue,
        "extraCount": "+8",
        "image": "https://images.unsplash.com/photo-1501785888041-af3ef285b470?q=80&w=300&auto=format&fit=crop",
      },
      {
        "title": isAr ? "رحلة تاريخية" : "Historical Journey",
        "places": isAr ? "٥ أماكن" : "5 Places",
        "badgeIcon": Icons.account_balance_outlined,
        "badgeColor": Colors.brown,
        "extraCount": "+15",
        "image": "https://images.unsplash.com/photo-1564507592333-c60657eea523?q=80&w=300&auto=format&fit=crop",
      },
      {
        "title": isAr ? "هروب للطبيعة" : "Nature Escape",
        "places": isAr ? "٤ أماكن" : "4 Places",
        "badgeIcon": Icons.eco_outlined,
        "badgeColor": Colors.green,
        "extraCount": "+9",
        "image": "https://images.unsplash.com/photo-1502082553048-f009c37129b9?q=80&w=300&auto=format&fit=crop",
      },
    ];

    // Some random avatar URLs for a nice stacked layout
    final List<String> avatars = [
      "https://images.unsplash.com/photo-1494790108377-be9c29b29330?q=80&w=100&auto=format&fit=crop",
      "https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?q=80&w=100&auto=format&fit=crop",
      "https://images.unsplash.com/photo-1580489944761-15a19d654956?q=80&w=100&auto=format&fit=crop",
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
                isAr ? "مجموعات الرحلات 🗺️" : "Trip Collections 🗺️",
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
                      "See All",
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
        SizedBox(
          height: 140.h,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: 12.w),
            itemCount: collections.length,
            itemBuilder: (context, index) {
              final col = collections[index];
              return Padding(
                padding: EdgeInsets.symmetric(horizontal: 6.w),
                child: Container(
                  width: 140.w,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20.r),
                    image: DecorationImage(
                      image: NetworkImage(col["image"]),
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
                          Colors.black.withOpacity(0.05),
                          Colors.black.withOpacity(0.7),
                        ],
                      ),
                    ),
                    padding: EdgeInsets.all(10.r),
                    child: Stack(
                      children: [
                        Positioned(
                          top: 0,
                          left: 0,
                          child: Container(
                            padding: EdgeInsets.all(4.r),
                            decoration: BoxDecoration(
                              color: col["badgeColor"].withOpacity(0.85),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              col["badgeIcon"],
                              color: Colors.white,
                              size: 12.sp,
                            ),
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
                                col["title"],
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11.sp,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              SizedBox(height: 2.h),
                              Text(
                                col["places"],
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 9.sp,
                                ),
                              ),
                              SizedBox(height: 4.h),
                              // Stacked Avatars Row
                              Row(
                                children: [
                                  SizedBox(
                                    width: 48.w,
                                    height: 16.h,
                                    child: Stack(
                                      children: List.generate(avatars.length, (i) {
                                        return Positioned(
                                          left: i * 12.w,
                                          child: Container(
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              border: Border.all(
                                                color: Colors.white,
                                                width: 1.w,
                                              ),
                                            ),
                                            child: CircleAvatar(
                                              radius: 7.r,
                                              backgroundImage: NetworkImage(avatars[i]),
                                            ),
                                          ),
                                        );
                                      }),
                                    ),
                                  ),
                                  SizedBox(width: 4.w),
                                  Text(
                                    col["extraCount"],
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 8.sp,
                                      fontWeight: FontWeight.bold,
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
