import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/api_constants.dart';

class AuthService {
  static const String _tokenKey = 'auth_token';
  static const String _userEmailKey = 'user_email';

  static Future<bool> isAuthenticated() async {
    print('🔑 Checking authentication status...');
    try {
      final token = await getToken();
      final isAuth = token != null && token.isNotEmpty;
      print('🔍 Authentication status: ${isAuth ? 'AUTHENTICATED' : 'NOT AUTHENTICATED'}');
      return isAuth;
    } catch (e) {
      print('❌ Error checking authentication: $e');
      return false;
    }
  }

  static Future<String?> getToken() async {
    print('🔐 Retrieving auth token...');
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(_tokenKey);
      print(token != null ? '✅ Token found' : '❌ No token found');
      return token;
    } catch (e) {
      print('❌ Error getting token: $e');
      return null;
    }
  }

  static Future<Map<String, dynamic>> login(String email, String password) async {
    final loginUrl = '${ApiConstants.baseUrl}${ApiConstants.login}';
    print('\n🚀 Starting login process');
    print('🌐 API Base URL: ${ApiConstants.baseUrl}');
    print('🔗 Login Endpoint: $loginUrl');
    print('📧 Attempting login with email: $email');

    try {
      final response = await http.post(
        Uri.parse(loginUrl),
        headers: {
          ...ApiConstants.defaultHeaders,
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      ).timeout(
        ApiConstants.timeout,
        onTimeout: () {
          print('⏱️ Login request timed out after ${ApiConstants.timeout}');
          throw Exception('Login request timed out');
        },
      );

      print('\n📡 Login Response:');
      print('✅ Status Code: ${response.statusCode}');
      print('📦 Response Body: ${response.body}');

      final responseData = jsonDecode(utf8.decode(response.bodyBytes));

      if (response.statusCode == 200 || response.statusCode == 201) {
        final token = responseData['access_token'] ?? responseData['token'];
        if (token != null) {
          print('🔑 Token received: ${token.substring(0, 10)}...');
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString(_tokenKey, token);
          await prefs.setString(_userEmailKey, email);
          print('💾 Token and email saved to SharedPreferences');
          
          return {
            'success': true,
            'token': token,
            'user': responseData['user'] ?? {'email': email},
          };
        }
      }

      print('❌ Login failed: ${responseData['error'] ?? 'Unknown error'}');
      return {
        'success': false,
        'message': responseData['message'] ?? 'Error de autenticación',
        'error': responseData['error'] ?? 'Error desconocido',
        'statusCode': response.statusCode,
      };
    } on FormatException catch (e) {
      print('❌ Error parsing login response: $e');
      return {
        'success': false,
        'message': 'Error en el formato de la respuesta del servidor',
        'error': e.toString(),
      };
    } on http.ClientException catch (e) {
      print('🌐 Network error during login: $e');
      return {
        'success': false,
        'message': 'Error de conexión de red',
        'error': e.toString(),
      };
    } catch (e) {
      print('🔥 Unexpected login error: $e');
      return {
        'success': false,
        'message': 'Error inesperado: ${e.toString()}',
      };
    }
  }

  static Future<void> logout() async {
    print('\n👋 Starting logout process');
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_tokenKey);
      await prefs.remove(_userEmailKey);
      print('✅ Successfully logged out and cleared user data');
    } catch (e) {
      print('❌ Error during logout: $e');
      rethrow;
    }
  }

  static Future<String?> getUserEmail() async {
    print('\n📧 Retrieving user email...');
    try {
      final prefs = await SharedPreferences.getInstance();
      final email = prefs.getString(_userEmailKey);
      print(email != null ? '✅ Email found: $email' : '❌ No email found');
      return email;
    } catch (e) {
      print('❌ Error getting user email: $e');
      return null;
    }
  }
}