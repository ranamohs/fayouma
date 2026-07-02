import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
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
        image: AppImages.pngs.boarding1,
        title: language.boarding_title1,
        description: language.boarding_desc1,
      ),
      OnBoardingData(
        image: AppImages.pngs.boarding2,
        title: language.boarding_title2,
        description: language.boarding_desc2,
      ),
      OnBoardingData(
        image: AppImages.pngs.boarding3,
        title: language.boarding_title3,
        description: language.boarding_desc3,
      ),
    ];

    return Scaffold(
      backgroundColor: AppColors.scaffold,
      body: Stack(
        children: [
          PageView.builder(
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
          // Positioned(
          //   top: MediaQuery.of(context).padding.top + 20.h,
          //   left: 0,
          //   right: 0,
          //   child: Column(
          //     children: [
          //       Image.asset(
          //         AppImages.pngs.logo,
          //         height: 100.h,
          //         fit: BoxFit.contain,
          //       ),
          //     ],
          //   ),
          // ),
          Positioned(
            top: MediaQuery.of(context).padding.top + -10.h,
            right: 14.w,
            child: TextButton(
              onPressed: () {
                NavigationHelper.navigateTo(AppRoute.LOGIN, clean: true);
              },
              child: Text(
                language.skip,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w700,

                ),
              ),
            ),
          ),
          Positioned(
            bottom: 40.h,
            left: 24.w,
            right: 24.w,
            child: _buildFooter(pages.length),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter(int totalPages) {
    final language = AppLocalizations.of(context)!;
    final isLastPage = _currentIndex == totalPages - 1;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(
            totalPages,
                (index) => _dot(isActive: _currentIndex == index),
          ),
        ),
        if (!isLastPage)
          GestureDetector(
            onTap: () {
              _pageController.nextPage(
                duration: const Duration(milliseconds: 800),
                curve: Curves.easeInOutQuart,
              );
            },
            child: Container(
              width: 50.w,
              height: 50.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.secondaryColor,
              ),
              child: const Icon(
                Icons.arrow_forward,
                color: Colors.white,
              ),
            ),
          )
        else
          GestureDetector(
            onTap: () {
              NavigationHelper.navigateTo(AppRoute.LOGIN, clean: true);
            },
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
              decoration: BoxDecoration(
                color: AppColors.secondaryColor,
                borderRadius: BorderRadius.circular(25.r),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    language.start_exploring,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Cairo',
                    ),
                  ),
                  SizedBox(width: 8.w),
                  const Icon(
                    Icons.arrow_forward,
                    color: Colors.white,
                    size: 18,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _dot({required bool isActive}) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: isActive ? 12.w : 8.w,
      height: 8.w,
      margin: EdgeInsets.symmetric(horizontal: 4.w),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(4.r),
        color: isActive ? AppColors.secondaryColor : Colors.white.withOpacity(0.5),
      ),
    );
  }
}

class _OnBoardingPage extends StatelessWidget {
  final OnBoardingData data;

  const _OnBoardingPage({required this.data});

  @override
  Widget build(BuildContext context) {
    final titleParts = data.title.split('|');
    return Stack(
      children: [
        Positioned.fill(
          child: Image.asset(
            data.image,
            fit: BoxFit.cover,
            alignment: Alignment.center,
          ),
        ),
        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withOpacity(0.2),
                  Colors.transparent,
                  Colors.black.withOpacity(0.2),
                  Colors.black.withOpacity(0.8),
                ],
                stops: const [0.0, 0.4, 0.6, 1.0],
              ),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: titleParts.asMap().entries.map((entry) {
                  int idx = entry.key;
                  String part = entry.value;
                  return Text(
                    part,
                    style: TextStyle(
                      fontSize: 40.sp,
                      fontWeight: FontWeight.bold,
                      color: idx == 0 ? Colors.white : AppColors.secondaryColor,
                      height: 1.1,

                    ),
                  );
                }).toList(),
              ),
              SizedBox(height: 20.h),
              Text(
                data.description,
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w400,
                  color: Colors.white.withOpacity(0.9),
                  height: 1.5,

                ),
              ),
              SizedBox(height: 120.h),
            ],
          ),
        ),
      ],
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
