import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fayouma/core/resources/app_styles.dart';
import 'package:fayouma/l10n/app_localizations.dart';
import '../data/request_detail_model.dart';

class RequestHeader extends StatelessWidget {
  final RequestDetailModel request;

  const RequestHeader({super.key, required this.request});

  @override
  Widget build(BuildContext context) {
    final language = AppLocalizations.of(context)!;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "${language.trip} #${request.trip.id}",
              style: AppStyles.styleBold14(context).copyWith(color: Colors.black),
            ),
            Text(
              "${language.booking_id} #${request.bookingId}",
              style: AppStyles.styleRegular10(context).copyWith(color: Colors.grey),
            ),
          ],
        ),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
          decoration: BoxDecoration(
            color: _getStatusColor(request.status).withOpacity(0.1),
            borderRadius: BorderRadius.circular(20.r),
          ),
          child: Text(
            _getStatusText(request.status, language).toUpperCase(),
            style: AppStyles.styleRegular10(context).copyWith(color: _getStatusColor(request.status)),
          ),
        ),
      ],
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'confirmed':
      case 'completed':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.blue;
    }
  }

  String _getStatusText(String status, AppLocalizations l10n) {
    switch (status.toLowerCase()) {
      case 'pending':
        return l10n.pending;
      case 'confirmed':
        return l10n.confirmed;
      case 'completed':
        return l10n.completed;
      case 'cancelled':
        return l10n.cancelled;
      default:
        return status;
    }
  }
}
