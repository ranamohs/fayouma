part of '../network.dart';

class ResponseMessage {
  static const String SUCCESS = "تمت العملية بنجاح!";
  static const String NO_CONTENT = "تمت العملية بنجاح، ولكن لم يتم العثور على محتوى.";
  static const String BAD_REQUEST = "طلب غير صالح. يرجى التحقق من مدخلاتك والمحاولة مرة أخرى.";
  static const String UNAUTHORIZED = "أنت غير محول لتنفيذ هذا الإجراء. يرجى تسجيل الدخول والمحاولة مرة أخرى.";
  static const String FORBIDDEN = "الوصول محظور. يرجى الاتصال بالدعم للحصول على المساعدة.";
  static const String INTERNAL_SERVER_ERROR = "عذرًا! حدث خطأ في النظام. يرجى المحاولة لاحقًا.";
  static const String NOT_FOUND = "المورد المطلوب غير موجود. يرجى التحقق من الرابط والمحاولة مرة أخرى.";
  static const String CONNECT_TIMEOUT = "انتهت مهلة الطلب. يرجى التحقق من اتصال الإنترنت والمحاولة مرة أخرى.";
  static const String CANCEL = "تم إلغاء الطلب.";
  static const String RECEIVE_TIMEOUT = "انتهت مهلة استلام البيانات. يرجى المحاولة لاحقًا.";
  static const String SEND_TIMEOUT = "انتهت مهلة إرسال البيانات. يرجى المحاولة لاحقًا.";
  static const String CACHE_ERROR = "خطأ أثناء جلب البيانات المخزنة مؤقتًا. يرجى المحاولة لاحقًا.";
  static const String NO_INTERNET_CONNECTION = "لا يوجد اتصال بالإنترنت. يرجى الاتصال بالإنترنت والمحاولة مرة أخرى.";
  static const String DEFAULT = "حدث خطأ غير متوقع. يرجى المحاولة مرة أخرى.!";
  static const String UNKNOWN = "حدث خطأ غير معروف. يرجى المحاولة مرة أخرى.!";
}
