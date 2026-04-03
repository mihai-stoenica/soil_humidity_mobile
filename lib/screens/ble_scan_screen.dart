import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/provisioning_provider.dart';
import 'wifi_select_screen.dart';

class BleScanScreen extends StatefulWidget {
  const BleScanScreen({super.key});

  @override
  State<BleScanScreen> createState() => _BleScanScreenState();
}

class _BleScanScreenState extends State<BleScanScreen> {
  final _popController = TextEditingController(text: 'abcd1234');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _init());
  }

  Future<void> _init() async {
    final provider = context.read<ProvisioningProvider>();
    final granted = await provider.requestPermissions();
    if (granted && mounted) {
      provider.scanBleDevices();
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Bluetooth permissions are required')),
      );
    }
  }

  @override
  void dispose() {
    _popController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ProvisioningProvider>().state;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Find ESP32 Device'),
        actions: [
          if (!state.isLoading)
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () => context.read<ProvisioningProvider>().scanBleDevices(),
            ),
        ],
      ),
      body: Column(
        children: [
          // PoP input
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _popController,
              decoration: const InputDecoration(
                labelText: 'Proof of Possession',
                hintText: 'e.g. abcd1234',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.key),
              ),
            ),
          ),

          if (state.isLoading)
            const LinearProgressIndicator(),

          if (state.error != null)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(state.error!, style: const TextStyle(color: Colors.red)),
            ),

          // Device list
          Expanded(
            child: state.devices.isEmpty && !state.isLoading
                ? const Center(child: Text('No devices found.\nMake sure your ESP32 is in provisioning mode.', textAlign: TextAlign.center))
                : ListView.builder(
                    itemCount: state.devices.length,
                    itemBuilder: (context, i) {
                      final deviceName = state.devices[i];
                      return ListTile(
                        leading: const Icon(Icons.bluetooth),
                        title: Text(deviceName),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () async {
                          await context
                              .read<ProvisioningProvider>()
                              .selectDeviceAndScanWifi(deviceName, _popController.text);
                          if (mounted && context.read<ProvisioningProvider>().state.error == null) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => WifiSelectScreen(pop: _popController.text),
                              ),
                            );
                          }
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}