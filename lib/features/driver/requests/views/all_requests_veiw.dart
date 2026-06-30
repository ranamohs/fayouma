import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fayouma/core/resources/app_colors.dart';
import 'package:fayouma/core/resources/app_styles.dart';
import 'package:fayouma/l10n/app_localizations.dart';
import '../../../../core/resources/images.dart';
import '../../../../core/states/empty_widget.dart';
import '../../../../core/states/request_skeleton_loading.dart';
import '../../home/cubit/home_cubit/home_cubit.dart';
import '../../home/cubit/home_cubit/home_state.dart';
import '../widgets/request_item.dart';

class PassengerRequestsView extends StatelessWidget {
  const PassengerRequestsView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => HomeCubit()..fetchHomeData(),
      child: Scaffold(
        backgroundColor: AppColors.scaffold,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            AppLocalizations.of(context)!.requests,
            style: AppStyles.styleBold16(context).copyWith(color: Colors.black),
          ),
        ),
        body: BlocBuilder<HomeCubit, HomeState>(
          builder: (context, state) {
            if (state is HomeLoading) {
              return const RequestSkeletonLoading();
            } else if (state is HomeLoaded) {
              if (state.passengerRequests.isEmpty) {
                return EmptyWidget(
                  image: AppImages.svgs.emptyRequests,
                  title: AppLocalizations.of(context)!.no_requests,
                );
              }
              return ListView.builder(
                padding: EdgeInsets.symmetric(vertical: 16.h),
                itemCount: state.passengerRequests.length,
                itemBuilder: (context, index) {
                  return RequestItem(request: state.passengerRequests[index]);
                },
              );
            } else if (state is HomeError) {
              return Center(child: Text(state.message));
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}
