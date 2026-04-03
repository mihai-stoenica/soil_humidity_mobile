import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:stomp_dart_client/stomp_dart_client.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class SocketProvider extends ChangeNotifier {
  StompClient? _client;
  final _storage = const FlutterSecureStorage();
  
  int? liveHumidity;
  double? liveTemperature;

  void connect(int deviceId) async {

    final token = await _storage.read(key: 'jwt');

    _client = StompClient(
      config: StompConfig(
        url: dotenv.get('WS_URL'), 
        onConnect: (frame) => _onConnect(frame, deviceId),
        stompConnectHeaders: {
          'Authorization': 'Bearer $token',
        },
        webSocketConnectHeaders: {
          'Authorization': 'Bearer $token',
        },
        onWebSocketError: (e) => print("WS Error: $e"),
        onStompError: (d) => print("STOMP Error: $d"),
      ),
    );

    _client!.activate();
  }

  void _onConnect(StompFrame frame, int deviceId) {
    _client!.subscribe(
      destination: '/topic/device/$deviceId', 
      callback: (frame) {
        if (frame.body == null || frame.body!.isEmpty) return;

        final data = jsonDecode(frame.body!);
          
        if (data['humidity'] != null) {
            liveHumidity = int.tryParse(data['humidity'].toString());
        }

        if (data['temperature'] != null) {
            liveTemperature = double.tryParse(data['temperature'].toString());
        }

        notifyListeners();
      },
    );
  }

  void sendWateringCommand(int deviceId) {
    if (_client == null || !_client!.connected) return;

    _client!.send(
      destination: '/app/user', 
      body: jsonEncode({"command": 1, "deviceId": deviceId}),
    );
  }

  void disconnect() {
    _client?.deactivate();
    _client = null;
    liveHumidity = null;
    liveTemperature = null;
  }
}