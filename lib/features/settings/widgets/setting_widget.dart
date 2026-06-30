import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax_plus/iconsax_plus.dart';

class SettingWidget extends StatelessWidget {
  const SettingWidget({
    super.key,
    this.onTap,
    required this.text,
    required this.icon,
  });
  final void Function()? onTap;
  final IconData icon;
  final String text;
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(icon),
          SizedBox(width: 16.w),
          Text(
            text,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const Spacer(),
          const Icon(IconsaxPlusLinear.arrow_left_1),
        ],
      ),
    );
  }
}
