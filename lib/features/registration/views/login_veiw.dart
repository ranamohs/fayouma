import 'package:flutter_svg/svg.dart';
import 'package:fayouma/l10n/app_localizations.dart';
import 'package:fayouma/core/firebase/firebase.dart';
import 'package:fayouma/core/manager/di/di_manager.dart';
import 'package:fayouma/core/navigation/navigation.dart';
import 'package:fayouma/core/states/loading_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fayouma/features/registration/data/country_model.dart';

import '../../../core/resources/app_colors.dart';
import '../../../core/resources/images.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/states/error_dialog.dart';
import '../cubit/auth_cubit.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          AuthCubit(getIt.get<IFirebaseAuth>(), getIt.get<IFirebaseStore>()),
      child: const LoginViewBody(),
    );
  }
}

class LoginViewBody extends StatefulWidget {
  const LoginViewBody({super.key});

  @override
  State<LoginViewBody> createState() => _LoginViewBodyState();
}

class _LoginViewBodyState extends State<LoginViewBody> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final FocusNode emailFocusNode = FocusNode();
  final FocusNode passwordFocusNode = FocusNode();
  bool isVisible = false;
  CountryModel selectedCountry = countries[0];

  void _showCountryPicker() {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (context) {
        return Container(
          padding: EdgeInsets.all(20.r),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    AppLocalizations.of(context)!.select_country,
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryColor,
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Icon(Icons.keyboard_arrow_down, color: AppColors.primaryColor, size: 24.sp),
                ],
              ),
              SizedBox(height: 20.h),
              Expanded(
                child: ListView.separated(
                  itemCount: countries.length,
                  separatorBuilder: (context, index) => Divider(color: Colors.grey[200]),
                  itemBuilder: (context, index) {
                    final country = countries[index];
                    return ListTile(
                      leading: Text(
                        country.flag,
                        style: TextStyle(
                          fontSize: 24.sp,
                          fontFamily: null,
                        ),
                      ),
                      title: Text(country.name, style: TextStyle(fontSize: 16.sp)),
                      trailing: Text(country.code, style: TextStyle(fontSize: 14.sp, color: Colors.grey)),
                      onTap: () {
                        setState(() {
                          selectedCountry = country;
                        });
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: Container(
            color: Colors.white,
            child: SvgPicture.asset(
              AppImages.svgs.loginBg,
              fit: BoxFit.cover,
            ),
          ),
        ),
        Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            child: BlocConsumer<AuthCubit, AuthState>(
              listener: (context, state) {
                if (state is AuthSignedIn) {
                  NavigationHelper.navigateTo(
                    AppRoute.BOTTOM_NAV_BAR,
                    clean: true,
                  );
                } else if (state is AuthError) {
                  ErrorDialog.show(context, message: state.message);
                }
              },
              builder: (context, state) {
                return SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(height: 30.h),
                      Image.asset(
                        AppImages.pngs.logoImage,
                        height: 280.h,
                        fit: BoxFit.contain,
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 24.w),
                        child: Form(
                          key: formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(height: 32.h),
                              Text(
                                AppLocalizations.of(context)!.phone_number,
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w500,
                                  color: const Color(0xff616161),
                                ),
                              ),
                              SizedBox(height: 10.h),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  GestureDetector(
                                    onTap: _showCountryPicker,
                                    child: IntrinsicWidth(
                                      child: Container(
                                        height: 46.h,
                                        padding: EdgeInsets.symmetric(horizontal: 10.w),
                                        decoration: BoxDecoration(
                                          border: Border.all(color: const Color(0xffE0E0E0)),
                                          borderRadius: BorderRadius.circular(8.r),
                                          color: Colors.white.withOpacity(0.8),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Text(
                                              selectedCountry.flag,
                                              style: TextStyle(
                                                fontSize: 22.sp,
                                                fontFamily: null,
                                              ),
                                            ),
                                            SizedBox(width: 4.w),
                                            Icon(Icons.keyboard_arrow_down, color: const Color(0xff9E9E9E), size: 18.sp),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 12.w),
                                  Expanded(
                                    child: CustomTextField(
                                      hintText: AppLocalizations.of(context)!.phone_number,
                                      controller: emailController,
                                      keyboardType: TextInputType.phone,
                                      textInputAction: TextInputAction.next,
                                      focusNode: emailFocusNode,
                                      onFieldSubmitted: (_) {
                                        FocusScope.of(context).requestFocus(passwordFocusNode);
                                      },
                                      borderColor: const Color(0xffE0E0E0),
                                      borderRadius: 8.r,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 24.h),
                              Text(
                                AppLocalizations.of(context)!.password,
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w500,
                                  color: const Color(0xff616161),
                                ),
                              ),
                              SizedBox(height: 10.h),
                              CustomTextField(
                                hintText: AppLocalizations.of(context)!.enter_password,
                                controller: passwordController,
                                obscureText: !isVisible,
                                textInputAction: TextInputAction.done,
                                focusNode: passwordFocusNode,
                                onFieldSubmitted: (_) => _login(),
                                borderColor: const Color(0xffE0E0E0),
                                borderRadius: 8.r,
                                prefixIcon: Icon(
                                  Icons.lock_outline_rounded,
                                  color: const Color(0xff9E9E9E),
                                  size: 22.sp,
                                ),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    isVisible
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                    color: const Color(0xff9E9E9E),
                                    size: 22.sp,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      isVisible = !isVisible;
                                    });
                                  },
                                ),
                              ),
                              SizedBox(height: 20.h),
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton(
                                  onPressed: () {
                                    NavigationHelper.navigateTo(AppRoute.FORGET_PASSWORD);
                                  },
                                  style: TextButton.styleFrom(
                                    padding: EdgeInsets.zero,
                                    minimumSize: Size.zero,
                                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  child: Text(
                                    AppLocalizations.of(context)!.forgot_password_question,
                                    style: TextStyle(
                                      fontSize: 12.sp,
                                      fontWeight: FontWeight.w500,
                                      color: const Color(0xff616161),
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(height: 60.h),
                              if (state is AuthLoading)
                                const Center(child: LoadingWidget())
                              else
                                Container(
                                  width: double.infinity,
                                  height: 58.h,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12.r),
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColors.primaryColor.withOpacity(0.4),
                                        blurRadius: 20,
                                        spreadRadius: 1,
                                        offset: const Offset(0, 8),
                                      ),
                                    ],
                                  ),
                                  child: ElevatedButton(
                                    onPressed: _login,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.primaryColor,
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12.r),
                                      ),
                                      elevation: 0,
                                    ),
                                    child: Text(
                                      AppLocalizations.of(context)!.login,
                                      style: TextStyle(
                                        fontSize: 16.sp,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                  ),
                                ),
                              SizedBox(height: 24.h),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    AppLocalizations.of(context)!.dont_have_account,
                                    style: TextStyle(
                                      fontSize: 12.sp,
                                      color: const Color(0xff616161),
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () {
                                      NavigationHelper.navigateTo(AppRoute.SELECT_ROLE);

                                    },
                                    child: Text(
                                      AppLocalizations.of(context)!.create_account,
                                      style: TextStyle(
                                        fontSize: 12.sp,
                                        fontWeight: FontWeight.w700,
                                        color:AppColors.primaryColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 40.h),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  void _login() {
    if (formKey.currentState?.validate() ?? false) {
      final phone = emailController.text.trim();
      final password = passwordController.text.trim();
      final fullPhone = "${selectedCountry.code}$phone";
      context.read<AuthCubit>().login(fullPhone, password);
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    emailFocusNode.dispose();
    passwordFocusNode.dispose();
    super.dispose();
  }
}
