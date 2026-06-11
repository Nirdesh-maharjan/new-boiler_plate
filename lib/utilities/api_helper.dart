import 'package:dio/dio.dart';
import 'package:newboiler_plate/services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Sends an HTTP request using Dio and optionally saves an auth token.
///
/// - [endPoint]: API endpoint path.
/// - [method]: HTTP method to use.
/// - [baseURL]: Base URL for the request.
/// - [additionalHeaders]: Extra headers to include.
/// - [onSuccess]: Callback on successful response.
/// - [onFailure]: Callback on Dio errors.
/// - [data]: Request payload or query parameters.
/// - [saveToken]: Save token from response metadata to shared preferences.
Future<Response> allAPI(
  String endPoint, {
  HttpMethod method = HttpMethod.get,
  String baseURL = "https://jsonplaceholder.typicode.com",
  Map<String, dynamic> additionalHeaders = const {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
    'Authorization': 'BEARER_TOKEN',
  },
  void Function(Response response)? onSuccess,
  void Function(DioException error)? onFailure,
  Map<String, dynamic> data = const {},
  bool saveToken = false,
}) async {
  final prefs = await SharedPreferences.getInstance();
  String? token = prefs.getString("@Token");
  final headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
    if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    ...additionalHeaders,
  };

  final dio = Dio(
    BaseOptions(
      baseUrl: baseURL, // Your base URL
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: headers,
    ),
  );

  try {
    Response response;
    switch (method) {
      case HttpMethod.get:
        response = await dio.get(endPoint, queryParameters: data);
        break;
      case HttpMethod.post:
        response = await dio.post(endPoint, data: data);
        break;
      case HttpMethod.put:
        response = await dio.put(endPoint, data: data);
        break;
      case HttpMethod.delete:
        response = await dio.delete(endPoint, data: data);
        break;
      case HttpMethod.patch:
        response = await dio.patch(endPoint, data: data);
        break;
    }
    if (saveToken) {
      await prefs.setString(
        '@Token',
        response.data?['meta_data']?['access_token'],
      );
    }
    print("API Success -- $endPoint");
    print(response.data);
    onSuccess?.call(response);
    return response;
  } on DioException catch (e) {
    print("API Failure -- $endPoint");
    print(e.response?.data);
    onFailure?.call(e);
    rethrow;
  }
}
