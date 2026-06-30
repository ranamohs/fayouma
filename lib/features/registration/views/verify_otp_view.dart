import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fayouma/core/helper/utils/dialog_util.dart';
import 'package:fayouma/features/registration/cubit/auth_cubit.dart';
import 'package:fayouma/l10n/app_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fayouma/core/navigation/navigation.dart';
import 'package:fayouma/core/resources/app_colors.dart';
import 'package:fayouma/core/resources/images.dart';
import 'package:flutter_svg/flutter_svg.dart';

class VerifyOtpView extends StatefulWidget {
  final String email;
  const VerifyOtpView({super.key, required this.email});

  @override
  State<VerifyOtpView> createState() => _VerifyOtpViewState();
}

class _VerifyOtpViewState extends State<VerifyOtpView> {
  final TextEditingController otpController = TextEditingController();
  final FocusNode focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    // Auto focus on start
    WidgetsBinding.instance.addPostFrameCallback((_) {
      focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    otpController.dispose();
    focusNode.dispose();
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

        if (state is AuthCodeSent) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(language.otp_sent_successfully)),
          );
        }

        if (state is AuthError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message)),
          );
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.black),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          body: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: Column(
                children: [
                  SizedBox(height: 20.h),
                  Center(
                    child: SvgPicture.asset(
                      AppImages.svgs.otpPassword,
                      height: 200.h,
                    ),
                  ),
                  SizedBox(height: 32.h),
                  Text(
                    AppLocalizations.of(context)!.enter_otp,
                    style: TextStyle(
                      fontSize: 24.sp,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryColor,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: Text(
                      AppLocalizations.of(context)!.forgot_password_desc,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: Colors.grey.withOpacity(0.7),
                      ),
                    ),
                  ),
                  SizedBox(height: 40.h),
                  GestureDetector(
                    onTap: () {
                      focusNode.requestFocus();
                    },
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: List.generate(6, (index) {
                            String char = "";
                            if (otpController.text.length > index) {
                              char = otpController.text[index];
                            }

                            // Highlight logic
                            bool isFocused = otpController.text.length == index;
                            if (index == 5 && otpController.text.length == 6) {
                              isFocused = true;
                            }

                            return Container(
                              width: 45.w,
                              height: 50.h,
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: isFocused
                                      ? AppColors.primaryColor
                                      : Colors.blue.withOpacity(0.3),
                                  width: isFocused ? 2 : 1,
                                ),
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                              child: Center(
                                child: Text(
                                  char,
                                  style: TextStyle(
                                    fontSize: 20.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),
                        // Hidden text field to capture input and paste
                        SizedBox(
                          height: 50.h,
                          child: Opacity(
                            opacity: 0,
                            child: TextField(
                              controller: otpController,
                              focusNode: focusNode,
                              keyboardType: TextInputType.number,
                              maxLength: 6,
                              onChanged: (value) {
                                setState(() {});
                                if (value.length == 6) {
                                  // Optional: automatically trigger verification or just let user click the button
                                }
                              },
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              decoration: const InputDecoration(
                                counterText: "",
                                border: InputBorder.none,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 40.h),
                  SizedBox(
                    width: double.infinity,
                    height: 56.h,
                    child: ElevatedButton(
                      onPressed: () {
                        if (otpController.text.length == 6) {
                          NavigationHelper.navigateTo(
                            AppRoute.RESET_PASSWORD,
                            arguments: {
                              'email': widget.email,
                              'code': otpController.text,
                            },
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                                content: Text(language.please_enter_full_code)),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                      ),
                      child:  Text(
                        language.confirm,
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 24.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(language.didnt_receive_code),
                      GestureDetector(
                        onTap: () {
                          context
                              .read<AuthCubit>()
                              .sendVerificationCode(widget.email);
                        },
                        child: Text(
                          language.resend_code,
                          style: const TextStyle(
                            color: AppColors.primaryColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
