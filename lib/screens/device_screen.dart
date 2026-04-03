
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:soil_humidity/providers/device_provider.dart';
import 'package:soil_humidity/screens/ble_scan_screen.dart';
import '../providers/socket_provider.dart';

class DeviceDetailScreen extends StatefulWidget {
  final int deviceId;
  const DeviceDetailScreen({super.key, required this.deviceId});

  @override
  State<DeviceDetailScreen> createState() => _DeviceDetailScreenState();
}

class _DeviceDetailScreenState extends State<DeviceDetailScreen> {
  late SocketProvider socketProvider;
  late DeviceProvider deviceProvider;

  @override 
  void initState() {
    super.initState();

    socketProvider = context.read<SocketProvider>();
    deviceProvider = context.read<DeviceProvider>();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return; 
      deviceProvider.fetchDevice(widget.deviceId);
      socketProvider.connect(widget.deviceId);
    });
  }

  @override
  void dispose() {
    socketProvider.disconnect();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final liveHumidity = context.watch<SocketProvider>().liveHumidity;
    final liveTemperature = context.watch<SocketProvider>().liveTemperature;
    final device = context.watch<DeviceProvider>().selectedDevice;

    return Scaffold(
      appBar: AppBar(
        title: Text(device?.name ?? "Device Details"),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => deviceProvider.fetchDevice(widget.deviceId),
          ),
        ],
        ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text("Live Soil Humidity", style: TextStyle(fontSize: 18)),
            const SizedBox(height: 20),
            Text(
              "${liveHumidity ?? device?.lastHumidity ?? '--'}%",
              style: TextStyle(
                fontSize: 80,
                fontWeight: FontWeight.bold,
                color: _getHumidityColor(liveHumidity ?? device?.lastHumidity),
              ),
            ),
            const Text("Live Temperature", style: TextStyle(fontSize: 18)),
            const SizedBox(height: 20),
            Text(
              "${liveTemperature ?? device?.lastTemperature ?? '--'}°C",
              style: TextStyle(
                fontSize: 80,
                fontWeight: FontWeight.bold,
                color: _getTemperatureColor(liveTemperature ?? device?.lastTemperature),
              ),
            ),
            const SizedBox(height: 10),
            if (device?.connected == true)
              const Text("● Live", style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold))
            else
              const Text("Connecting...", style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: device?.connected == true ? () => socketProvider.sendWateringCommand(widget.deviceId) : null,
              child: const Text("Water Now"),
            ), 
            ElevatedButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const BleScanScreen()),
              ),
              child: const Text('Setup New Device'),
        )

          ],
        ),
      ),
    );
  }

  Color _getHumidityColor(int? val) {
    if (val == null) return Colors.grey;
    if (val < 30) return Colors.red;
    if (val < 60) return Colors.orange;
    return Colors.blue;
  }

  Color _getTemperatureColor(double? val) {
    if (val == null) return Colors.grey;
    if (val < 15) return Colors.blue;
    if (val < 30) return Colors.orange;
    return Colors.red;
  }
}

