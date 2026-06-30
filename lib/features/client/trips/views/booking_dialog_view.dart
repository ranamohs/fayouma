import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:fayouma/core/resources/app_colors.dart';
import 'package:fayouma/core/resources/app_styles.dart';
import 'package:fayouma/features/client/trips/cubit/client_trip_cubit.dart';
import 'package:fayouma/features/client/trips/cubit/client_trip_state.dart';
import 'package:fayouma/l10n/app_localizations.dart';

class BookingDialog extends StatefulWidget {
  final int tripId;
  const BookingDialog({super.key, required this.tripId});

  @override
  State<BookingDialog> createState() => _BookingDialogState();
}

class _BookingDialogState extends State<BookingDialog> {
  int seats = 1;
  File? depositImage;
  bool _isPickingImage = false;

  Future<void> _pickImage() async {
    if (_isPickingImage) return;
    setState(() {
      _isPickingImage = true;
    });

    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(source: ImageSource.gallery);
      if (pickedFile != null) {
        setState(() {
          depositImage = File(pickedFile.path);
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isPickingImage = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<ClientTripCubit, ClientTripState>(
      builder: (context, state) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
          title: Text(l10n.book_now, style: AppStyles.styleBold18(context).copyWith(color: AppColors.primaryColor)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.seats, style: AppStyles.styleMedium14(context).copyWith(color: Colors.black)),
                SizedBox(height: 8.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      icon: Icon(Icons.remove_circle_outline, color: AppColors.primaryColor, size: 28.sp),
                      onPressed: seats > 1 ? () => setState(() => seats--) : null,
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: Text('$seats', style: AppStyles.styleBold20(context)),
                    ),
                    IconButton(
                      icon: Icon(Icons.add_circle_outline, color: AppColors.primaryColor, size: 28.sp),
                      onPressed: () => setState(() => seats++),
                    ),
                  ],
                ),
                SizedBox(height: 16.h),
                Text(l10n.deposit_receipt, style: AppStyles.styleMedium14(context).copyWith(color: Colors.black)),
                SizedBox(height: 8.h),
                GestureDetector(
                  onTap: _pickImage,
                  child: Container(
                    height: 150.h,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: depositImage != null
                        ? ClipRRect(
                      borderRadius: BorderRadius.circular(12.r),
                      child: Image.file(depositImage!, fit: BoxFit.cover),
                    )
                        : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add_a_photo_outlined, color: Colors.grey, size: 40.sp),
                        SizedBox(height: 8.h),
                        Text(l10n.car_photo, style: AppStyles.styleRegular12(context).copyWith(color: Colors.grey)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: state is ClientTripBookingLoading ? null : () => Navigator.pop(context),
              child: Text(l10n.cancel, style: AppStyles.styleMedium14(context).copyWith(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: state is ClientTripBookingLoading
                  ? null
                  : () {
                context.read<ClientTripCubit>().bookTrip(
                  tripId: widget.tripId,
                  seats: seats,
                  depositImage: depositImage,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryColor,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
              ),
              child: state is ClientTripBookingLoading
                  ? SizedBox(width: 20.w, height: 20.w, child: const CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : Text(l10n.confirm, style: AppStyles.styleBold16(context).copyWith(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }
}
