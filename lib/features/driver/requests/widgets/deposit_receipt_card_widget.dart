import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:photo_view/photo_view.dart';
import 'package:fayouma/core/resources/app_styles.dart';
import 'package:fayouma/l10n/app_localizations.dart';
import '../data/request_detail_model.dart';

class DepositReceiptCard extends StatelessWidget {
  final RequestDetailModel request;

  const DepositReceiptCard({super.key, required this.request});

  @override
  Widget build(BuildContext context) {
    if (request.deposit.isEmpty) return const SizedBox.shrink();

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
          Text(language.deposit_receipt, style: AppStyles.styleBold16(context).copyWith(color: Colors.black)),
          SizedBox(height: 12.h),
          GestureDetector(
            onTap: () {
              showDialog(
                context: context,
                builder: (context) => Dialog.fullscreen(
                  backgroundColor: Colors.black.withOpacity(0.3),
                  child: Stack(
                    children: [
                      PhotoView(
                        imageProvider: NetworkImage(request.deposit),
                        minScale: PhotoViewComputedScale.contained,
                        maxScale: PhotoViewComputedScale.covered * 2,
                        errorBuilder: (context, error, stackTrace) => const Center(child: Icon(Icons.broken_image, size: 100, color: Colors.white)),
                      ),
                      Positioned(
                        top: 40.h,
                        right: 20.w,
                        child: CircleAvatar(
                          backgroundColor: Colors.black.withOpacity(0.5),
                          child: IconButton(
                            icon: const Icon(Icons.close, color: Colors.white),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8.r),
              child: Image.network(
                request.deposit,
                width: double.infinity,
                height: 150.h,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => const Icon(Icons.broken_image, size: 50),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
