import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fayouma/core/logger/talker.dart';
import 'package:fayouma/features/chat/chat_view.dart';
import 'package:fayouma/features/chat/users_list_view.dart';
import 'package:fayouma/features/registration/views/login_veiw.dart';
import 'package:fayouma/features/registration/views/sign_up_veiw.dart';
import 'package:flutter/material.dart';
import '../../app/app.dart';
import '../../features/bottom_nav_bar/bottom_nav_bar.dart';

import '../../features/registration/cubit/auth_cubit.dart';
import '../../features/registration/views/forgot_password_view.dart';
import '../../features/registration/views/reset_password_view.dart';
import '../../features/registration/views/select_role_view.dart';
import '../../features/registration/views/verify_otp_view.dart';
import '../../features/settings/cubit/settings_cubit.dart' show SettingsCubit;
import '../../features/settings/views/default_page_view.dart';
import '../../features/settings/views/edit_profile_view.dart';
import '../../features/settings/views/my_car_view.dart';
import '../../features/settings/views/settings_view.dart';
import '../../features/splash/presentation/views/on_boarding_view.dart';
import '../../features/splash/presentation/views/splash_view.dart';
import '../firebase/firebase.dart';
import '../manager/di/di_manager.dart';

part 'app_routes.dart';
part 'navigation_helper.dart';
