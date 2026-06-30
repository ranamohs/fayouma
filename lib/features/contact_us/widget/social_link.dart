import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

class SocialLink extends StatelessWidget {
  const SocialLink({
    super.key,
    this.image,
    this.icon,
    required this.color,
    this.onTap,
    this.gradientColor,


  });
  final String? image;
  final IconData? icon;
  final Color color;
  final Color? gradientColor;

  final void Function()? onTap;
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        gradient:  LinearGradient(
          colors: [
            color,
            gradientColor ?? color,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16.r),
      ),
      padding: const EdgeInsets.all(10),
      margin: const EdgeInsets.all(16),
      child: InkWell(
        onTap: onTap,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("@امازون_للمدارس_الخاصة",
                style: Theme.of(context)
                    .textTheme
                    .titleMedium!
                    .copyWith(color: Colors.white)),
            SizedBox(width: 16.w),
            image != null
                ? SvgPicture.asset(
                    image!,
                    width: 35.w,
                    height: 35.h,
                    color: Colors.white,
                  )
                : Icon(
                    icon,
                    color: Colors.white,
                    size: 30,
                  ),
          ],
        ),
      ),
    );
  }
}
