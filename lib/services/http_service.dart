import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:http_interceptor/http_interceptor.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthInterceptor implements InterceptorContract {
  @override
  Future<RequestData> interceptRequest({required RequestData data}) async {
    try {
      // Skip adding token for login endpoint
      if (!data.url.toString().contains('login')) {
        final prefs = await SharedPreferences.getInstance();
        final token = prefs.getString('auth_token');

        if (token != null) {
          data.headers['Authorization'] = 'Bearer $token';
        }
      }

      // Always set content type
      data.headers['Content-Type'] = 'application/json';
      return data;
    } catch (e) {
      return data;
    }
  }

  @override
  Future<ResponseData> interceptResponse({required ResponseData data}) async =>
      data;
}

class HttpService {
  static final InterceptedClient _client = InterceptedClient.build(
    interceptors: [AuthInterceptor()],
  );

  static Future<http.Response> get(String url,
      {Map<String, String>? headers}) async {
    return await _client.get(
      Uri.parse(url),
      headers: headers,
    );
  }

  static Future<http.Response> post(
    String url, {
    Map<String, String>? headers,
    dynamic body,
  }) async {
    final defaultHeaders = {
      'Content-Type': 'application/json',
      ...?headers,
    };

    return await _client.post(
      Uri.parse(url),
      headers: defaultHeaders,
      body: body != null ? jsonEncode(body) : null,
    );
  }

  // Add other HTTP methods as needed (PUT, DELETE, etc.)

  // Make sure to close the client when it's no longer needed
  static void close() {
    _client.close();
  }
}
