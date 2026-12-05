import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en')
  ];

  /// No description provided for @hello.
  ///
  /// In en, this message translates to:
  /// **'Hello'**
  String get hello;

  /// No description provided for @where_to_go.
  ///
  /// In en, this message translates to:
  /// **'Where you want go'**
  String get where_to_go;

  /// No description provided for @upcoming_trips.
  ///
  /// In en, this message translates to:
  /// **'Upcoming Trips'**
  String get upcoming_trips;

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history;

  /// No description provided for @chat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get chat;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @delete_account.
  ///
  /// In en, this message translates to:
  /// **'Delete Account'**
  String get delete_account;

  /// No description provided for @change_language.
  ///
  /// In en, this message translates to:
  /// **'Change Language'**
  String get change_language;

  /// No description provided for @arabic.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get arabic;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @select_country.
  ///
  /// In en, this message translates to:
  /// **'Select Country'**
  String get select_country;

  /// No description provided for @phone_number.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get phone_number;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @enter_password.
  ///
  /// In en, this message translates to:
  /// **'Enter Password'**
  String get enter_password;

  /// No description provided for @forgot_password_question.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get forgot_password_question;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @dont_have_account.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account? '**
  String get dont_have_account;

  /// No description provided for @create_account.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get create_account;

  /// No description provided for @forgot_password.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password'**
  String get forgot_password;

  /// No description provided for @forgot_password_desc.
  ///
  /// In en, this message translates to:
  /// **'Book A Ride In Just A Few Taps And Have Adrive Arrive Right At Your Doorstep.'**
  String get forgot_password_desc;

  /// No description provided for @send_code.
  ///
  /// In en, this message translates to:
  /// **'Send Code'**
  String get send_code;

  /// No description provided for @reset_password.
  ///
  /// In en, this message translates to:
  /// **'Reset Your Password'**
  String get reset_password;

  /// No description provided for @new_password.
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get new_password;

  /// No description provided for @confirm_password.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirm_password;

  /// No description provided for @password_changed.
  ///
  /// In en, this message translates to:
  /// **'Password Changed'**
  String get password_changed;

  /// No description provided for @select_role.
  ///
  /// In en, this message translates to:
  /// **'Select Role'**
  String get select_role;

  /// No description provided for @driver.
  ///
  /// In en, this message translates to:
  /// **'Driver'**
  String get driver;

  /// No description provided for @client.
  ///
  /// In en, this message translates to:
  /// **'Client'**
  String get client;

  /// No description provided for @successful.
  ///
  /// In en, this message translates to:
  /// **'Successful'**
  String get successful;

  /// No description provided for @registration_success_desc.
  ///
  /// In en, this message translates to:
  /// **'You have successfully registered and received approval from the administration.'**
  String get registration_success_desc;

  /// No description provided for @your_name.
  ///
  /// In en, this message translates to:
  /// **'Your Name'**
  String get your_name;

  /// No description provided for @full_name.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get full_name;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @email_address.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get email_address;

  /// No description provided for @input_password.
  ///
  /// In en, this message translates to:
  /// **'Input Password'**
  String get input_password;

  /// No description provided for @confirm_password_label.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirm_password_label;

  /// No description provided for @re_enter_password.
  ///
  /// In en, this message translates to:
  /// **'Re-enter Password'**
  String get re_enter_password;

  /// No description provided for @driving_license.
  ///
  /// In en, this message translates to:
  /// **'Driving License'**
  String get driving_license;

  /// No description provided for @car_license.
  ///
  /// In en, this message translates to:
  /// **'Car License'**
  String get car_license;

  /// No description provided for @personal_card.
  ///
  /// In en, this message translates to:
  /// **'Personal Card'**
  String get personal_card;

  /// No description provided for @car_photo.
  ///
  /// In en, this message translates to:
  /// **'Car Photo'**
  String get car_photo;

  /// No description provided for @already_have_account.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? '**
  String get already_have_account;

  /// No description provided for @log_in.
  ///
  /// In en, this message translates to:
  /// **'Log In'**
  String get log_in;

  /// No description provided for @sign_up.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get sign_up;

  /// No description provided for @create_your_account.
  ///
  /// In en, this message translates to:
  /// **'Create Your Account'**
  String get create_your_account;

  /// No description provided for @join_sanctuary.
  ///
  /// In en, this message translates to:
  /// **'Join our sanctuary of sustainable luxury.'**
  String get join_sanctuary;

  /// No description provided for @enter_otp.
  ///
  /// In en, this message translates to:
  /// **'Enter Your OTP'**
  String get enter_otp;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @resend_code.
  ///
  /// In en, this message translates to:
  /// **'Resend Code'**
  String get resend_code;

  /// No description provided for @didnt_receive_code.
  ///
  /// In en, this message translates to:
  /// **'Didn\'t receive code? '**
  String get didnt_receive_code;

  /// No description provided for @otp_sent_successfully.
  ///
  /// In en, this message translates to:
  /// **'OTP sent successfully'**
  String get otp_sent_successfully;

  /// No description provided for @please_enter_full_code.
  ///
  /// In en, this message translates to:
  /// **'Please enter full code'**
  String get please_enter_full_code;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @tomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get tomorrow;

  /// No description provided for @other.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get other;

  /// No description provided for @requests.
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get requests;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @from.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get from;

  /// No description provided for @to.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get to;

  /// No description provided for @pick_up_point.
  ///
  /// In en, this message translates to:
  /// **'Pick up point'**
  String get pick_up_point;

  /// No description provided for @drop_point.
  ///
  /// In en, this message translates to:
  /// **'Drop point'**
  String get drop_point;

  /// No description provided for @create_trips.
  ///
  /// In en, this message translates to:
  /// **'Create trips'**
  String get create_trips;

  /// No description provided for @location_service_desc.
  ///
  /// In en, this message translates to:
  /// **'To provide you with personalized recommendations, please enable location services on your device.'**
  String get location_service_desc;

  /// No description provided for @create_trip.
  ///
  /// In en, this message translates to:
  /// **'Create Trip'**
  String get create_trip;

  /// No description provided for @enter_pickup_location.
  ///
  /// In en, this message translates to:
  /// **'Enter Pick up location'**
  String get enter_pickup_location;

  /// No description provided for @enter_destination.
  ///
  /// In en, this message translates to:
  /// **'Enter Destination'**
  String get enter_destination;

  /// No description provided for @setting_trip.
  ///
  /// In en, this message translates to:
  /// **'Setting Trip'**
  String get setting_trip;

  /// No description provided for @enter_setting_trip.
  ///
  /// In en, this message translates to:
  /// **'Enter Setting Trip'**
  String get enter_setting_trip;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @seats.
  ///
  /// In en, this message translates to:
  /// **'Seats'**
  String get seats;

  /// No description provided for @today_question.
  ///
  /// In en, this message translates to:
  /// **'Today?'**
  String get today_question;

  /// No description provided for @trip_type.
  ///
  /// In en, this message translates to:
  /// **'Trip Type'**
  String get trip_type;

  /// No description provided for @continue_btn.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continue_btn;

  /// No description provided for @view_details.
  ///
  /// In en, this message translates to:
  /// **'View Details'**
  String get view_details;

  /// No description provided for @no_requests.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have any requests'**
  String get no_requests;

  /// No description provided for @trip.
  ///
  /// In en, this message translates to:
  /// **'Trip'**
  String get trip;

  /// No description provided for @price.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get price;

  /// No description provided for @pickup_location.
  ///
  /// In en, this message translates to:
  /// **'Pickup Location'**
  String get pickup_location;

  /// No description provided for @destination.
  ///
  /// In en, this message translates to:
  /// **'Destination'**
  String get destination;

  /// No description provided for @departure.
  ///
  /// In en, this message translates to:
  /// **'Departure'**
  String get departure;

  /// No description provided for @available.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get available;

  /// No description provided for @price_breakdown.
  ///
  /// In en, this message translates to:
  /// **'Price Breakdown'**
  String get price_breakdown;

  /// No description provided for @driver_price.
  ///
  /// In en, this message translates to:
  /// **'Driver Price'**
  String get driver_price;

  /// No description provided for @service_fee.
  ///
  /// In en, this message translates to:
  /// **'Service Fee'**
  String get service_fee;

  /// No description provided for @total_amount.
  ///
  /// In en, this message translates to:
  /// **'Total Amount'**
  String get total_amount;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @created_at.
  ///
  /// In en, this message translates to:
  /// **'Created At'**
  String get created_at;

  /// No description provided for @pending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get pending;

  /// No description provided for @confirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get confirmed;

  /// No description provided for @completed.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completed;

  /// No description provided for @cancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get cancelled;

  /// No description provided for @started.
  ///
  /// In en, this message translates to:
  /// **'Started'**
  String get started;

  /// No description provided for @booking_id.
  ///
  /// In en, this message translates to:
  /// **'Booking ID'**
  String get booking_id;

  /// No description provided for @passenger_info.
  ///
  /// In en, this message translates to:
  /// **'Passenger Info'**
  String get passenger_info;

  /// No description provided for @driver_info.
  ///
  /// In en, this message translates to:
  /// **'Driver Info'**
  String get driver_info;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phone;

  /// No description provided for @deposit_receipt.
  ///
  /// In en, this message translates to:
  /// **'Deposit Receipt'**
  String get deposit_receipt;

  /// No description provided for @booked.
  ///
  /// In en, this message translates to:
  /// **'Booked'**
  String get booked;

  /// No description provided for @egp.
  ///
  /// In en, this message translates to:
  /// **'EGP'**
  String get egp;

  /// No description provided for @startTrip.
  ///
  /// In en, this message translates to:
  /// **'Start Trip'**
  String get startTrip;

  /// No description provided for @completeTrip.
  ///
  /// In en, this message translates to:
  /// **'Complete Trip'**
  String get completeTrip;

  /// No description provided for @pickup.
  ///
  /// In en, this message translates to:
  /// **'Pickup'**
  String get pickup;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @edit_profile.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get edit_profile;

  /// No description provided for @my_car.
  ///
  /// In en, this message translates to:
  /// **'My Car'**
  String get my_car;

  /// No description provided for @update_vehicle_info.
  ///
  /// In en, this message translates to:
  /// **'Update Vehicle Info'**
  String get update_vehicle_info;

  /// No description provided for @rating.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get rating;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @change.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get change;

  /// No description provided for @privacy_policy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacy_policy;

  /// No description provided for @about_us.
  ///
  /// In en, this message translates to:
  /// **'About Us'**
  String get about_us;

  /// No description provided for @terms_and_conditions.
  ///
  /// In en, this message translates to:
  /// **'Terms And Conditions'**
  String get terms_and_conditions;

  /// No description provided for @all_trips.
  ///
  /// In en, this message translates to:
  /// **'All Trips'**
  String get all_trips;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @show_less.
  ///
  /// In en, this message translates to:
  /// **'Show Less'**
  String get show_less;

  /// No description provided for @trip_details.
  ///
  /// In en, this message translates to:
  /// **'Trip Details'**
  String get trip_details;

  /// No description provided for @status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// No description provided for @trips_price.
  ///
  /// In en, this message translates to:
  /// **'Trips price'**
  String get trips_price;

  /// No description provided for @another_trips.
  ///
  /// In en, this message translates to:
  /// **'Another Trips'**
  String get another_trips;

  /// No description provided for @intercity_trips_desc.
  ///
  /// In en, this message translates to:
  /// **'Intercity trips at affordable prices'**
  String get intercity_trips_desc;

  /// No description provided for @new_trip.
  ///
  /// In en, this message translates to:
  /// **'New Trip'**
  String get new_trip;

  /// No description provided for @details.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get details;

  /// No description provided for @no_trips_found.
  ///
  /// In en, this message translates to:
  /// **'No trips found'**
  String get no_trips_found;

  /// No description provided for @earnings.
  ///
  /// In en, this message translates to:
  /// **'Earnings'**
  String get earnings;

  /// No description provided for @number_of_trips.
  ///
  /// In en, this message translates to:
  /// **'Number of Trips'**
  String get number_of_trips;

  /// No description provided for @number_of_passengers.
  ///
  /// In en, this message translates to:
  /// **'Number of Passengers'**
  String get number_of_passengers;

  /// No description provided for @detailed_summary.
  ///
  /// In en, this message translates to:
  /// **'Detailed Summary'**
  String get detailed_summary;

  /// No description provided for @passenger_fare.
  ///
  /// In en, this message translates to:
  /// **'Passenger fare'**
  String get passenger_fare;

  /// No description provided for @app_percentage.
  ///
  /// In en, this message translates to:
  /// **'App Percentage'**
  String get app_percentage;

  /// No description provided for @promo_codes.
  ///
  /// In en, this message translates to:
  /// **'Promo Codes'**
  String get promo_codes;

  /// No description provided for @final_fare.
  ///
  /// In en, this message translates to:
  /// **'Final Fare'**
  String get final_fare;

  /// No description provided for @conversations.
  ///
  /// In en, this message translates to:
  /// **'Conversations'**
  String get conversations;

  /// No description provided for @error_loading_users.
  ///
  /// In en, this message translates to:
  /// **'Error loading users'**
  String get error_loading_users;

  /// No description provided for @error_loading_messages.
  ///
  /// In en, this message translates to:
  /// **'Error loading messages'**
  String get error_loading_messages;

  /// No description provided for @no_messages_yet.
  ///
  /// In en, this message translates to:
  /// **'No messages yet'**
  String get no_messages_yet;

  /// No description provided for @please_enter_email.
  ///
  /// In en, this message translates to:
  /// **'Please enter email'**
  String get please_enter_email;

  /// No description provided for @passwords_dont_match.
  ///
  /// In en, this message translates to:
  /// **'Passwords don\'t match'**
  String get passwords_dont_match;

  /// No description provided for @please_fill_all_fields.
  ///
  /// In en, this message translates to:
  /// **'Please fill all fields'**
  String get please_fill_all_fields;

  /// No description provided for @location_not_found.
  ///
  /// In en, this message translates to:
  /// **'Location not found'**
  String get location_not_found;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @document_view.
  ///
  /// In en, this message translates to:
  /// **'Document View'**
  String get document_view;

  /// No description provided for @seats_left.
  ///
  /// In en, this message translates to:
  /// **'seats left'**
  String get seats_left;

  /// No description provided for @rate_app.
  ///
  /// In en, this message translates to:
  /// **'Rate App'**
  String get rate_app;

  /// No description provided for @share_app.
  ///
  /// In en, this message translates to:
  /// **'Share App'**
  String get share_app;

  /// No description provided for @please_wait.
  ///
  /// In en, this message translates to:
  /// **'Please wait...'**
  String get please_wait;

  /// No description provided for @my_rides.
  ///
  /// In en, this message translates to:
  /// **'My Rides'**
  String get my_rides;

  /// No description provided for @no_completed_rides_found.
  ///
  /// In en, this message translates to:
  /// **'No completed rides found'**
  String get no_completed_rides_found;

  /// No description provided for @trip_id.
  ///
  /// In en, this message translates to:
  /// **'Trip ID'**
  String get trip_id;

  /// No description provided for @write_message.
  ///
  /// In en, this message translates to:
  /// **'Write a message...'**
  String get write_message;

  /// No description provided for @scheduled_ride_success.
  ///
  /// In en, this message translates to:
  /// **'You have successfully scheduled a ride for {date}'**
  String scheduled_ride_success(Object date);

  /// No description provided for @invalid_locations_error.
  ///
  /// In en, this message translates to:
  /// **'Could not find one or more locations. Please use the map to pick them.'**
  String get invalid_locations_error;

  /// No description provided for @select_valid_locations.
  ///
  /// In en, this message translates to:
  /// **'Please select valid locations'**
  String get select_valid_locations;

  /// No description provided for @creating_trip.
  ///
  /// In en, this message translates to:
  /// **'Creating Trip...'**
  String get creating_trip;

  /// No description provided for @password_reset_success_desc1.
  ///
  /// In en, this message translates to:
  /// **'You have successfully '**
  String get password_reset_success_desc1;

  /// No description provided for @password_reset_success_desc2.
  ///
  /// In en, this message translates to:
  /// **'changed'**
  String get password_reset_success_desc2;

  /// No description provided for @password_reset_success_desc3.
  ///
  /// In en, this message translates to:
  /// **' and confirm approval from the '**
  String get password_reset_success_desc3;

  /// No description provided for @password_reset_success_desc4.
  ///
  /// In en, this message translates to:
  /// **'new password.'**
  String get password_reset_success_desc4;

  /// No description provided for @no_messages_found.
  ///
  /// In en, this message translates to:
  /// **'No messages yet'**
  String get no_messages_found;

  /// No description provided for @my_earnings.
  ///
  /// In en, this message translates to:
  /// **'My Earnings'**
  String get my_earnings;

  /// No description provided for @boarding_title1.
  ///
  /// In en, this message translates to:
  /// **'Get the car to your door'**
  String get boarding_title1;

  /// No description provided for @boarding_desc1.
  ///
  /// In en, this message translates to:
  /// **'Book your ride in just a few taps and arrive without any hassle.'**
  String get boarding_desc1;

  /// No description provided for @boarding_title2.
  ///
  /// In en, this message translates to:
  /// **'Track your ride live'**
  String get boarding_title2;

  /// No description provided for @boarding_desc2.
  ///
  /// In en, this message translates to:
  /// **'Stay updated with your driver location and trip details in real time'**
  String get boarding_desc2;

  /// No description provided for @boarding_title3.
  ///
  /// In en, this message translates to:
  /// **'Pay your way anytime'**
  String get boarding_title3;

  /// No description provided for @boarding_desc3.
  ///
  /// In en, this message translates to:
  /// **'Enjoy flexible payment options with a smooth and secure experience.'**
  String get boarding_desc3;

  /// No description provided for @start_exploring.
  ///
  /// In en, this message translates to:
  /// **'Start Exploring Fayoum'**
  String get start_exploring;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'SKIP'**
  String get skip;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'NEXT'**
  String get next;

  /// No description provided for @book_now.
  ///
  /// In en, this message translates to:
  /// **'Book Now'**
  String get book_now;

  /// No description provided for @reviews.
  ///
  /// In en, this message translates to:
  /// **'reviews'**
  String get reviews;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @ride_details.
  ///
  /// In en, this message translates to:
  /// **'Ride Details'**
  String get ride_details;

  /// No description provided for @discounted_trips.
  ///
  /// In en, this message translates to:
  /// **'Discounted Trips'**
  String get discounted_trips;

  /// No description provided for @offer.
  ///
  /// In en, this message translates to:
  /// **'Offer'**
  String get offer;

  /// No description provided for @rate_trip.
  ///
  /// In en, this message translates to:
  /// **'Rate Trip'**
  String get rate_trip;

  /// No description provided for @comment.
  ///
  /// In en, this message translates to:
  /// **'Comment'**
  String get comment;

  String get discover_fayoum;
  String get magical_trips_await;
  String get explore_destinations;
  String get failed_load_image;
  String get app_preferences;
  String get push_notifications;
  String get app_version;
  String get fayoum_explorer;
  String get my_profile_section;
  String get edit_profile_subtitle;
  String get account_security;
  String get logout_subtitle;
  String get delete_account_subtitle;
  String get trips;
  String get favorites;
  String get points;
  String get sign_in_now;
  String get join_fayouma_family;
  String get delete_account_confirm_title;
  String get delete_account_confirm_desc;
  String get cancel_action;
  String get confirm_delete;
  String get guest_welcome;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar': return AppLocalizationsAr();
    case 'en': return AppLocalizationsEn();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
          'an issue with the localizations generation tool. Please file an issue '
          'on GitHub with a reproducible sample app and the gen-l10n configuration '
          'that was used.'
  );
}
