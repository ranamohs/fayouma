import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fayouma/core/resources/app_styles.dart';
import 'package:fayouma/l10n/app_localizations.dart';
import '../data/request_detail_model.dart';

class PassengerInfoCard extends StatelessWidget {
  final RequestDetailModel request;

  const PassengerInfoCard({super.key, required this.request});

  @override
  Widget build(BuildContext context) {
    final language = AppLocalizations.of(context)!;
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[200]!),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(language.passenger_info, style: AppStyles.styleBold14(context).copyWith(color: Colors.black)),
          SizedBox(height: 12.h),
          _buildInfoRow(Icons.person, language.name, request.passenger.name),
          SizedBox(height: 8.h),
          _buildInfoRow(Icons.phone, language.phone, request.passenger.phone),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey),
        SizedBox(width: 8.w),
        Text("$label: ", style:  TextStyle(color: Colors.grey, fontSize: 12.sp)),
        Text(value, style:  TextStyle(color: Colors.black, fontSize: 12.sp, fontWeight: FontWeight.w500)),
      ],
    );
  }
}
