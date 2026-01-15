import 'package:http_interceptor/http_interceptor.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthInterceptor implements InterceptorContract {
  @override
  Future<RequestData> interceptRequest({required RequestData data}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');
      if (token != null && token.isNotEmpty) {
        data.headers['Authorization'] = 'Bearer $token';
        print('🔑 Token added to request headers');
      } else {
        print('⚠️ No auth token found in SharedPreferences');
      }
    } catch (e) {
      print('❌ Error in AuthInterceptor: $e');
    }
    return data;
  }

  @override
  Future<ResponseData> interceptResponse({required ResponseData data}) async {
    return data;
  }
}
