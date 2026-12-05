import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:fayouma/core/caching/caching.dart';
import 'package:fayouma/core/states/error_dialog.dart';
import 'package:fayouma/core/states/success_dialog.dart';
import 'package:fayouma/core/navigation/navigation.dart';
import 'package:fayouma/core/resources/app_colors.dart';
import 'package:fayouma/core/resources/app_styles.dart';
import 'package:fayouma/core/widgets/custom_text_field.dart';
import 'package:fayouma/features/settings/cubit/settings_cubit.dart';

import '../../../core/resources/images.dart';
import '../../../l10n/app_localizations.dart';

class EditProfileView extends StatefulWidget {
  const EditProfileView({super.key});

  @override
  State<EditProfileView> createState() => _EditProfileViewState();
}

class _EditProfileViewState extends State<EditProfileView> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  String? currentImageUrl;
  File? selectedImage;
  bool _isPickingImage = false;

  bool isNotificationsEnabled = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final name = await Caching.instance?.readSecret(CachingKey.USERNAME);
    final phone = await Caching.instance?.readSecret(CachingKey.PHONE);
    final email = await Caching.instance?.readSecret(CachingKey.EMAIL);
    final image = await Caching.instance?.readSecret(CachingKey.AVATAR);

    setState(() {
      nameController.text = name ?? "";
      phoneController.text = phone ?? "";
      emailController.text = email ?? "";
      currentImageUrl = image;
    });
  }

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
          selectedImage = File(pickedFile.path);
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
    final language = AppLocalizations.of(context)!;

    return Container(
      decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage(AppImages.pngs.homeBg),
          fit: BoxFit.cover,
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: AppColors.primaryColor,
          elevation: 0,
          centerTitle: false,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
            onPressed: () => NavigationHelper.goBack(),
          ),
          title: Text(
            language.edit_profile,
            style: AppStyles.styleSemiBold16(context).copyWith(color: Colors.white),
          ),
        ),
        body: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: Column(
                  children: [
                    SizedBox(height: 30.h),
                    GestureDetector(
                      onTap: _pickImage,
                      child: Stack(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primaryColor.withOpacity(0.15),
                                  blurRadius: 30,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(75.r),
                              child: Container(
                                width: 150.r,
                                height: 150.r,
                                color: AppColors.offWhiteColor,
                                child: selectedImage != null
                                    ? Image.file(selectedImage!, fit: BoxFit.cover)
                                    : (currentImageUrl != null && currentImageUrl!.isNotEmpty
                                    ? CachedNetworkImage(
                                  imageUrl: currentImageUrl!,
                                  fit: BoxFit.cover,
                                  errorWidget: (context, url, error) => Image.network(
                                    "https://www.w3schools.com/howto/img_avatar.png",
                                    fit: BoxFit.cover,
                                  ),
                                )
                                    : Image.network(
                                  "https://www.w3schools.com/howto/img_avatar.png",
                                  fit: BoxFit.cover,
                                )),
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              padding: EdgeInsets.all(8.r),
                              decoration: const BoxDecoration(
                                color: AppColors.primaryColor,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.camera_alt,
                                color: Colors.white,
                                size: 20.r,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 30.h),


                    // Form Fields
                    _buildFieldLabel(language.full_name),
                    CustomTextField(
                      hintText: language.full_name,
                      controller: nameController,
                      prefixIcon: const Icon(Icons.person_outline, color: Colors.grey),
                      borderRadius: 10.r,
                      borderColor: Colors.grey.shade200,
                    ),
                    SizedBox(height: 20.h),

                    _buildFieldLabel(language.phone_number),
                    CustomTextField(
                      hintText: language.phone_number,
                      controller: phoneController,
                      keyboardType: TextInputType.phone,
                      prefixIcon: IntrinsicWidth(
                        child: Row(
                          children: [
                            SizedBox(width: 12.w),
                            Text("+20", style: AppStyles.styleRegular14(context).copyWith(color: Colors.grey)),
                            const Icon(Icons.keyboard_arrow_down, color: Colors.grey, size: 18),
                            SizedBox(
                              height: 20.h,
                              child: VerticalDivider(width: 20.w, color: Colors.grey.shade300),
                            ),
                          ],
                        ),
                      ),
                      borderRadius: 10.r,
                      borderColor: Colors.grey.shade200,
                    ),
                    SizedBox(height: 20.h),

                    _buildFieldLabel(language.email),
                    CustomTextField(
                      hintText: language.email,
                      controller: emailController,
                      keyboardType: TextInputType.emailAddress,
                      prefixIcon: const Icon(Icons.email_outlined, color: Colors.grey),
                      borderRadius: 10.r,
                      borderColor: Colors.grey.shade200,
                    ),
                    SizedBox(height: 50.h),
                    BlocConsumer<SettingsCubit, SettingsState>(
                      listener: (context, state) {
                        if (state is ProfileUpdateSuccess) {
                          SuccessDialog.show(
                            context,
                            title: language.successful,
                            content: Text(state.message),
                            onClose: () {
                              NavigationHelper.goBack();
                            },
                          );
                        } else if (state is ProfileUpdateError) {
                          ErrorDialog.show(
                            context,
                            message: state.message,
                          );
                        }
                      },
                      builder: (context, state) {
                        return SizedBox(
                          width: double.infinity,
                          height: 50.h,
                          child: ElevatedButton(
                            onPressed: state is ProfileUpdateLoading
                                ? null
                                : () {
                              context.read<SettingsCubit>().updateProfile(
                                name: nameController.text,
                                email: emailController.text,
                                phone: phoneController.text,
                                imagePath: selectedImage?.path,
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primaryColor,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10.r),
                              ),
                            ),
                            child: state is ProfileUpdateLoading
                                ? const CircularProgressIndicator(color: Colors.white)
                                : Text(
                              language.confirm,
                              style: AppStyles.styleBold16(context).copyWith(color: Colors.white),
                            ),
                          ),
                        );
                      },
                    ),
                    SizedBox(height: 30.h),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFieldLabel(String label) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(bottom: 8.h),
      child: Text(
        label,
        style: AppStyles.styleMedium16(context).copyWith(
          color: AppColors.offBlackColor,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    super.dispose();
  }
}
