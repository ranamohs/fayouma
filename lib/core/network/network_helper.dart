part of 'network.dart';

class NetworkHelper {
  late final Dio _dio;

  NetworkHelper._() : _dio = _configureDio();

  static final NetworkHelper instance = NetworkHelper._();

  factory NetworkHelper() => instance;

  static Dio _configureDio() {
    Dio dio = Dio(
      BaseOptions(
        baseUrl: Config.BASE_URL,
        receiveDataWhenStatusError: true,
        // connectTimeout: const Duration(seconds: 10),
        // receiveTimeout: const Duration(seconds: 10),
      ),
    );

    if (!kReleaseMode) {
      dio.interceptors.addAll([
        PrettyDioLogger(
          requestHeader: true,
          requestBody: true,
          responseHeader: true,
        ),
      ]);
    }
    return dio;
  }

  /// NetworkHelper.get(Endpoint.LOGIN,params:
  /// {
  ///   "email" : email,
  ///   "password" : password,
  /// },
  /// );
  Future<Response> get({
    required String endPoint,
    Map<String, dynamic>? params,
    bool withToken = true,
  }) async {
    try {
      var response = await _dio.get(endPoint,
          queryParameters: params, options: await _configureOptions(withToken));
      return response;
    } catch (e) {
      throw ErrorHandler.handle(e).failure!;
    }
  }

  Future<Response> post({
    required String endPoint,
    dynamic data,
    Map<String, dynamic>? params,
    bool withToken = true,
  }) async {
    try {
      var response = await _dio.post(endPoint,
          data: data,
          queryParameters: params,
          options: await _configureOptions(withToken));
      return response;
    } catch (e) {
      throw ErrorHandler.handle(e).failure!;
    }
  }

  Future<Response> patch({
    required String endPoint,
    dynamic data,
    Map<String, dynamic>? params,
    bool withToken = true,
  }) async {
    try {
      var response = await _dio.patch(endPoint,
          data: data,
          queryParameters: params,
          options: await _configureOptions(withToken));
      return response;
    } catch (e) {
      throw ErrorHandler.handle(e).failure!;
    }
  }

  Future<Response> put({
    required String endPoint,
    dynamic data,
    Map<String, dynamic>? params,
    bool withToken = true,
  }) async {
    try {
      var response = await _dio.put(endPoint,
          data: data,
          queryParameters: params,
          options: await _configureOptions(withToken));
      return response;
    } catch (e) {
      throw ErrorHandler.handle(e).failure!;
    }
  }

  Future<Response> delete({
    required String endPoint,
    Map<String, dynamic>? params,
    bool withToken = true,
  }) async {
    try {
      var response = await _dio.delete(
        endPoint,
        queryParameters: params,
        options: await _configureOptions(withToken),
      );
      return response;
    } catch (e) {
      throw ErrorHandler.handle(e).failure!;
    }
  }
  Future<Options> _configureOptions(bool withToken) async {
    Options options = Options();
    Map<String, dynamic> headers = {
      'Accept': 'application/json',
    };
    if (withToken) {
      var token = await Caching.instance?.readSecret(CachingKey.REFRESH_TOKEN);
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }
    options.headers = headers;
    return options;
  }
}
