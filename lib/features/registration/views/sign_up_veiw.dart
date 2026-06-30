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
import 'package:flutter_svg/flutter_svg.dart';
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

    return Scaffold(
      backgroundColor: AppColors.scaffold,
      body: SafeArea(
        top: false,
        child: BlocConsumer<AuthCubit, AuthState>(
          listener: (context, state) {
            if (state is AuthSignedIn) {
              SuccessDialog.show(
                context,
                title: AppLocalizations.of(context)!.successful,
                autoDismissDuration: const Duration(seconds: 3),
                content: Text(
                  AppLocalizations.of(context)!.registration_success_desc,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: Colors.grey,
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
            return SingleChildScrollView(
              child: Column(
                children: [
                  SizedBox(
                    height: 300.h,
                    width: double.infinity,
                    child: SvgPicture.asset(
                      AppImages.svgs.signup,
                      fit: BoxFit.cover,
                    ),
                  ),

                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24.w),
                    child: Form(
                      key: formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: 24.h),

                          _buildLabel(AppLocalizations.of(context)!.your_name),
                          CustomTextField(
                            hintText: AppLocalizations.of(context)!.full_name,
                            controller: fullNameController,
                            prefixIcon: Icon(
                              Icons.person_outline,
                              size: 22.sp,
                              color: Colors.grey,
                            ),
                            borderRadius: 8.r,
                            borderColor: Colors.grey.shade200,
                          ),

                          SizedBox(height: 16.h),

                          _buildLabel(AppLocalizations.of(context)!.email),
                          CustomTextField(
                            hintText: AppLocalizations.of(context)!.email_address,
                            controller: emailController,
                            keyboardType: TextInputType.emailAddress,
                            prefixIcon: Icon(
                              Icons.email_outlined,
                              size: 22.sp,
                              color: Colors.grey,
                            ),
                            borderRadius: 8.r,
                            borderColor: Colors.grey.shade200,
                          ),

                          SizedBox(height: 16.h),

                          _buildLabel(AppLocalizations.of(context)!.phone_number),
                          CustomTextField(
                            hintText: AppLocalizations.of(context)!.phone_number,
                            controller: phoneController,
                            keyboardType: TextInputType.phone,
                            prefixIcon: _buildCountryPicker(),
                            borderRadius: 8.r,
                            borderColor: Colors.grey.shade200,
                          ),

                          SizedBox(height: 16.h),

                          _buildLabel(AppLocalizations.of(context)!.password),
                          CustomTextField(
                            hintText: AppLocalizations.of(context)!.input_password,
                            controller: passwordController,
                            obscureText: !isVisible,
                            prefixIcon: Icon(
                              Icons.lock_outline,
                              size: 22.sp,
                              color: Colors.grey,
                            ),
                            suffixIcon: IconButton(
                              icon: Icon(
                                isVisible
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                                color: Colors.grey,
                                size: 22.sp,
                              ),
                              onPressed: () {
                                setState(() {
                                  isVisible = !isVisible;
                                });
                              },
                            ),
                            borderRadius: 8.r,
                            borderColor: Colors.grey.shade200,
                          ),

                          SizedBox(height: 16.h),

                          _buildLabel(AppLocalizations.of(context)!.confirm_password_label),
                          CustomTextField(
                            hintText: AppLocalizations.of(context)!.re_enter_password,
                            controller: confirmPasswordController,
                            obscureText: !isConfirmVisible,
                            prefixIcon: Icon(
                              Icons.lock_outline,
                              size: 22.sp,
                              color: Colors.grey,
                            ),
                            suffixIcon: IconButton(
                              icon: Icon(
                                isConfirmVisible
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                                color: Colors.grey,
                                size: 22.sp,
                              ),
                              onPressed: () {
                                setState(() {
                                  isConfirmVisible = !isConfirmVisible;
                                });
                              },
                            ),
                            borderRadius: 8.r,
                            borderColor: Colors.grey.shade200,
                          ),

                          if (isDriver) ...[
                            SizedBox(height: 24.h),

                            _buildLabel(AppLocalizations.of(context)!.driving_license),
                            _buildFileUploadField(
                              AppLocalizations.of(context)!.driving_license,
                              drivingLicenseController,
                              onTap: () => _pickImage('driving_license'),
                            ),

                            SizedBox(height: 16.h),

                            _buildLabel(AppLocalizations.of(context)!.car_license),
                            _buildFileUploadField(
                              AppLocalizations.of(context)!.car_license,
                              carLicenseController,
                              onTap: () => _pickImage('car_license'),
                            ),

                            SizedBox(height: 16.h),

                            _buildLabel(AppLocalizations.of(context)!.personal_card),
                            _buildFileUploadField(
                              AppLocalizations.of(context)!.personal_card,
                              personalCardController,
                              onTap: () => _pickImage('personal_card'),
                            ),

                            SizedBox(height: 16.h),

                            _buildLabel(AppLocalizations.of(context)!.car_photo),
                            _buildFileUploadField(
                              AppLocalizations.of(context)!.car_photo,
                              carPhotoController,
                              onTap: () => _pickImage('car_photo'),
                            ),
                          ],

                          SizedBox(height: 32.h),

                          if (state is AuthLoading)
                            const Center(child: LoadingWidget())
                          else
                            _buildSubmitButton(),

                          SizedBox(height: 24.h),

                          Center(
                            child: RichText(
                              text: TextSpan(
                                text: AppLocalizations.of(context)!.already_have_account,
                                style: TextStyle(
                                  color: Colors.black,
                                  fontSize: 14.sp,
                                ),
                                children: [
                                  WidgetSpan(
                                    child: GestureDetector(
                                      onTap: () {
                                        NavigationHelper.navigateTo(
                                          AppRoute.LOGIN,
                                          clean: true,
                                        );
                                      },
                                      child: Text(
                                        AppLocalizations.of(context)!.log_in,
                                        style: TextStyle(
                                          color: AppColors.primaryColor,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14.sp,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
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
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 14.sp,
          fontWeight: FontWeight.w500,
          color: Colors.black87,
        ),
      ),
    );
  }

  void _showCountryPicker() {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(20.r),
        ),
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
                  Icon(
                    Icons.keyboard_arrow_down,
                    color: AppColors.primaryColor,
                    size: 24.sp,
                  ),
                ],
              ),

              SizedBox(height: 20.h),

              Expanded(
                child: ListView.separated(
                  itemCount: countries.length,
                  separatorBuilder: (context, index) {
                    return Divider(color: Colors.grey[200]);
                  },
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
                      title: Text(
                        country.name,
                        style: TextStyle(fontSize: 16.sp),
                      ),
                      trailing: Text(
                        country.code,
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: Colors.grey,
                        ),
                      ),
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

  Widget _buildCountryPicker() {
    return GestureDetector(
      onTap: _showCountryPicker,
      child: IntrinsicWidth(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(width: 12.w),
            Text(
              selectedCountry.flag,
              style: TextStyle(
                fontSize: 20.sp,
                fontFamily: null,
              ),
            ),
            SizedBox(width: 4.w),
            Icon(
              Icons.keyboard_arrow_down,
              color: Colors.grey,
              size: 18.sp,
            ),
            SizedBox(
              height: 24.h,
              child: VerticalDivider(
                width: 24.w,
                color: Colors.grey.shade300,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFileUploadField(
      String hint,
      TextEditingController controller, {
        VoidCallback? onTap,
      }) {
    return GestureDetector(
      onTap: onTap,
      child: AbsorbPointer(
        child: CustomTextField(
          hintText: hint,
          controller: controller,
          readOnly: true,
          prefixIcon: Icon(
            Icons.person_outline,
            size: 22.sp,
            color: Colors.grey,
          ),
          suffixIcon: Icon(
            Icons.cloud_upload_outlined,
            color: Colors.grey,
            size: 22.sp,
          ),
          borderRadius: 8.r,
          borderColor: Colors.grey.shade200,
        ),
      ),
    );
  }

  Widget _buildSubmitButton() {
    return Container(
      width: double.infinity,
      height: 56.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryColor.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: _signUp,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryColor,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),
          elevation: 0,
        ),
        child: Text(
          AppLocalizations.of(context)!.sign_up,
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Future<void> _pickImage(String type) async {
    if (widget.role != 'driver') return;
    if (_isPickingImage) return;

    setState(() {
      _isPickingImage = true;
    });

    try {
      final ImagePicker picker = ImagePicker();

      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
      );

      if (image == null) return;

      setState(() {
        switch (type) {
          case 'driving_license':
            drivingLicensePath = image.path;
            drivingLicenseController.text = image.name;
            break;

          case 'car_license':
            carLicensePath = image.path;
            carLicenseController.text = image.name;
            break;

          case 'personal_card':
            personalCardPath = image.path;
            personalCardController.text = image.name;
            break;

          case 'car_photo':
            carPhotoPath = image.path;
            carPhotoController.text = image.name;
            break;
        }
      });
    } finally {
      if (mounted) {
        setState(() {
          _isPickingImage = false;
        });
      }
    }
  }

  void _signUp() {
    if (formKey.currentState?.validate() ?? false) {
      final name = fullNameController.text.trim();
      final email = emailController.text.trim();

      final password = passwordController.text.trim();

      final phone = "${selectedCountry.code}${phoneController.text.trim()}";

      final bool isDriver = widget.role == 'driver';

      context.read<AuthCubit>().register(
        name: name,
        email: email,
        password: password,
        phone: phone,
        type: widget.role,
        carImg: isDriver ? carPhotoPath : null,
        carLicense: isDriver ? carLicensePath : null,
        drivingLicense: isDriver ? drivingLicensePath : null,
        personalCard: isDriver ? personalCardPath : null,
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