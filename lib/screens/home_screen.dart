import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:soil_humidity/providers/auth_provider.dart';
import 'package:soil_humidity/screens/device_screen.dart';
import '../providers/device_provider.dart';
import '../models/device.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!mounted) return; 
    context.read<DeviceProvider>().fetchDevices();
  });
  }

  @override
  Widget build(BuildContext context) {
    final deviceProvider = context.watch<DeviceProvider>();
    final authProvider = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text("My Devices"),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => deviceProvider.fetchDevices(),
          ),  
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => authProvider.logout(),
          )
        ],
      ),
      body: deviceProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: deviceProvider.devices.length ,
              itemBuilder: (context, index) {
                final device = deviceProvider.devices[index];
                return DeviceCard(device: device);
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // TODO trigger add device modal
          print("Add device button pressed");
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

class DeviceCard extends StatelessWidget {
  final Device device;
  const DeviceCard({super.key, required this.device});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DeviceDetailScreen(deviceId: device.id), 
        ),
      );
      },
      child: Card(
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(device.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Icon(
                  Icons.circle,
                  color: device.connected ? Colors.green : Colors.grey,
                  size: 12,
                ),
              ],
            ),
            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStat(Icons.water_drop, "${device.lastHumidity ?? '--'}%", "Humidity"),
                _buildStat(Icons.thermostat, "${device.lastTemperature ?? '--'}°C", "Temp"),
              ],
            ),
          ],
        ),
      ),
      )
    );
  }

  Widget _buildStat(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, color: Colors.blue),
        Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }
}

class AddDeviceCard extends StatelessWidget {
  const AddDeviceCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2, 
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade300, width: 1), 
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          // TODO trigger modal
          print("Add device tapped");
        },
        child: const Padding(
          padding: EdgeInsets.symmetric(vertical: 10.0), 
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.add_circle_outline, size: 40, color: Colors.blue),
            ],
          ),
        ),
      ),
    );
  }
}