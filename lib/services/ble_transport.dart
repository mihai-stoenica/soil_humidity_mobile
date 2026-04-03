import 'dart:async';
import 'dart:typed_data';
import 'package:esp_provisioning_ble/esp_provisioning_ble.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter/foundation.dart';

class BleTransport extends ProvTransport {
  final BluetoothDevice device;

  static const Map<String, String> _endpointToUuid = {
    'proto-ver': 'ff50',
    'prov-session': 'ff51',
    'prov-config': 'ff52',
    'prov-scan': 'ff53',
    'prov-ctrl': 'ff54',
  };

  final Map<String, BluetoothCharacteristic> _chars = {};

  BleTransport(this.device);

  // ─────────────────────────────────────────────────────────────
  // CONNECT
  // ─────────────────────────────────────────────────────────────
  @override
  Future<bool> connect() async {
    try {
      await device.connect(
        license: License.free,
        timeout: const Duration(seconds: 10),
        autoConnect: false,
      );

      if (defaultTargetPlatform == TargetPlatform.android) {
        try {
          await device.requestMtu(256);
        } catch (_) {}

        int retry = 0;
        while (device.mtuNow < 100 && retry < 10) {
          await Future.delayed(const Duration(milliseconds: 200));
          retry++;
        }
        debugPrint("MTU: ${device.mtuNow}");
      }

      final services = await device.discoverServices();

      _chars.clear();

      for (final s in services) {
        for (final c in s.characteristics) {
          final uuid = c.characteristicUuid.str.toLowerCase();

          for (final entry in _endpointToUuid.entries) {
            if (uuid.endsWith(entry.value) || uuid.contains(entry.value)) {
              _chars[entry.key] = c;
              debugPrint("Mapped ${entry.key} -> $uuid");
            }
          }
        }
      }

      for (final entry in _chars.entries) {
        final c = entry.value;

        await c.setNotifyValue(true);
        debugPrint("Notifications FORCED for ${entry.key}");
      }

      debugPrint("Mapped characteristics: ${_chars.keys}");

      await Future.delayed(const Duration(milliseconds: 500));

      return true;
    } catch (e) {
      debugPrint("BLE connect error: $e");
      return false;
    }
  }

  @override
  Future<Uint8List> sendReceive(String epName, Uint8List data) async {
    final char = _chars[epName];
    if (char == null) {
      throw Exception('Endpoint $epName not found');
    }

    // Write request
    await char.write(
      data.toList(),
      withoutResponse: false,
    );

    // ESP32 needs time to process crypto
    await Future.delayed(const Duration(milliseconds: 500));

    // Read response (ESP32 stores it internally)
    final result = await char.read();

    if (result.isEmpty) {
      throw Exception("Empty response from $epName");
    }

    return Uint8List.fromList(result);
  }

  // ─────────────────────────────────────────────────────────────
  // CHECK CONNECTION
  // ─────────────────────────────────────────────────────────────
  @override
  Future<bool> checkConnect() async {
    try {
      return device.isConnected;
    } catch (_) {
      return false;
    }
  }

  // ─────────────────────────────────────────────────────────────
  // DISCONNECT
  // ─────────────────────────────────────────────────────────────
  @override
  Future<bool> disconnect() async {
    try {
      await device.disconnect();
      return true;
    } catch (_) {
      return false;
    }
  }
}