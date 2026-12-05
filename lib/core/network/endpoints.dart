part of 'network.dart';

class EndPoints {
  // static String _id = "2300473";
  static String PROTECTED_TOKEN = "/protected/";
  static String EMPTY = "";

  // installments
  static String CUSTOMER_PAYMENT(String id) => "CustomerPayment/$id";
  static String GET_ALL_CUSTOMER_PAYMENT = "/AllCustomersData/";
  static String GET_ALL_CUSTOMERS_CONTRACT = "/AllCustomercontracts/";
  static String CONTRACTS(String id) => "contracts/$id";
  static const String ADD_USER = "Users/Add";
  static const String LOGIN = "/login";
  static const String REGISTER = "/register";
  static const String LOGOUT = "/logout";
  static const String SEND_VERIFICATION_CODE = "/send-verification-code";
  static const String RESET_PASSWORD = "/reset-password";
  static const String BANNERS = "/banners";
  static const String CATEGORIES = "/categories";
  static const String HOME = "/home";
  static const String PASSENGERS_REQUESTS = "/passengers-requests";
  static const String TRIPS = "/trips";
  static const String TRIPS_PENDING = "/trips/pending";
  static const String TRIPS_CONFIRMED = "/trips/confirmed";
  static const String TRIPS_CANCELLED = "/trips/cancelled";
  static const String TRIPS_COMPLETED = "/trips/completed";
  static const String MY_EARNINGS = "/my-earnings";
  static const String TRIP_SETTINGS = "/trip-settings";
  static String TRIP_DETAILS(String id) => "/trips/$id";
  static String REQUEST_DETAILS(String id) => "/request-details/$id";
  static String CONFIRM_BOOKING(String id) => "/bookings/$id/confirm";
  static String CANCEL_BOOKING(String id) => "/bookings/$id/cancel";
  static String CONFIRM_TRIP(String id) => "/trips/$id/confirm";
  static String CANCEL_TRIP(String id) => "/trips/$id/cancel";
  static String START_TRIP(String id) => "/trips/$id/start";
  static String COMPLETE_TRIP(String id) => "/trips/$id/complete";
  static String DEFAULT_PAGES(String pageName) => "/general/default-pages/$pageName";
  static const String UPDATE_PROFILE = "/profile/update";
  static String TRIP_SETTING_TRIPS(String id) => "/trip-settings/$id/trips";
  static String CLIENT_TRIP_DETAILS(String id) => "/list-trips/$id";
  static String BOOK_TRIP(String id) => "/list-trips/$id/book";
  static const String LIST_TRIPS = "/list-trips";
  static const String DISCOUNTED_TRIPS = "/discounted-trips";
  static const String MY_REQUESTS = "/my-requests";
  static String CANCEL_BOOKING_CLIENT(String id) => "/booking/$id/cancel-booking";
  static String BOOKING_DETAILS(String id) => "/booking-details/$id";
  static String RATE_BOOKING(String id) => "/bookings/$id/rate";
  static const String MY_COMPLETED_TRIPS = "/my-completed-trips";
  static const String SEND_CHAT_NOTIFICATION = "/notifications/chat-message";
}
