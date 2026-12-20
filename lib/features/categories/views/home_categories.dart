import '../../home/views/directory_map.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fayouma/app/config/config.dart';
import 'package:fayouma/core/resources/app_styles.dart';
import 'package:fayouma/core/resources/app_colors.dart';
import 'package:fayouma/features/categories/data/category_model.dart';

class HomeCategories extends StatelessWidget {
  final List<CategoryModel> categories;
  const HomeCategories({super.key, required this.categories});

  String _getImageUrl(String imagePath) {
    if (imagePath.startsWith('http://') || imagePath.startsWith('https://')) {
      return imagePath;
    }
    try {
      final uri = Uri.parse(Config.BASE_URL);
      final host = '${uri.scheme}://${uri.host}';
      return '$host$imagePath';
    } catch (_) {
      return imagePath;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (categories.isEmpty) {
      return const SizedBox.shrink();
    }

    final bool isAr = isArabic(context);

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
                isAr?"الأقسام":"Categories",
                style: AppStyles.styleBold14(
                  context,
                ).copyWith(color: AppColors.primaryColor, fontSize: 16.sp),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 110.h,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: 12.w),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final category = categories[index];
              final title = isAr ? category.name.ar : category.name.en;
              return GestureDetector(
                onTap: () => browseCategory(context,category.id,title),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6.w),
                  child: Column(
                    children: [
                      Container(
                        width: 45.w,
                        height: 45.h,
                        margin: EdgeInsets.all(7.w),
                        padding: EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          color: AppColors.lightGrey,
                          borderRadius: BorderRadius.circular(20.r),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.02),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(20.r),
                          child: CachedNetworkImage(
                            imageUrl: _getImageUrl(category.image),
                            width: 44.w,
                            height: 44.h,
                            fit: BoxFit.cover,
                            placeholder: (context, url) =>
                                Container(color: AppColors.lightGrey),
                            errorWidget: (context, url, error) => Container(
                              color: AppColors.lightGrey,
                              child: Icon(
                                Icons.image_not_supported_outlined,
                                color: AppColors.grey,
                                size: 24.sp,
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 6.h),
                      Text(
                        title,
                        style: AppStyles.styleBold14(
                          context,
                        ).copyWith(color: Colors.black87, fontSize: 11.sp),
                      ),
                    ],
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
