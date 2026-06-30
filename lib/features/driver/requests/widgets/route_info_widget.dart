import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fayouma/core/resources/app_colors.dart';
import 'package:fayouma/l10n/app_localizations.dart';
import '../data/request_detail_model.dart';

class RouteInfo extends StatelessWidget {
  final RequestDetailModel request;

  const RouteInfo({super.key, required this.request});

  @override
  Widget build(BuildContext context) {
    final language = AppLocalizations.of(context)!;
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F8FA),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        children: [
          _buildLocationRow(AppColors.primaryColor, language.pickup_location, request.trip.from),
          Padding(
            padding: EdgeInsets.only(left: 3.w, top: 4.h, bottom: 4.h),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Container(
                width: 2.w,
                height: 20.h,
                color: Colors.grey[300],
              ),
            ),
          ),
          _buildLocationRow(AppColors.secondaryColor, language.destination, request.trip.to, isSquare: true),
        ],
      ),
    );
  }

  Widget _buildLocationRow(Color color, String label, String address, {bool isSquare = false}) {
    return Row(
      children: [
        Container(
          width: 8.w,
          height: 8.w,
          decoration: BoxDecoration(
            color: color,
            shape: isSquare ? BoxShape.rectangle : BoxShape.circle,
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
              Text(
                address,
                style: const TextStyle(
                  color: Color(0xFF2D3142),
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
