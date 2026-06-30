
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:geocoding/geocoding.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:intl/intl.dart';
import 'package:fayouma/core/helper/utils/dialog_util.dart';
import 'package:fayouma/core/resources/app_colors.dart';
import 'package:fayouma/core/resources/app_styles.dart';
import 'package:fayouma/features/driver/trips/cubit/trip_cubit.dart';
import 'package:fayouma/core/states/success_dialog.dart';
import 'package:fayouma/core/states/error_dialog.dart';
import 'package:fayouma/core/navigation/navigation.dart';
import '../../../../l10n/app_localizations.dart';
import '../data/trip_setting_model.dart';
import '../widgets/location_selection_widget.dart';
import '../widgets/trip_details_fields_widget.dart';
import '../widgets/trip_setting_selector_widget.dart';
import '../widgets/trip_type_selector_widget.dart';
import 'location_picker_view.dart';

class CreateTripView extends StatefulWidget {
  const CreateTripView({super.key});

  @override
  State<CreateTripView> createState() => _CreateTripViewState();
}

class _CreateTripViewState extends State<CreateTripView> {
  final TextEditingController _fromController = TextEditingController();
  final TextEditingController _toController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _seatsController = TextEditingController();

  LatLng? _fromLocation;
  LatLng? _toLocation;
  TripSettingModel? _selectedSetting;
  String _tripType = 'booking';
  bool _isToday = false;

  @override
  void initState() {
    super.initState();
    context.read<TripCubit>().fetchTripSettings();
  }

