import 'package:fayouma/core/firebase/firebase.dart';
import 'package:fayouma/l10n/app_localizations.dart';
import 'package:fayouma/core/manager/di/di_manager.dart';
import 'package:fayouma/core/navigation/navigation.dart';
import 'package:fayouma/core/resources/app_colors.dart';
import 'package:fayouma/core/resources/images.dart';
import 'package:fayouma/core/states/error_dialog.dart';
import 'package:fayouma/core/states/loading_widget.dart';
import 'package:fayouma/core/states/success_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:fayouma/features/registration/data/country_model.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../cubit/auth_cubit.dart';

class SignUpView extends StatefulWidget {
  const SignUpView({super.key});

  @override
  State<SignUpView> createState() => _SignUpViewState();
}

class _SignUpViewState extends State<SignUpView> {
  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;

    final String role = args == 'driver' || args == 'user'
        ? args as String
        : 'user';

    return BlocProvider(
      create: (context) =>
          AuthCubit(getIt.get<IFirebaseAuth>(), getIt.get<IFirebaseStore>()),
      child: SignUpViewBody(role: role),
    );
  }
}

class SignUpViewBody extends StatefulWidget {
  final String role;

  const SignUpViewBody({
    super.key,
    required this.role,
  });

  @override
  State<SignUpViewBody> createState() => _SignUpViewBodyState();
}

class _SignUpViewBodyState extends State<SignUpViewBody> {
  final TextEditingController fullNameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  bool _isPickingImage = false;
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
  TextEditingController();

  final TextEditingController drivingLicenseController =
  TextEditingController();
  final TextEditingController carLicenseController = TextEditingController();
  final TextEditingController personalCardController = TextEditingController();
  final TextEditingController carPhotoController = TextEditingController();

  String? drivingLicensePath;
  String? carLicensePath;
  String? personalCardPath;
  String? carPhotoPath;

  CountryModel selectedCountry = countries[0];

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  bool isVisible = false;
  bool isConfirmVisible = false;

