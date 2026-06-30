import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fayouma/core/widgets/rating_dialog.dart';
import 'package:fayouma/features/client/trips/cubit/client_trip_cubit.dart';
import 'package:fayouma/features/client/trips/cubit/client_trip_state.dart';
import 'package:fayouma/l10n/app_localizations.dart';

import '../../../../core/resources/app_colors.dart';
import '../../../../core/resources/app_styles.dart';

class TripBookButton extends StatelessWidget {
  final bool isLoading;
  final String? status;
  final int? bookingId;
  final VoidCallback? onPressed;
  final Function(double rate, String comment)? onRate;

  const TripBookButton({
    super.key,
    required this.isLoading,
    this.status,
    this.bookingId,
    this.onPressed,
    this.onRate,
  });

  @override
  Widget build(BuildContext context) {
    final language = AppLocalizations.of(context)!;
    final isCompleted = status != null && status!.toLowerCase() == 'completed';
    final isTripNotAvailable = status != null &&
        (status!.toLowerCase() == 'cancelled' ||
            status!.toLowerCase() == 'started');

    return Container(
      padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 28.h),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10.r,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: (isLoading || isTripNotAvailable)
            ? null
            : (isCompleted
            ? (bookingId != null ? () {
          showDialog(
            context: context,
            builder: (_) => BlocProvider.value(
              value: context.read<ClientTripCubit>(),
              child: BlocBuilder<ClientTripCubit, ClientTripState>(
                builder: (context, state) {
                  return RatingDialog(
                    isLoading: state is ClientTripRatingLoading,
                    onConfirm: (rate, comment) {
                      if (onRate != null) {
                        onRate!(rate, comment);
                      }
                    },
                  );
                },
              ),
            ),
          );
        } : null)
            : onPressed),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryColor,
          disabledBackgroundColor: Colors.grey.shade300,
          minimumSize: Size(double.infinity, 56.h),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16.r)),
        ),
        child: Text(
          isCompleted ? language.rate_trip : language.book_now,
          style:
          AppStyles.styleBold18(context).copyWith(color: AppColors.white),
        ),
      ),
    );
  }
}