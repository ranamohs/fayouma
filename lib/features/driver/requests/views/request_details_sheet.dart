import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fayouma/core/helper/utils/dialog_util.dart';
import 'package:fayouma/l10n/app_localizations.dart';
import '../cubit/request_cubit.dart';
import '../widgets/action_buttons_widget.dart';
import '../widgets/deposit_receipt_card_widget.dart';
import '../widgets/passenger_info_card_widget.dart';
import '../widgets/request_header_widget.dart';
import '../widgets/route_info_widget.dart';
import '../widgets/summary_grid_widget.dart';


class RequestDetailsSheet extends StatelessWidget {
  final int bookingId;
  const RequestDetailsSheet({super.key, required this.bookingId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => RequestCubit()..fetchRequestDetail(bookingId),
      child: BlocListener<RequestCubit, RequestState>(
        listener: (context, state) {
          final language = AppLocalizations.of(context)!;
          if (state is RequestActionLoading) {
            DialogUtil.showLoadingDialog(language.please_wait);
          } else if (state is RequestActionSuccess) {
            DialogUtil.hideLoadingDialog();
            DialogUtil.showSuccessDialog(
              title: language.successful,
              message: state.message,
              onClose: () {
                Navigator.pop(context);
              },
            );
          } else if (state is RequestActionError) {
            DialogUtil.hideLoadingDialog();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message), backgroundColor: Colors.red),
            );
          }
        },
        child: Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.6,
          ),
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(30.r)),
          ),
          child: BlocBuilder<RequestCubit, RequestState>(
            buildWhen: (previous, current) => current is RequestLoading || current is RequestLoaded || current is RequestError,
            builder: (context, state) {
              if (state is RequestLoading) {
                return const SizedBox(
                  height: 300,
                  child: Center(child: CircularProgressIndicator()),
                );
              } else if (state is RequestLoaded) {
                final request = state.requestDetail;
                final language = AppLocalizations.of(context)!;

                return SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 40.w,
                        height: 4.h,
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(2.r),
                        ),
                      ),
                      SizedBox(height: 15.h),
                      RequestHeader(request: request),
                      SizedBox(height: 20.h),
                      RouteInfo(request: request),
                      SizedBox(height: 20.h),
                      SummaryGrid(request: request),
                      SizedBox(height: 12.h),
                      PassengerInfoCard(request: request),
                      SizedBox(height: 12.h),
                      DepositReceiptCard(request: request),
                      SizedBox(height: 16.h),
                      if (request.createdAt.isNotEmpty) ...[
                        Center(
                          child: Text(
                            "${language.created_at}: ${request.createdAt}",
                            style: TextStyle(color: Colors.grey, fontSize: 10.sp),
                          ),
                        ),
                      ],
                      SizedBox(height: 25.h),
                      ActionButtons(request: request),
                      SizedBox(height: 10.h),
                    ],
                  ),
                );
              } else if (state is RequestError) {
                return SizedBox(
                  height: 200,
                  child: Center(child: Text(state.message)),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );
  }

}
