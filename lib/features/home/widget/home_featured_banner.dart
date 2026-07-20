import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fayouma/core/resources/app_styles.dart';
import 'package:fayouma/core/resources/app_colors.dart';

class HomeFeaturedBanner extends StatefulWidget {
  final List<dynamic> banners;
  const HomeFeaturedBanner({super.key, required this.banners});

  @override
  State<HomeFeaturedBanner> createState() => _HomeFeaturedBannerState();
}

class _HomeFeaturedBannerState extends State<HomeFeaturedBanner> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final bool isAr = isArabic(context);

    final List<Map<String, String>> displayBanners = [
      {
        "title": isAr ? "وادي الريان" : "Wadi El Rayan",
        "location": isAr ? "الفيوم، مصر" : "Fayoum, Egypt",
        "desc": isAr
            ? "اكتشف الجمال الطبيعي الأخاذ لطبيعة الفيوم."
            : "Discover the breathtaking beauty of Fayoum's nature.",
        "temp": "28°",
        "weather": isAr ? "مشمس" : "Sunny",
        "weatherDesc": isAr ? "يوم مثالي للاستكشاف!" : "Perfect day for exploring!",
        "image": "https://images.unsplash.com/photo-1547036967-23d11aacaee0?q=80&w=600&auto=format&fit=crop"
      },
      {
        "title": isAr ? "بحيرة قارون" : "Qaroun Lake",
        "location": isAr ? "الفيوم، مصر" : "Fayoum, Egypt",
        "desc": isAr
            ? "استمتع بالهدوء التام والمناظر الرائعة."
            : "Enjoy complete serenity and wonderful scenery.",
        "temp": "27°",
        "weather": isAr ? "لطيف" : "Mild",
        "weatherDesc": isAr ? "يوم رائع لركوب القوارب!" : "Great day for boating!",
        "image": "https://images.unsplash.com/photo-1501785888041-af3ef285b470?q=80&w=600&auto=format&fit=crop"
      }
    ];

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Column(
        children: [
          Container(
            height: 200.h,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24.r),
              image: DecorationImage(
                image: NetworkImage(displayBanners[_currentIndex]["image"]!),
                fit: BoxFit.cover,
              ),
            ),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24.r),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.1),
                    Colors.black.withOpacity(0.6),
                  ],
                ),
              ),
              padding: EdgeInsets.all(16.r),
              child: Stack(
                children: [
                  Positioned(
                    left: 0,
                    bottom: 0,
                    right: 120.w,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.location_on,
                              color: AppColors.secondaryColor,
                              size: 14.sp,
                            ),
                            SizedBox(width: 4.w),
                            Text(
                              displayBanners[_currentIndex]["location"]!,
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 11.sp,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          displayBanners[_currentIndex]["title"]!,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          displayBanners[_currentIndex]["desc"]!,
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 10.sp,
                            height: 1.3,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: 8.h),
                        ElevatedButton(
                          onPressed: () {},
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryColor.withOpacity(0.85),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20.r),
                            ),
                            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
                            minimumSize: Size(0, 32.h),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                             "Explore Now",
                                style: TextStyle(
                                  fontSize: 11.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(width: 4.w),
                              Icon(
                                Icons.arrow_forward,
                                size: 12.sp,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  Positioned(
                    right: 0,
                    bottom: 12.h,
                    child: Container(
                      width: 100.w,
                      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.4),
                        borderRadius: BorderRadius.circular(16.r),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.2),
                          width: 1.w,
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.wb_sunny_rounded,
                                color: Colors.amber,
                                size: 18.sp,
                              ),
                              SizedBox(width: 4.w),
                              Text(
                                displayBanners[_currentIndex]["temp"]!,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            displayBanners[_currentIndex]["weather"]!,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            displayBanners[_currentIndex]["weatherDesc"]!,
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 8.sp,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 8.h),
          // Indicator Dots
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              displayBanners.length,
                  (index) => Container(
                width: index == _currentIndex ? 16.w : 6.w,
                height: 6.h,
                margin: EdgeInsets.symmetric(horizontal: 3.w),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(3.r),
                  color: index == _currentIndex
                      ? AppColors.secondaryColor
                      : Colors.grey[300],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
