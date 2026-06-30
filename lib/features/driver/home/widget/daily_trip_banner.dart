import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../banners/data/banner_model.dart';


class DailyTripBanner extends StatelessWidget {
  final List<BannerModel> banners;
  const DailyTripBanner({super.key, required this.banners});

  @override
  Widget build(BuildContext context) {
    if (banners.isEmpty) {
      return const SizedBox.shrink();
    }

    return CarouselSlider(
      options: CarouselOptions(
        viewportFraction: 1.0,
        enlargeCenterPage: false,
        autoPlay: banners.length >= 1,
      ),
      items: banners.map((banner) {
        return Padding(
          padding:  EdgeInsets.symmetric(horizontal: 16.w),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(25.r),
            child: Image.network(
              'https://share-x.net${banner.image}',
              width: double.infinity,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) => const Icon(Icons.broken_image, color: Colors.grey),
            ),
          ),
        );
      }).toList(),
    );
  }
}
