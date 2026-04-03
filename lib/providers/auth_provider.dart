import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/user.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class AuthProvider extends ChangeNotifier {
  final _dio = Dio(BaseOptions(baseUrl: dotenv.get('API_BASE_URL')));
  final _storage = const FlutterSecureStorage();
  
  User? _user;
  bool _isLoading = false;

  User? get user => _user;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _user != null;

  Future<void> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _dio.post('/auth/login', data: {
        'email': email,
        'password': password,
      });

      final token = response.data['accessToken'];
      await _storage.write(key: 'jwt', value: token);

      _user = User.fromJson(response.data['user']);
      
    } on DioException catch (e) {
      if (e.response != null && e.response?.data != null) {
        final errorMessage = e.response?.data['message'] ?? "An error occurred";
        throw Exception(errorMessage);
      } else {
        throw Exception("Server unreachable. Check your connection.");
      }
    }
     catch (e) {
      rethrow; 
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void logout() async {
    await _storage.delete(key: 'jwt');
    _user = null;
    notifyListeners();
  }
}