  @override
  Widget build(BuildContext context) {
    final bool isDriver = widget.role == 'driver';
    final language = AppLocalizations.of(context)!;

    return Scaffold(
      body: Stack(
        children: [
          // Background Image
          Positioned.fill(
            child: Image.asset(
              AppImages.pngs.loginBg,
              fit: BoxFit.cover,
            ),
          ),
          // Content
          SafeArea(
            child: BlocConsumer<AuthCubit, AuthState>(
              listener: (context, state) {
                if (state is AuthSignedIn) {
                  SuccessDialog.show(
                    context,
                    title: language.successful,
                    autoDismissDuration: const Duration(seconds: 3),
                    content: Text(
                      language.registration_success_desc,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: Colors.grey,
                        fontFamily: 'Cairo',
                      ),
                    ),
                    onClose: () {
                      if (widget.role == 'driver') {
                        NavigationHelper.navigateTo(
                          AppRoute.LOGIN,
                          clean: true,
                        );
                      } else {
                        NavigationHelper.navigateTo(
                          AppRoute.BOTTOM_NAV_BAR,
                          clean: true,
                        );
                      }
                    },
                  );
                } else if (state is AuthError) {
                  ErrorDialog.show(context, message: state.message);
                }
              },
              builder: (context, state) {
                return Column(
                  children: [
                    // Padding(
                    //   padding: EdgeInsets.symmetric(horizontal: 16.w,),
                    //   child: Align(
                    //     alignment: AlignmentDirectional.centerStart,
                    //     child: IconButton(
                    //       icon: Icon(Icons.arrow_back, color: AppColors.primaryColor, size: 28.sp),
                    //       onPressed: () => Navigator.pop(context),
                    //     ),
                    //   ),
                    // ),
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          children: [
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 24.w),
                              child: Form(
                                key: formKey,
                                child: Column(
                                  children: [
                                    Image.asset(
                                      AppImages.pngs.logo,
                                      height: 120.h,
                                      fit: BoxFit.contain,
                                    ),
                                    SizedBox(height: 16.h),
                                    Text(
                                      language.create_your_account,
                                      style: TextStyle(
                                        fontSize: 22.sp,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.primaryColor,
                                      ),
                                    ),
                                    Text(
                                      language.join_sanctuary,
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        color: Colors.black54,
                                      ),
                                    ),
                                    SizedBox(height: 32.h),

                                    _buildTextField(
                                      controller: fullNameController,
                                      hintText: language.full_name,
                                      icon: Icons.person_outline,
                                    ),
                                    SizedBox(height: 16.h),

                                    _buildTextField(
                                      controller: emailController,
                                      hintText: language.email_address,
                                      icon: Icons.email_outlined,
                                      keyboardType: TextInputType.emailAddress,
                                    ),
                                    SizedBox(height: 16.h),

                                    _buildPhoneField(),
                                    SizedBox(height: 16.h),

                                    _buildTextField(
                                      controller: passwordController,
                                      hintText: language.password,
                                      icon: Icons.lock_outline,
                                      obscureText: !isVisible,
                                      suffixIcon: IconButton(
                                        icon: Icon(
                                          isVisible ? Icons.visibility : Icons.visibility_off,
                                          color: Colors.grey,
                                        ),
                                        onPressed: () => setState(() => isVisible = !isVisible),
                                      ),
                                    ),
                                    SizedBox(height: 16.h),

                                    _buildTextField(
                                      controller: confirmPasswordController,
                                      hintText: language.confirm_password_label,
                                      icon: Icons.lock_outline,
                                      obscureText: !isConfirmVisible,
                                      suffixIcon: IconButton(
                                        icon: Icon(
                                          isConfirmVisible ? Icons.visibility : Icons.visibility_off,
                                          color: Colors.grey,
                                        ),
                                        onPressed: () => setState(() => isConfirmVisible = !isConfirmVisible),
                                      ),
                                    ),



                                    SizedBox(height: 30.h),

                                    if (state is AuthLoading)
                                      const LoadingWidget()
                                    else
                                      _buildSubmitButton(language.create_account),

                                    SizedBox(height: 14.h),

                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          language.already_have_account,
                                          style: TextStyle(
                                            color: AppColors.offBlackColor,
                                            fontSize: 14.sp,
                                          ),
                                        ),
                                        SizedBox(width: 10.w),
                                        GestureDetector(
                                          onTap: () => NavigationHelper.navigateTo(AppRoute.LOGIN, clean: true),
                                          child: Text(
                                            language.log_in,
                                            style: TextStyle(
                                              color: AppColors.white,
                                              fontSize: 14.sp,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    required IconData icon,
    bool obscureText = false,
    TextInputType? keyboardType,
    Widget? suffixIcon,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(15.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: CustomTextField(
        controller: controller,
        hintText: hintText,
        obscureText: obscureText,
        keyboardType: keyboardType ?? TextInputType.text,
        prefixIcon: Icon(icon, color: Colors.grey, size: 22.sp),
        suffixIcon: suffixIcon,
        borderRadius: 15.r,
        borderColor: Colors.transparent,
        fillColor: Colors.transparent,
      ),
    );
  }

  Widget _buildPhoneField() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(15.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: _showCountryPicker,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w),
              child: Row(
                children: [
                  Text(selectedCountry.flag, style: TextStyle(fontSize: 20.sp)),
                  Icon(Icons.keyboard_arrow_down, color: Colors.grey, size: 18.sp),
                  SizedBox(width: 8.w),
                  Container(width: 1, height: 24.h, color: Colors.grey.shade300),
                ],
              ),
            ),
          ),
          Expanded(
            child: CustomTextField(
              controller: phoneController,
              hintText: AppLocalizations.of(context)!.phone_number,
              keyboardType: TextInputType.phone,
              borderRadius: 15.r,
              borderColor: Colors.transparent,
              fillColor: Colors.transparent,
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildSubmitButton(String text) {
    return Container(
      width: double.infinity,
      height: 56.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.r),
        color: AppColors.primaryColor,
      ),
      child: ElevatedButton(
        onPressed: _signUp,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28.r)),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
            color: AppColors.white,
          ),
        ),
      ),
    );
  }

  void _showCountryPicker() {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20.r))),
      builder: (context) {
        return Container(
          padding: EdgeInsets.all(20.r),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                AppLocalizations.of(context)!.select_country,
                style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, fontFamily: 'Cairo'),
              ),
              SizedBox(height: 20.h),
              Expanded(
                child: ListView.separated(
                  itemCount: countries.length,
                  separatorBuilder: (context, index) => const Divider(),
                  itemBuilder: (context, index) {
                    final country = countries[index];
                    return ListTile(
                      leading: Text(country.flag, style: TextStyle(fontSize: 24.sp)),
                      title: Text(country.name, style: TextStyle(fontFamily: 'Cairo')),
                      trailing: Text(country.code),
                      onTap: () {
                        setState(() => selectedCountry = country);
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


  void _signUp() {
    if (formKey.currentState?.validate() ?? false) {
      final name = fullNameController.text.trim();
      final email = emailController.text.trim();
      final password = passwordController.text.trim();
      final phone = "${selectedCountry.code}${phoneController.text.trim()}";
      context.read<AuthCubit>().register(
        name: name,
        email: email,
        password: password,
        phone: phone,
        type: widget.role,
        carImg: carPhotoPath,
        carLicense: carLicensePath,
        drivingLicense: drivingLicensePath,
        personalCard: personalCardPath,
      );
    }
  }

  @override
  void dispose() {
    fullNameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    drivingLicenseController.dispose();
    carLicenseController.dispose();
    personalCardController.dispose();
    carPhotoController.dispose();
    super.dispose();
  }
}
