import '../views/story.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fayouma/core/resources/app_styles.dart';
import 'package:fayouma/core/resources/app_colors.dart';

class HomeUpcomingEvents extends StatelessWidget {
  const HomeUpcomingEvents({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isAr = isArabic(context);

    final List<Map<String, dynamic>> events = [
      {
        "title": isAr ? "مهرجان الفخار" : "Pottery Festival",
        "date": "25-27 May",
        "location": isAr ? "قرية تونس" : "Tunis Village",
        "image":
            "https://images.unsplash.com/photo-1612196808214-b8e1d6145a8c?q=80&w=300&auto=format&fit=crop",
      },
      {
        "title": isAr ? "ليلة التخييم" : "Camping Night",
        "date": "31 May",
        "location": isAr ? "وادي الريان" : "Wadi El Rayan",
        "image":
            "https://images.unsplash.com/photo-1504280390367-361c6d9f38f4?q=80&w=300&auto=format&fit=crop",
      },
      {
        "title": isAr ? "عطلة سفاري الصحراء" : "Desert Safari Weekend",
        "date": "7-8 June",
        "location": isAr ? "منطقة قارون" : "Qaroun Area",
        "image":
            "https://images.unsplash.com/photo-1539650116574-8efeb43e2750?q=80&w=300&auto=format&fit=crop",
      },
      {
        "title": isAr ? "جولة مراقبة الطيور" : "Bird Watching Tour",
        "date": "14 June",
        "location": isAr ? "وادي الريان" : "Wadi El Rayan",
        "image":
            "https://images.unsplash.com/photo-1452570053594-1b985d6ea890?q=80&w=300&auto=format&fit=crop",
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isAr?"الفعاليات القادمة 📅":"Upcoming Events 📅",
                style: AppStyles.styleBold14(
                  context,
                ).copyWith(color: AppColors.primaryColor, fontSize: 16.sp),
              ),
              InkWell(
                onTap: () => stories(context, events, 'Upcoming events'),
                child: Row(
                  children: [
                    Text(
                      isAr?"عرض الكل":"See All",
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
          height: 180.h,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: 12.w),
            itemCount: events.length,
            itemBuilder: (context, index) {
              final ev = events[index];
              return GestureDetector(
                onTap: () => story(context, ev, ev['location']),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6.w),
                  child: Container(
                    width: 130.w,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20.r),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.03),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(20.r),
                                topRight: Radius.circular(20.r),
                              ),
                              image: DecorationImage(
                                image: NetworkImage(ev["image"]),
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.all(8.r),
                          child: Stack(
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    ev["title"],
                                    style: TextStyle(
                                      color: Colors.black,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 10.sp,
                                      fontFamily: 'Cairo',
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  SizedBox(height: 2.h),
                                  Text(
                                    ev["date"],
                                    style: TextStyle(
                                      color: AppColors.secondaryColor,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 8.sp,
                                    ),
                                  ),
                                  SizedBox(height: 2.h),
                                  Text(
                                    ev["location"],
                                    style: TextStyle(
                                      color: Colors.grey[500],
                                      fontSize: 8.sp,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                              // Positioned(
                              //   bottom: 0,
                              //   right: 50,
                              //   child: Icon(
                              //     Icons.bookmark_border_rounded,
                              //     color: AppColors.secondaryColor,
                              //     size: 16.sp,
                              //   ),
                              // ),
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
