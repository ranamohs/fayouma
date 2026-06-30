part of 'network.dart';

class ErrorHandler implements Exception {
  Failure? failure;

  ErrorHandler.handle(dynamic error) {
    if (error is DioException) {
      failure = _handleError(error);
    } else if (error is Failure) {
      failure = error;
    } else if (error is Exception) {
      failure = Failure(0, error.toString().replaceFirst("Exception: ", ""));
    } else {
      failure = NetworkResponse.DEFAULT.getMessage();
    }
  }
}

Failure _handleError(DioException error) {
  switch (error.type) {
    case DioExceptionType.connectionTimeout:
      return NetworkResponse.CONNECT_TIMEOUT.getMessage();
    case DioExceptionType.sendTimeout:
      return NetworkResponse.SEND_TIMEOUT.getMessage();
    case DioExceptionType.receiveTimeout:
      return NetworkResponse.RECIEVE_TIMEOUT.getMessage();
    case DioExceptionType.badResponse:
      if (error.response != null && error.response?.statusCode != null) {
        final data = error.response?.data;

        if (data is Map) {
          // Handle validation errors structure provided
          if (data.containsKey("errors")) {
            final errorsData = data["errors"];
            if (errorsData is Map) {
              // The outer 'errors' might contain a 'message' field
              if (errorsData.containsKey("message")) {
                return Failure(error.response?.statusCode ?? 0,
                    errorsData["message"]?.toString() ?? "");
              }
              // The outer 'errors' might contain another 'errors' field with specific field errors
              if (errorsData.containsKey("errors")) {
                final nestedErrors = errorsData["errors"];
                if (nestedErrors is Map) {
                  List<String> allErrors = [];
                  nestedErrors.forEach((key, value) {
                    if (value is List) {
                      allErrors.addAll(value.map((e) => e.toString()));
                    } else {
                      allErrors.add(value.toString());
                    }
                  });
                  if (allErrors.isNotEmpty) {
                    return Failure(
                        error.response?.statusCode ?? 0, allErrors.join("\n"));
                  }
                }
              }
            } else if (errorsData is String) {
              return Failure(error.response?.statusCode ?? 0, errorsData);
            }
          }

          // Handle direct message field
          if (data.containsKey("message")) {
            final message = data["message"];
            if (message is String) {
              return Failure(error.response?.statusCode ?? 0, message);
            } else if (message is Map) {
              if (message.containsKey("ar")) {
                return Failure(error.response?.statusCode ?? 0,
                    message["ar"]?.toString() ?? "");
              } else if (message.containsKey("en")) {
                return Failure(error.response?.statusCode ?? 0,
                    message["en"]?.toString() ?? "");
              }
            }
          }

          // Handle standard detail field (e.g. JWT errors)
          if (data.containsKey("detail")) {
            final detail = data["detail"];
            if (detail is String && detail.contains('JWT')) {
              Caching.instance?.clear();
              Caching.instance?.clearSecrets();
              NavigationHelper.navigateTo(AppRoute.LOGIN);
            }
            return Failure(
                error.response?.statusCode ?? 0, detail?.toString() ?? "");
          }
        }

        return Failure(error.response?.statusCode ?? 0,
            error.response?.statusMessage ?? "Bad Response");
      } else {
        return NetworkResponse.DEFAULT.getMessage();
      }
    case DioExceptionType.unknown:
      return NetworkResponse.UNKNOWN.getMessage();
    case DioExceptionType.cancel:
      return NetworkResponse.CANCEL.getMessage();
    default:
      return NetworkResponse.DEFAULT.getMessage();
  }
}