  @override
  Widget build(BuildContext context) {
    final language = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppColors.scaffold,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: AppColors.primaryColor, size: 20.w),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          language.create_trip,
          style: AppStyles.styleBold18(context).copyWith(color: AppColors.primaryColor),
        ),
      ),
      body: BlocConsumer<TripCubit, TripState>(
        listener: (context, state) {
          if (state is CreateTripLoading) {
            DialogUtil.showLoadingDialog(language.creating_trip);
          } else if (state is CreateTripSuccess) {
            DialogUtil.hideLoadingDialog();
            SuccessDialog.show(
              context,
              title: language.successful,
              content: Column(
                children: [
                  Text(
                    'You have successfully scheduled a ride for ${DateFormat('dd MMMM').format(DateTime.parse(state.trip.departureTime))}',
                    textAlign: TextAlign.center,
                    style: AppStyles.styleRegular14(context).copyWith(color: AppColors.greyColor),
                  ),
                  SizedBox(height: 20.h),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      NavigationHelper.navigateTo(AppRoute.TRIP_DETAILS, arguments: state.trip.id);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.primaryColor,
                      side: const BorderSide(color: AppColors.primaryColor),
                      minimumSize: Size(double.infinity, 50.h),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
                    ),
                    child: Text(language.view_details),
                  ),
                ],
              ),
              // onClose: () {
              //   NavigationHelper.navigateTo(AppRoute.ALL_TRIPS);
              // },
            );
          } else if (state is CreateTripError) {
            DialogUtil.hideLoadingDialog();
            ErrorDialog.show(context, message: state.message);
          }
        },
        builder: (context, state) {
          List<TripSettingModel> settings = [];
          if (state is TripSettingsLoaded) {
            settings = state.tripSettings;
          } else if (state is CreateTripLoading) {
            settings = state.tripSettings;
          } else if (state is CreateTripError) {
            settings = state.tripSettings;
          }

          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LocationSelectionWidget(
                  fromController: _fromController,
                  toController: _toController,
                  onPickFrom: () => _pickLocation(isFrom: true),
                  onPickTo: () => _pickLocation(isFrom: false),
                  onFromChanged: (val) => setState(() => _fromLocation = null),
                  onToChanged: (val) => setState(() => _toLocation = null),
                ),
                SizedBox(height: 24.h),
                if (settings.isNotEmpty) ...[
                  TripSettingSelector(
                    settings: settings,
                    selectedSetting: _selectedSetting,
                    onSelected: (setting) => setState(() => _selectedSetting = setting),
                  ),
                  SizedBox(height: 24.h),
                ],
                TripDetailsFields(
                  dateController: _dateController,
                  seatsController: _seatsController,
                  isToday: _isToday,
                  onPickDate: _pickDateAndTime,
                  onTodayChanged: (val) {
                    setState(() {
                      _isToday = val ?? false;
                      if (_isToday) {
                        _dateController.text = DateFormat('yyyy-MM-dd HH:mm').format(DateTime.now());
                      }
                    });
                  },
                ),
                SizedBox(height: 24.h),
                TripTypeSelector(
                  selectedType: _tripType,
                  onSelected: (type) => setState(() => _tripType = type),
                ),
                SizedBox(height: 40.h),
                ElevatedButton(
                  onPressed: _submitTrip,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryColor,
                    minimumSize: Size(double.infinity, 56.h),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
                    elevation: 4,
                    shadowColor: AppColors.primaryColor.withOpacity(0.3),
                  ),
                  child: Text(
                    language.continue_btn,
                    style: AppStyles.styleSemiBold16(context).copyWith(color: Colors.white),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _pickLocation({required bool isFrom}) async {
    final language = AppLocalizations.of(context)!;
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => LocationPickerView(
          title: isFrom ? language.pick_up_point : language.drop_point,
          initialLocation: isFrom ? _fromLocation : _toLocation,
        ),
      ),
    );
    if (result != null) {
      setState(() {
        if (isFrom) {
          _fromLocation = result['location'];
          _fromController.text = result['address'];
        } else {
          _toLocation = result['location'];
          _toController.text = result['address'];
        }
      });
    }
  }

  Future<void> _pickDateAndTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primaryColor,
              onPrimary: Colors.white,
              onSurface: AppColors.primaryColor,
            ),
          ),
          child: child!,
        );
      },
    );
    if (date != null) {
      final time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
      );
      if (time != null) {
        final fullDateTime = DateTime(date.year, date.month, date.day, time.hour, time.minute);
        _dateController.text = DateFormat('yyyy-MM-dd HH:mm').format(fullDateTime);
      }
    }
  }

  Future<void> _submitTrip() async {
    final language = AppLocalizations.of(context)!;
    if (_fromController.text.isEmpty || _toController.text.isEmpty || _selectedSetting == null || _dateController.text.isEmpty || _seatsController.text.isEmpty) {
      ErrorDialog.show(context, message: language.please_fill_all_fields);
      return;
    }

    LatLng? fromLoc = _fromLocation;
    LatLng? toLoc = _toLocation;

    try {
      if (fromLoc == null) {
        List<Location> locations = await locationFromAddress(_fromController.text);
        if (locations.isNotEmpty) {
          fromLoc = LatLng(locations[0].latitude, locations[0].longitude);
        }
      }

      if (toLoc == null) {
        List<Location> locations = await locationFromAddress(_toController.text);
        if (locations.isNotEmpty) {
          toLoc = LatLng(locations[0].latitude, locations[0].longitude);
        }
      }
    } catch (e) {
      ErrorDialog.show(context, message: language.invalid_locations_error);
      return;
    }

    if (fromLoc == null || toLoc == null) {
      ErrorDialog.show(context, message: language.select_valid_locations);
      return;
    }

    context.read<TripCubit>().createTrip(
      tripSettingId: _selectedSetting!.id,
      startAddress: _fromController.text,
      startLatitude: fromLoc.latitude,
      startLongitude: fromLoc.longitude,
      endAddress: _toController.text,
      endLatitude: toLoc.latitude,
      endLongitude: toLoc.longitude,
      departureTime: _dateController.text,
      seats: int.parse(_seatsController.text),
      type: _tripType,
    );
  }
}
