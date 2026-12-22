import 'package:fayouma/core/widgets/travel_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fayouma/core/caching/caching.dart';
import 'package:fayouma/core/navigation/navigation.dart';
import 'package:fayouma/core/resources/app_colors.dart';
import 'package:fayouma/core/resources/app_styles.dart';
import 'package:fayouma/core/widgets/custom_text_field.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../../l10n/app_localizations.dart';

class MyCarView extends StatefulWidget {
  const MyCarView({super.key});

  @override
  State<MyCarView> createState() => _MyCarViewState();
}

class _MyCarViewState extends State<MyCarView> {
  String? drivingLicense;
  String? carLicense;
  String? personalCard;
  String? carPhoto;
  String? userAvatar;

  late final TextEditingController drivingLicenseController;
  late final TextEditingController carLicenseController;
  late final TextEditingController personalCardController;
  late final TextEditingController carPhotoController;

  @override
  void initState() {
    super.initState();
    drivingLicenseController = TextEditingController();
    carLicenseController = TextEditingController();
    personalCardController = TextEditingController();
    carPhotoController = TextEditingController();
    _loadVehicleData();
  }

  Future<void> _loadVehicleData() async {
    drivingLicense = await Caching.instance?.readSecret(CachingKey.DRIVING_LICENSE);
    carLicense = await Caching.instance?.readSecret(CachingKey.CAR_LICENSE);
    personalCard = await Caching.instance?.readSecret(CachingKey.PERSONAL_CARD);
    carPhoto = await Caching.instance?.readSecret(CachingKey.CAR_IMG);
    userAvatar = await Caching.instance?.readSecret(CachingKey.AVATAR);

    if (mounted) {
      final language = AppLocalizations.of(context)!;
      drivingLicenseController.text = drivingLicense != null ? language.view_details : language.other;
      carLicenseController.text = carLicense != null ? language.view_details : language.other;
      personalCardController.text = personalCard != null ? language.view_details : language.other;
      carPhotoController.text = carPhoto != null ? language.view_details : language.other;
    }

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final language = AppLocalizations.of(context)!;

    return TravelScaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primaryColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
          onPressed: () => NavigationHelper.goBack(),
        ),
        title: Text(
          language.my_car,
          style: AppStyles.styleBold20(context).copyWith(color: Colors.white),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.all(20.r),
                decoration: BoxDecoration(
                  color: AppColors.offWhiteColor,
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: userAvatar != null && userAvatar!.isNotEmpty
                    ? GestureDetector(
                  onTap: () => _showImage(userAvatar!),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16.r),
                    child: CachedNetworkImage(
                      imageUrl: userAvatar!,
                      height: 150.h,
                      fit: BoxFit.contain,
                      placeholder: (context, url) => Center(child: CircularProgressIndicator(color: AppColors.primaryColor)),
                      errorWidget: (context, url, error) => Icon(Icons.person, size: 80.sp, color: AppColors.primaryColor),
                    ),
                  ),
                )
                    : Icon(Icons.person, size: 80.sp, color: AppColors.primaryColor),
              ),
            ),
            SizedBox(height: 30.h),

            _buildSection(language.driving_license, drivingLicense, Icons.person_outline, drivingLicenseController),
            SizedBox(height: 20.h),

            _buildSection(language.car_license, carLicense, Icons.person_outline, carLicenseController),
            SizedBox(height: 20.h),

            _buildSection(language.personal_card, personalCard, Icons.person_outline, personalCardController),
            SizedBox(height: 20.h),

            _buildSection(language.car_photo, carPhoto, null, carPhotoController, isCarPhoto: true),

            SizedBox(height: 40.h),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String label, String? imageUrl, IconData? prefixIcon, TextEditingController controller, {bool isCarPhoto = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppStyles.styleMedium16(context).copyWith(
            color: AppColors.offBlackColor,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 8.h),
        GestureDetector(
          onTap: imageUrl != null ? () => _showImage(imageUrl) : null,
          child: CustomTextField(
            hintText: label,
            readOnly: true,
            onTap: imageUrl != null ? () => _showImage(imageUrl) : null,
            prefixIcon: isCarPhoto
                ? SizedBox(
              width: 50.w,
              child: Row(
                children: [
                  SizedBox(width: 12.w),
                  const Icon(Icons.keyboard_arrow_down, color: Colors.grey, size: 18),
                  const Spacer(),
                  VerticalDivider(
                    width: 1,
                    indent: 15.h,
                    endIndent: 15.h,
                    color: Colors.grey.shade300,
                  ),
                  SizedBox(width: 8.w),
                ],
              ),
            )
                : Icon(prefixIcon, color: Colors.grey),
            suffixIcon: Padding(
              padding: EdgeInsets.all(12.r),
              child: Icon(Icons.cloud_upload_outlined, color: Colors.grey.shade400, size: 24.r),
            ),
            borderRadius: 12.r,
            borderColor: Colors.grey.shade200,
            controller: controller,
          ),
        ),
        if (imageUrl != null)
          Padding(
            padding: EdgeInsets.only(top: 8.h),
            child: GestureDetector(
              onTap: () => _showImage(imageUrl),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12.r),
                child: CachedNetworkImage(
                  imageUrl: imageUrl,
                  height: 100.h,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(color: Colors.grey.shade100),
                  errorWidget: (context, url, error) => const Icon(Icons.error),
                ),
              ),
            ),
          ),
      ],
    );
  }

  void _showImage(String url) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppBar(
                backgroundColor: AppColors.primaryColor,
                title: Text(AppLocalizations.of(context)!.document_view, style: const TextStyle(color: Colors.white)),
                leading: IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              CachedNetworkImage(
                imageUrl: url,
                placeholder: (context, url) => const Center(child: CircularProgressIndicator()),
                errorWidget: (context, url, error) => const Icon(Icons.error),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    drivingLicenseController.dispose();
    carLicenseController.dispose();
    personalCardController.dispose();
    carPhotoController.dispose();
    super.dispose();
  }
}
