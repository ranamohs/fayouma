import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fayouma/core/resources/app_colors.dart';
import 'package:fayouma/core/resources/app_styles.dart';
import 'package:fayouma/l10n/app_localizations.dart';

import '../cubit/request_cubit.dart';
import '../data/request_detail_model.dart';

class ActionButtons extends StatelessWidget {
  final RequestDetailModel request;

  const ActionButtons({super.key, required this.request});

  @override
  Widget build(BuildContext context) {
    final language = AppLocalizations.of(context)!;
    final status = request.status.toLowerCase();

    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 55.h,
            child: ElevatedButton(
              onPressed: status == 'completed' || status == 'cancelled'
                  ? null
                  : () => context.read<RequestCubit>().cancelBooking(request.bookingId),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.offRedColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                elevation: 0,
                disabledBackgroundColor: Colors.grey[300],
              ),
              child: Text(language.cancel, style: AppStyles.styleBold16(context).copyWith(color: AppColors.pureWhiteColor)),
            ),
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: SizedBox(
            height: 55.h,
            child: ElevatedButton(
              onPressed: status == 'completed' || status == 'confirmed' || status == 'cancelled'
                  ? null
                  : () => context.read<RequestCubit>().confirmBooking(request.bookingId),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryColor,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                elevation: 0,
                disabledBackgroundColor: Colors.grey[300],
              ),
              child: Text(language.confirm, style: AppStyles.styleBold16(context).copyWith(color: Colors.white)),
            ),
          ),
        ),
      ],
    );
  }
}
