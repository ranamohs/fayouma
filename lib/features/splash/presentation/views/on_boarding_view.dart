import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_svg/svg.dart' as Assets;
import 'package:fayouma/core/navigation/navigation.dart';
import 'package:fayouma/core/resources/app_colors.dart';

import '../../../../core/resources/images.dart';
import '../../../../l10n/app_localizations.dart';

class OnBoardingView extends StatefulWidget {
  const OnBoardingView({super.key});

  @override
  State<OnBoardingView> createState() => _OnBoardingViewState();
}

class _OnBoardingViewState extends State<OnBoardingView> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final language = AppLocalizations.of(context)!;
    final List<OnBoardingData> pages = [
      OnBoardingData(
        image:  AppImages.svgs.boarding1,
        title: language.boarding_title1,
        description: language.boarding_desc1,
      ),
      OnBoardingData(
        image:  AppImages.svgs.boarding2,
        title: language.boarding_title2,
        description: language.boarding_desc2,
      ),
      OnBoardingData(
        image:  AppImages.svgs.boarding3,
        title: language.boarding_title3,
        description: language.boarding_desc3,
      ),
    ];

    return Scaffold(
      backgroundColor: AppColors.scaffold,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: pages.length,
                onPageChanged: (index) {
                  setState(() {
                    _currentIndex = index;
                  });
                },
                itemBuilder: (context, index) {
                  return _OnBoardingPage(data: pages[index]);
                },
              ),
            ),
            _buildFooter(pages.length),
          ],
        ),
      ),
    );
  }

  Widget _buildFooter(int totalPages) {
    final language = AppLocalizations.of(context)!;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 32.h),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              totalPages,
                  (index) => _dot(isActive: _currentIndex == index),
            ),
          ),
          SizedBox(height: 60.h),
          Row(
            mainAxisAlignment: _currentIndex == totalPages - 1
                ? MainAxisAlignment.end
                : MainAxisAlignment.spaceBetween,
            children: [
              if (_currentIndex < totalPages - 1)
                GestureDetector(
                  onTap: () {
                    NavigationHelper.navigateTo(AppRoute.LOGIN, clean: true);
                  },
                  child: _button(
                    title: language.skip,
                    backgroundColor: Colors.white,
                    textColor: const Color(0xffA7A7A7),
                    shadowColor: Colors.black.withOpacity(0.2),
                  ),
                ),
              GestureDetector(
                onTap: () {
                  if (_currentIndex < totalPages - 1) {
                    _pageController.nextPage(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    );
                  } else {
                    NavigationHelper.navigateTo(AppRoute.LOGIN, clean: true);
                  }
                },
                child: _button(
                  title: language.next,
                  backgroundColor: const Color(0xff162D4B),
                  textColor: Colors.white,
                  shadowColor: const Color(0xff162D4B).withOpacity(0.4),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _dot({required bool isActive}) {
    return Container(
      width: 8.w,
      height: 8.w,
      margin: EdgeInsets.symmetric(horizontal: 7.w),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isActive ? const Color(0xff162D4B) : const Color(0xffD8D8D8),
      ),
    );
  }

  Widget _button({
    required String title,
    required Color backgroundColor,
    required Color textColor,
    required Color shadowColor,
  }) {
    return Container(
      width: 116.w,
      height: 35.h,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(9.r),
        boxShadow: [
          BoxShadow(
            color: shadowColor,
            blurRadius: 8,
            offset: const Offset(3, 4),
          ),
        ],
      ),
      child: Center(
        child: Text(
          title,
          style: TextStyle(
            fontSize: 11.sp,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.2,
            color: textColor,
          ),
        ),
      ),
    );
  }
}

class _OnBoardingPage extends StatelessWidget {
  final OnBoardingData data;

  const _OnBoardingPage({required this.data});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Column(
        children: [
          SizedBox(height: 80.h),
          SvgPicture.asset(
            data.image,
            height: 235.h,
            width: 340.w,
            fit: BoxFit.contain,
          ),
          SizedBox(height: 80.h),
          Text(
            data.title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w800,
              color: const Color(0xff3D5873),
              height: 1.2,
            ),
          ),
          SizedBox(height: 12.h),
          Text(
            data.description,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 10.sp,
              fontWeight: FontWeight.w700,
              color: const Color(0xffC1C5CE),
              height: 1.7,
            ),
          ),
        ],
      ),
    );
  }
}

class OnBoardingData {
  final String image;
  final String title;
  final String description;

  OnBoardingData({
    required this.image,
    required this.title,
    required this.description,
  });
}
