import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../api/api_client.dart';
import '../api/endpoints.dart';
import '../../models/auth_request.dart';
import '../../models/register_request.dart';
import '../../models/auth_response.dart';

class AuthService {
  final Dio _dio = ApiClient().dio;
  final _storage = const FlutterSecureStorage();


  Future<bool> login(String email, String password) async {
    try {
      final request = AuthRequest(email: email, password: password);
      final response = await _dio.post(
        Endpoints.login,
        data: request.toJson(),
      );

      final authResponse = AuthResponse.fromJson(response.data);
      await _storage.write(key: 'jwt_token', value: authResponse.accessToken);
      return true;
    } on DioException catch (e) {
      String message = 'Login failed';
      if (e.response?.statusCode == 401) {
        message = 'Invalid email or password';
      } else if (e.response?.data is Map && e.response?.data['message'] != null) {
        message = e.response?.data['message'];
      }
      throw Exception(message);
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }


  Future<bool> register(String email, String password) async {
    try {
      final request = RegisterRequest(email: email, password: password);
      final response = await _dio.post(
        Endpoints.register,
        data: request.toJson(),
      );

      if (response.statusCode == 200) {
        final authResponse = AuthResponse.fromJson(response.data);
        await _storage.write(key: 'jwt_token', value: authResponse.accessToken);
        return true;
      }
      return false;
    } on DioException catch (e) {
      String message = 'Registration failed';
      if (e.response?.statusCode == 400) {
        message = e.response?.data['message'] ?? 'Invalid input';
      } else if (e.response?.data is Map && e.response?.data['message'] != null) {
        message = e.response?.data['message'];
      }
      throw Exception(message);
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  Future<void> logout() async {
    await _storage.delete(key: 'jwt_token');
  }

  Future<bool> isLoggedIn() async {
    final token = await _storage.read(key: 'jwt_token');
    return token != null;
  }
}
