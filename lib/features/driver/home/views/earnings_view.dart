import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fayouma/core/resources/app_colors.dart';
import 'package:fayouma/core/resources/app_styles.dart';
import 'package:skeletonizer/skeletonizer.dart';
import '../../../../core/resources/images.dart';
import '../../../../l10n/app_localizations.dart';
import '../cubit/earnings_cubit/earnings_cubit.dart';

class EarningsView extends StatefulWidget {
  const EarningsView({super.key});

  @override
  State<EarningsView> createState() => _EarningsViewState();
}

class _EarningsViewState extends State<EarningsView> {
  @override
  void initState() {
    super.initState();
    context.read<EarningsCubit>().fetchEarnings();
  }


  @override
  Widget build(BuildContext context) {
    final language = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppColors.scaffold,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          language.earnings,
          style: AppStyles.styleBold18(context).copyWith(color: Colors.black),
        ),
      ),
      body: BlocBuilder<EarningsCubit, EarningsState>(
        builder: (context, state) {
          if (state is EarningsLoading) {
            return _buildSkeleton(context);
          } else if (state is EarningsLoaded) {
            final data = state.earnings;
            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SvgPicture.asset(AppImages.svgs.earnings),
                  SizedBox(height: 24.h),

                  Text(
                    "Detailed Earnings",
                    style: AppStyles.styleBold18(context).copyWith(color: AppColors.primaryColor),
                  ),
                  SizedBox(height: 16.h),

                  _buildDetailedEarningsItem(
                    context,
                    icon: Icons.location_on_outlined,
                    label: language.number_of_trips,
                    value: data.completedBookingsCount.toString(),
                  ),
                  _buildDetailedEarningsItem(
                    context,
                    icon: Icons.person_outline,
                    label:language.number_of_passengers,
                    value: data.completedSeatsCount.toString(),
                  ),

                  SizedBox(height: 32.h),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        language.detailed_summary,
                        style: AppStyles.styleBold16(context).copyWith(color: AppColors.primaryColor),
                      ),
                      Text(
                        data.totalEarningsFormatted,
                        style: AppStyles.styleMedium16(context).copyWith(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                  SizedBox(height: 16.h),

                  _buildSummaryRow(context,  language.passenger_fare, data.totalEarningsFormatted),
                  _buildSummaryRow(context, language.app_percentage, "0.00 ${language.egp}"),
                  _buildSummaryRow(context, language.promo_codes, "0.00${language.egp}"),

                  const Divider(height: 48),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        language.final_fare,
                        style: AppStyles.styleBold16(context).copyWith(color: AppColors.primaryColor),
                      ),
                      Text(
                        data.totalEarningsFormatted,
                        style: AppStyles.styleBold18(context).copyWith(color: Colors.black),
                      ),
                    ],
                  ),
                  SizedBox(height: 32.h),
                ],
              ),
            );
          } else if (state is EarningsError) {
            return Center(child: Text(state.message));
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildDetailedEarningsItem(BuildContext context, {required IconData icon, required String label, required String value}) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 12.h),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 24.sp, color: Colors.black),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(
              label,
              style: AppStyles.styleRegular16(context).copyWith(color: Colors.grey[700]),
            ),
          ),
          Text(
            value,
            style: AppStyles.styleMedium16(context).copyWith(color: Colors.grey[700]),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(BuildContext context, String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppStyles.styleRegular16(context).copyWith(color: Colors.grey[600]),
          ),
          Text(
            value,
            style: AppStyles.styleMedium16(context).copyWith(color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildSkeleton(BuildContext context) {
    return Skeletonizer(
      enabled: true,
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        child: Column(
          children: [
            Container(height: 250.h, width: 250.w, decoration: const BoxDecoration(color: Colors.grey, shape: BoxShape.circle)),
            SizedBox(height: 32.h),
            Container(height: 100.h, width: double.infinity, color: Colors.grey),
            SizedBox(height: 32.h),
            Container(height: 200.h, width: double.infinity, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}
