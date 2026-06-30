import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fayouma/core/helper/utils/dialog_util.dart';
import 'package:fayouma/features/registration/cubit/auth_cubit.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:fayouma/core/navigation/navigation.dart';
import 'package:fayouma/core/resources/app_colors.dart';
import 'package:fayouma/core/resources/images.dart';
import 'package:fayouma/core/widgets/custom_text_field.dart';
import 'package:fayouma/core/states/success_dialog.dart';

import '../../../l10n/app_localizations.dart';

class ResetPasswordView extends StatefulWidget {
  final String email;
  final String code;
  const ResetPasswordView({super.key, required this.email, required this.code});

  @override
  State<ResetPasswordView> createState() => _ResetPasswordViewState();
}

class _ResetPasswordViewState extends State<ResetPasswordView> {
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();
  bool isPasswordVisible = false;
  bool isConfirmPasswordVisible = false;

  @override
  void dispose() {
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final language = AppLocalizations.of(context)!;
    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthLoading) {
          DialogUtil.showLoadingDialog("Loading...");
        } else {
          DialogUtil.hideLoadingDialog();
        }

        if (state is AuthPasswordResetSuccess) {
          _showSuccessDialog(context);
        }

        if (state is AuthError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message)),
          );
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.scaffold,
          appBar: AppBar(
            backgroundColor: AppColors.scaffold,
            elevation: 0,
            leading: IconButton(
              icon:
              const Icon(Icons.arrow_back_ios, color: AppColors.primaryColor),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          body: GestureDetector(
            onTap: () => FocusScope.of(context).unfocus(),
            child: SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: SvgPicture.asset(
                        AppImages.svgs.updatePassword,
                        height: 200.h,
                      ),
                    ),
                    SizedBox(height: 32.h),
                    Center(
                      child: Text(
                        language.reset_password,
                        style: TextStyle(
                          fontSize: 24.sp,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryColor,
                        ),
                      ),
                    ),
                    SizedBox(height: 12.h),
                    Center(
                      child: Text(
                        language.forgot_password_desc,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: Colors.grey.withOpacity(0.7),
                        ),
                      ),
                    ),
                    SizedBox(height: 40.h),
                    Text(
                      language.new_password,
                      style: TextStyle(fontSize: 12.sp, color: Colors.grey),
                    ),
                    SizedBox(height: 8.h),
                    CustomTextField(
                      hintText: '*****',
                      controller: passwordController,
                      obscureText: !isPasswordVisible,
                      prefixIcon:
                      Icon(Icons.lock_outline, size: 20.sp, color: Colors.grey),
                      suffixIcon: IconButton(
                        icon: Icon(
                          isPasswordVisible ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                          size: 20.sp,
                          color: Colors.grey,
                        ),
                        onPressed: () {
                          setState(() {
                            isPasswordVisible = !isPasswordVisible;
                          });
                        },
                      ),
                      borderRadius: 12.r,
                      borderColor: Colors.blue.withOpacity(0.3),
                    ),
                    SizedBox(height: 24.h),
                    Text(
                      language.confirm_password,
                      style: TextStyle(fontSize: 12.sp, color: Colors.grey),
                    ),
                    SizedBox(height: 8.h),
                    CustomTextField(
                      hintText: '*****',
                      controller: confirmPasswordController,
                      obscureText: !isConfirmPasswordVisible,
                      prefixIcon:
                      Icon(Icons.lock_outline, size: 20.sp, color: Colors.grey),
                      suffixIcon: IconButton(
                        icon: Icon(
                          isConfirmPasswordVisible ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                          size: 20.sp,
                          color: Colors.grey,
                        ),
                        onPressed: () {
                          setState(() {
                            isConfirmPasswordVisible = !isConfirmPasswordVisible;
                          });
                        },
                      ),
                      borderRadius: 12.r,
                      borderColor: Colors.blue.withOpacity(0.3),
                    ),
                    SizedBox(height: 40.h),
                    SizedBox(
                      width: double.infinity,
                      height: 56.h,
                      child: ElevatedButton(
                        onPressed: () {
                          if (passwordController.text.isNotEmpty &&
                              confirmPasswordController.text.isNotEmpty) {
                            if (passwordController.text ==
                                confirmPasswordController.text) {
                              context.read<AuthCubit>().resetPassword(
                                email: widget.email,
                                code: widget.code,
                                password: passwordController.text,
                                passwordConfirmation:
                                confirmPasswordController.text,
                              );
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                    content: Text(language.passwords_dont_match)),
                              );
                            }
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(language.please_fill_all_fields)),
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                        ),
                        child: Text(
                          language.password_changed,
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _showSuccessDialog(BuildContext context) {
    SuccessDialog.showPasswordResetSuccess(
      context,
      onClose: () {
        NavigationHelper.navigateTo(AppRoute.LOGIN, clean: true);
      },
    ).then((_) {
      if (mounted) {
        NavigationHelper.navigateTo(AppRoute.LOGIN, clean: true);
      }
    });

    // Auto close after 2 seconds
    Future.delayed(const Duration(seconds: 2), () {
      if (context.mounted) {
        Navigator.of(context, rootNavigator: true).pop();
      }
    });
  }
}
