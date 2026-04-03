import 'package:flutter/foundation.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:esp_provisioning_ble/esp_provisioning_ble.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/provisioning_model.dart';
import '../services/ble_transport.dart';

class ProvisioningProvider extends ChangeNotifier {
  ProvisioningState _state = const ProvisioningState();
  ProvisioningState get state => _state;

  EspProv? _prov;

  void _emit(ProvisioningState next) {
    _state = next;
    notifyListeners();
  }

  // ── 1. Permissions ────────────────────────────────────────────────────
  Future<bool> requestPermissions() async {
    final statuses = await [
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      Permission.locationWhenInUse,
    ].request();

    final allGranted = statuses.values.every((s) => s.isGranted);
    if (!allGranted) await openAppSettings();
    return allGranted;
  }

  // ── 2. Scan BLE devices ───────────────────────────────────────────────
  Future<void> scanBleDevices() async {
  _emit(_state.copyWith(isLoading: true, error: null, devices: []));

  try {
    // 1. Listen to the scan results stream actively
    final subscription = FlutterBluePlus.scanResults.listen((results) {
      final deviceNames = results
          .map((r) => r.device.platformName)
          .where((name) => name.isNotEmpty) 
          .toSet() // Remove duplicates
          .toList();
      
      _emit(_state.copyWith(devices: deviceNames));
    });

    // 2. Start the scan
    // Espressif devices usually use service UUID: "0000ffff-0000-1000-8000-00805f9b34fb" 
    // but starting with a clean scan is safer for debugging.
    await FlutterBluePlus.startScan(
      timeout: const Duration(seconds: 5),
      androidUsesFineLocation: true, 
    );

    // 3. Wait for scan to finish, then clean up
    await FlutterBluePlus.isScanning.where((scanning) => !scanning).first;
    await subscription.cancel();

    _emit(_state.copyWith(isLoading: false));
  } catch (e) {
    _emit(_state.copyWith(isLoading: false, error: e.toString()));
  }
}

  Future<void> selectDeviceAndScanWifi(String deviceName, String pop) async {
    _emit(_state.copyWith(selectedDevice: deviceName, isLoading: true, error: null));

    try {
      final results = FlutterBluePlus.lastScanResults;
      final result = results.firstWhere((r) => r.device.platformName == deviceName);
      final device = result.device;

      // 1. Force a disconnect first to clear the ESP32's internal "Session ID 0"
      if (device.isConnected) {
        await device.disconnect();
        await Future.delayed(const Duration(milliseconds: 500));
      }

      final transport = BleTransport(device);
      final connected = await transport.connect();
      
      if (!connected) throw Exception("Failed to connect to BLE transport");

      _prov = EspProv(
        transport: transport,
        security: Security1(
          pop: pop.trim().replaceAll(RegExp(r'\s+'), ''),
        ),
      );
      print("POP USED: '${pop.trim()}'");
      // 2. Small "Breathe" delay so the ESP32 registers the new connection 
      // before the heavy crypto handshake starts.
      await Future.delayed(const Duration(milliseconds: 500));

      final sessionStatus = await _prov!.establishSession();
      if (sessionStatus != EstablishSessionStatus.connected) {
        _emit(_state.copyWith(
          isLoading: false,
          error: 'Session failed: $sessionStatus. Check your PoP key.',
        ));
        return;
      }

      final wifiList = await _prov!.startScanWiFi();
      _emit(_state.copyWith(
        networks: wifiList.map((w) => w.ssid).whereType<String>().toList(),
        isLoading: false,
        step: ProvisioningStep.selectNetwork,
      ));
    } catch (e) {
      _emit(_state.copyWith(isLoading: false, error: e.toString()));
    }
  }

  // ── 4. Provision ──────────────────────────────────────────────────────
  Future<void> provision({
    required String pop,
    required String ssid,
    required String passphrase,
  }) async {
    if (_prov == null) return;
    _emit(_state.copyWith(selectedSsid: ssid, isLoading: true, step: ProvisioningStep.provision, error: null));

    try {
      await _prov!.sendWifiConfig(ssid: ssid, password: passphrase);
      await _prov!.applyWifiConfig();

      // Poll for result (up to 20 seconds)
      for (int i = 0; i < 10; i++) {
        await Future.delayed(const Duration(seconds: 2));
        final status = await _prov!.getStatus();
        if (status.state == WifiConnectionState.Connected) {
          _emit(_state.copyWith(isLoading: false, step: ProvisioningStep.done));
          return;
        } else if (status.state == WifiConnectionState.ConnectionFailed) {
          _emit(_state.copyWith(isLoading: false, error: 'WiFi connection failed: ${status.failedReason}'));
          return;
        }
      }
      _emit(_state.copyWith(isLoading: false, error: 'Timed out waiting for device to connect'));
    } catch (e) {
      _emit(_state.copyWith(isLoading: false, error: e.toString()));
    }
  }

  // ── Reset ─────────────────────────────────────────────────────────────
  void reset() {
    _prov = null;
    _emit(const ProvisioningState());
  }
}