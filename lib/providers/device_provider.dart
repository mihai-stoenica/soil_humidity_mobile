import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../models/device.dart';

class DeviceProvider extends ChangeNotifier {
  final _dio = Dio(BaseOptions(baseUrl: dotenv.get('API_BASE_URL')));
  final _storage = const FlutterSecureStorage();

  List<Device> _devices = [];
  Device? _selectedDevice;
  bool _isLoading = false;

  List<Device> get devices => _devices;
  Device? get selectedDevice => _selectedDevice;
  bool get isLoading => _isLoading;

  Future<void> fetchDevices() async {
    _isLoading = true;
    notifyListeners();

    try {
      final token = await _storage.read(key: 'jwt');
      final response = await _dio.get(
        '/devices/', 
        options: Options(headers: {
          "Authorization": "Bearer $token",
        }),
      );

      final List<dynamic> data = response.data;
      _devices = data.map((json) => Device.fromJson(json)).toList();
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchDevice(int deviceId) async {
    _isLoading = true;
    notifyListeners();

    try {
      final token = await _storage.read(key: 'jwt');
      final response = await _dio.get(
        '/devices/', 
        options: Options(headers: {
          "Authorization": "Bearer $token",
        }),
      );

      final List<dynamic> data = response.data;
      _selectedDevice = data.map((json) => Device.fromJson(json)).firstWhere((d) => d.id == deviceId);
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

}