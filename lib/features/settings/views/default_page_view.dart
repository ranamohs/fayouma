import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_widget_from_html_core/flutter_widget_from_html_core.dart';
import 'package:fayouma/core/resources/app_colors.dart';
import 'package:fayouma/core/resources/app_styles.dart';
import 'package:fayouma/features/settings/cubit/settings_cubit.dart';
import 'package:fayouma/core/navigation/navigation.dart';
import 'package:fayouma/l10n/app_localizations.dart';

import '../../../core/resources/images.dart';

class DefaultPageView extends StatefulWidget {
  final String pageName;
  final String title;

  const DefaultPageView({
    super.key,
    required this.pageName,
    required this.title,
  });

  @override
  State<DefaultPageView> createState() => _DefaultPageViewState();
}

class _DefaultPageViewState extends State<DefaultPageView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final languageCode = Localizations.localeOf(context).languageCode;
      context.read<SettingsCubit>().fetchDefaultPage(widget.pageName, languageCode);
    });
  }

  @override
  Widget build(BuildContext context) {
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
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
            onPressed: () => NavigationHelper.goBack(),
          ),
          title: Text(
            widget.title,
            style: AppStyles.styleBold20(context).copyWith(color: Colors.white),
          ),
          actions: [
            Icon(
              _getPageIcon(widget.pageName),
              size: 25.r,
              color: AppColors.white,
            )
          ],

        ),
        body: BlocBuilder<SettingsCubit, SettingsState>(
          builder: (context, state) {
            if (state is DefaultPageLoading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is DefaultPageSuccess) {
              return SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 30.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    HtmlWidget(
                      state.data.body,
                      textStyle: AppStyles.styleMedium16(context).copyWith(
                        color: AppColors.offBlackColor,
                        height: 1.6,
                      ),
                    ),
                    SizedBox(height: 50.h),
                  ],
                ),
              );
            } else if (state is DefaultPageError) {
              return Center(
                child: Padding(
                  padding: EdgeInsets.all(24.w),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error_outline, size: 60.r, color: Colors.red),
                      SizedBox(height: 16.h),
                      Text(
                        state.message,
                        textAlign: TextAlign.center,
                        style: AppStyles.styleMedium16(context),
                      ),
                      SizedBox(height: 16.h),
                      ElevatedButton(
                        onPressed: () {
                          final languageCode = Localizations.localeOf(context).languageCode;
                          context.read<SettingsCubit>().fetchDefaultPage(widget.pageName, languageCode);
                        },
                        child: Text(AppLocalizations.of(context)!.retry),
                      ),
                    ],
                  ),
                ),
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  IconData _getPageIcon(String pageName) {
    switch (pageName) {
      case 'privacy-policy':
        return Icons.privacy_tip_outlined;
      case 'about-us':
        return Icons.info_outline;
      case 'terms-and-conditions':
        return Icons.description_outlined;
      default:
        return Icons.article_outlined;
    }
  }
}
