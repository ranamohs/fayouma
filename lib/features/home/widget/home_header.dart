import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:fayouma/core/caching/caching.dart';
import 'package:fayouma/l10n/app_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:fayouma/core/resources/app_styles.dart';

class HomeHeader extends StatefulWidget {
  const HomeHeader({super.key});

  @override
  State<HomeHeader> createState() => _HomeHeaderState();
}

class _HomeHeaderState extends State<HomeHeader> {
  String? userName;
  String? userImage;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    userName = await Caching.instance?.readSecret(CachingKey.USERNAME);
    userImage = await Caching.instance?.readSecret(CachingKey.AVATAR);
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {
              Scaffold.of(context).openDrawer();
            },
            child: Icon(IconsaxPlusLinear.menu, size: 24.sp),
          ),
          SizedBox(width: 12.w),
          ClipRRect(
            borderRadius: BorderRadius.circular(20.r),
            child: Container(
              width: 40.r,
              height: 40.r,
              color: Colors.grey[200],
              child: userImage != null && userImage!.isNotEmpty
                  ? CachedNetworkImage(
                imageUrl: userImage!,
                fit: BoxFit.cover,
                errorWidget: (context, url, error) => Icon(IconsaxPlusLinear.user, size: 20.sp),
              )
                  : Icon(IconsaxPlusLinear.user, size: 20.sp),
            ),
          ),
          SizedBox(width: 12.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${AppLocalizations.of(context)!.hello} ${userName ?? ""} !',
                style: AppStyles.styleBold14(context).copyWith(color: Colors.black),
              ),
              Text(
                AppLocalizations.of(context)!.where_to_go,
                style: AppStyles.styleRegular10(context).copyWith(color: Colors.grey),
              ),
            ],
          ),
          const Spacer(),
        ],
      ),
    );
  }
}
