
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:intl/intl.dart';
import 'package:fayouma/core/navigation/navigation.dart';
import 'package:fayouma/core/resources/app_colors.dart';
import 'package:fayouma/core/resources/app_styles.dart';
import 'package:fayouma/features/driver/trips/views/location_picker_view.dart';
import 'package:fayouma/l10n/app_localizations.dart';

class ClientSearchView extends StatefulWidget {
  const ClientSearchView({super.key});

  @override
  State<ClientSearchView> createState() => _ClientSearchViewState();
}

class _ClientSearchViewState extends State<ClientSearchView> {
  final TextEditingController _fromController = TextEditingController();
  final TextEditingController _toController = TextEditingController();
  final TextEditingController _seatsController = TextEditingController(text: '1');
  final TextEditingController _dateController = TextEditingController();

  LatLng? _fromLocation;
  LatLng? _toLocation;
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;

  @override
  void dispose() {
    _fromController.dispose();
    _toController.dispose();
    _seatsController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  void _swapLocations() {
    setState(() {
      final String tempText = _fromController.text;
      _fromController.text = _toController.text;
      _toController.text = tempText;

      final LatLng? tempLocation = _fromLocation;
      _fromLocation = _toLocation;
      _toLocation = tempLocation;
    });
  }

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      final TimeOfDay? timePicked = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
      );
      if (timePicked != null) {
        setState(() {
          _selectedDate = picked;
          _selectedTime = timePicked;
          final DateTime fullDateTime = DateTime(
            picked.year,
            picked.month,
            picked.day,
            timePicked.hour,
            timePicked.minute,
          );
          _dateController.text = DateFormat('yyyy-MM-dd HH:mm').format(fullDateTime);
        });
      }
    }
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
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          language.where_to_go,
          style: AppStyles.styleSemiBold16(context).copyWith(color: Colors.black),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20.w),
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16.r),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 20,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Stack(
                alignment: Alignment.centerRight,
                children: [
                  Column(
                    children: [
                      _buildLocationField(
                        controller: _fromController,
                        hint: language.from,
                        icon: IconsaxPlusLinear.user_tag,
                        onTap: () async {
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => LocationPickerView(title: language.from),
                            ),
                          );
                          if (result != null && mounted) {
                            setState(() {
                              _fromController.text = result['address'];
                              _fromLocation = result['location'];
                            });
                          }
                        },
                      ),
                      Divider(height: 32.h, color: Colors.grey.shade200),
                      _buildLocationField(
                        controller: _toController,
                        hint: language.where_to_go,
                        icon: IconsaxPlusLinear.location,
                        onTap: () async {
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => LocationPickerView(title: language.to),
                            ),
                          );
                          if (result != null && mounted) {
                            setState(() {
                              _toController.text = result['address'];
                              _toLocation = result['location'];
                            });
                          }
                        },
                      ),
                    ],
                  ),
                  Positioned(
                    right: 0,
                    child: GestureDetector(
                      onTap: _swapLocations,
                      child: Container(
                        padding: EdgeInsets.all(8.w),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.grey.shade200),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 10,
                            ),
                          ],
                        ),
                        child: Icon(IconsaxPlusLinear.arrow_3, color: Colors.black, size: 20.sp),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 32.h),

            _buildActionTile(
              icon: IconsaxPlusLinear.send_2,
              title:  language.select_location_on_the_map,
              onTap: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => LocationPickerView(title: language.trip_details),
                  ),
                );
                if (result != null && mounted) {
                  setState(() {
                    _toController.text = result['address'];
                    _toLocation = result['location'];
                  });
                }
              },
            ),
            SizedBox(height: 24.h),
            Row(
              children: [
                Expanded(
                  child: _buildInputField(
                    controller: _dateController,
                    hint: language.date,
                    icon: IconsaxPlusLinear.calendar_1,
                    onTap: _pickDate,
                    readOnly: true,
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: _buildInputField(
                    controller: _seatsController,
                    hint: language.seats,
                    icon: IconsaxPlusLinear.user,
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            SizedBox(height: 40.h),
            ElevatedButton(
              onPressed: () {
                final String? departureTime = _selectedDate != null && _selectedTime != null
                    ? DateFormat("yyyy-MM-dd'T'HH:mm:ss").format(DateTime(
                  _selectedDate!.year,
                  _selectedDate!.month,
                  _selectedDate!.day,
                  _selectedTime!.hour,
                  _selectedTime!.minute,
                ))
                    : null;

                NavigationHelper.navigateTo(
                  AppRoute.SEARCH_RESULTS,
                  arguments: {
                    'departure_time': departureTime,
                    'latitude': _toLocation?.latitude.toString(),
                    'longitude': _toLocation?.longitude.toString(),
                    'address': _toController.text,
                    'seats': int.tryParse(_seatsController.text),
                  },
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryColor,
                minimumSize: Size(double.infinity, 56.h),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
              ),
              child: Text(
                 language.search,
                style: AppStyles.styleBold14(context).copyWith(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLocationField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        color: Colors.transparent,
        child: Row(
          children: [
            Icon(icon, color: Colors.black54, size: 22.sp),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                controller.text.isEmpty ? hint : controller.text,
                style: AppStyles.styleMedium14(context).copyWith(
                  color: controller.text.isEmpty ? Colors.grey : Colors.black,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    VoidCallback? onTap,
    bool readOnly = false,
    TextInputType? keyboardType,
  }) {
    return TextField(
      controller: controller,
      onTap: onTap,
      readOnly: readOnly,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        hintText: hint,

        prefixIcon: Icon(icon, color: AppColors.primaryColor, size: 20.sp),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
      ),
    );
  }

  Widget _buildActionTile({
    required IconData icon,
    required String title,
    String? subtitle,
    bool isExpandable = false,
    required VoidCallback onTap,
  }) {
    return ListTile(
      onTap: onTap,
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: Colors.black, size: 24.sp),
      title: Text(
        title,
        style: AppStyles.styleSemiBold14(context).copyWith(color: Colors.black),
      ),
      subtitle: subtitle != null
          ? Text(
        subtitle,
        style: AppStyles.styleRegular12(context).copyWith(color: Colors.grey),
      )
          : null,
      trailing: isExpandable ? const Icon(Icons.keyboard_arrow_down, color: Colors.black) : null,
    );
  }
}
