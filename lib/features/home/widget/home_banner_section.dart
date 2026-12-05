import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:fayouma/app/config/config.dart';
import 'package:fayouma/core/resources/app_colors.dart';
import 'package:fayouma/core/resources/app_styles.dart';
import '../../banners/data/banner_model.dart';

class HomeBannerSection extends StatefulWidget {
  final List<BannerModel> banners;
  const HomeBannerSection({super.key, required this.banners});

  @override
  State<HomeBannerSection> createState() => _HomeBannerSectionState();
}

class _HomeBannerSectionState extends State<HomeBannerSection> {
  int _currentIndex = 0;

  String _getImageUrl(String imagePath) {
    if (imagePath.startsWith('http://') || imagePath.startsWith('https://')) {
      return imagePath;
    }
    try {
      final uri = Uri.parse(Config.BASE_URL);
      final host = '${uri.scheme}://${uri.host}';
      return '$host$imagePath';
    } catch (_) {
      return 'https://fayouma.com.codeenginners.online$imagePath';
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isAr = isArabic(context);

    // Case: Banners list is empty (fallback to a premium modern brand banner)
    if (widget.banners.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        child: Container(
          height: 150.h,
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20.r),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.primaryColor,
                AppColors.primaryColor.withOpacity(0.85),
              ],
            ),
          ),
          child: Stack(
            clipBehavior: Clip.antiAlias,
            children: [
              // Decorative background shape / icon
              Positioned(
                right: isAr ? -20.w : null,
                left: isAr ? null : -20.w,
                bottom: -20.h,
                child: Opacity(
                  opacity: 0.15,
                  child: Icon(
                    Icons.explore_rounded,
                    size: 160.r,
                    color: AppColors.secondaryColor,
                  ),
                ),
              ),
              Positioned(
                right: isAr ? null : -15.w,
                left: isAr ? -15.w : null,
                top: -15.h,
                child: Opacity(
                  opacity: 0.1,
                  child: Icon(
                    Icons.wb_sunny_rounded,
                    size: 100.r,
                    color: AppColors.secondaryColor,
                  ),
                ),
              ),
              // Content
              Padding(
                padding: EdgeInsets.all(18.r),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                      decoration: BoxDecoration(
                        color: AppColors.secondaryColor.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20.r),
                        border: Border.all(
                          color: AppColors.secondaryColor.withOpacity(0.4),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        isAr ? "اكتشف الفيوم" : "Discover Fayoum",
                        style: AppStyles.styleBold14(context).copyWith(
                          color: AppColors.secondaryColor,
                          fontSize: 11.sp,
                        ),
                      ),
                    ),
                    SizedBox(height: 10.h),
                    Text(
                      isAr ? "رحلات ساحرة بانتظارك" : "Magical Trips Await You",
                      style: AppStyles.styleBold18(context).copyWith(
                        color: Colors.white,
                        fontSize: 16.sp,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      isAr
                          ? "استكشف أفضل الوجهات السياحية والأنشطة المميزة"
                          : "Explore top tourist destinations & unique activities",
                      style: AppStyles.styleRegular12(context).copyWith(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 11.sp,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        CarouselSlider(
          options: CarouselOptions(
            height: 155.h,
            viewportFraction: 0.9,
            enlargeCenterPage: true,
            enlargeFactor: 0.15,
            autoPlay: widget.banners.length >= 1,
            autoPlayInterval: const Duration(seconds: 4),
            autoPlayAnimationDuration: const Duration(milliseconds: 800),
            autoPlayCurve: Curves.fastOutSlowIn,
            enableInfiniteScroll: widget.banners.length >= 1,
            onPageChanged: (index, reason) {
              setState(() {
                _currentIndex = index;
              });
            },
          ),
          items: widget.banners.map((banner) {
            final String bannerTitle = isAr ? banner.name.ar : banner.name.en;

            return Container(
              margin: EdgeInsets.symmetric(vertical: 4.h),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20.r),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20.r),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CachedNetworkImage(
                      imageUrl: _getImageUrl(banner.image),
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Skeletonizer(
                        enabled: true,
                        child: Container(
                          color: Colors.white,
                        ),
                      ),
                      errorWidget: (context, url, error) => Container(
                        color: AppColors.primaryColor.withOpacity(0.1),
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.image_not_supported_outlined,
                                color: Colors.grey.withOpacity(0.7),
                                size: 36.sp,
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                isAr ? "تعذر تحميل الصورة" : "Failed to load image",
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: 10.sp,
                                  fontFamily: 'Cairo',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    if (bannerTitle.isNotEmpty)
                      Positioned.fill(
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.black.withOpacity(0.0),
                                Colors.black.withOpacity(0.1),
                                Colors.black.withOpacity(0.6),
                              ],
                              stops: const [0.0, 0.4, 1.0],
                            ),
                          ),
                        ),
                      ),
                    if (bannerTitle.isNotEmpty)
                      Positioned(
                        bottom: 12.h,
                        left: 16.w,
                        right: 16.w,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              bannerTitle,
                              style: AppStyles.styleBold16(context).copyWith(
                                color: Colors.white,
                                fontSize: 14.sp,
                                shadows: [
                                  Shadow(
                                    offset: const Offset(0, 1),
                                    blurRadius: 4.0,
                                    color: Colors.black.withOpacity(0.5),
                                  ),
                                ],
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
        if (widget.banners.length >= 1) ...[
          SizedBox(height: 10.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              widget.banners.length,
                  (index) => AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: EdgeInsets.symmetric(horizontal: 3.w),
                height: 6.h,
                width: _currentIndex == index ? 22.w : 6.w,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(3.r),
                  color: _currentIndex == index
                      ? AppColors.secondaryColor
                      : Colors.grey.withOpacity(0.35),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
