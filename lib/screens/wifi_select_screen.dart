import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/provisioning_provider.dart';
import 'provisioning_result_screen.dart';

class WifiSelectScreen extends StatefulWidget {
  final String pop;
  const WifiSelectScreen({super.key, required this.pop});

  @override
  State<WifiSelectScreen> createState() => _WifiSelectScreenState();
}

class _WifiSelectScreenState extends State<WifiSelectScreen> {
  String? _selectedSsid;
  final _passController = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _passController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ProvisioningProvider>().state;

    return Scaffold(
      appBar: AppBar(title: const Text('Select Network')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (state.isLoading) const LinearProgressIndicator(),

            const SizedBox(height: 8),

            DropdownButtonFormField<String>(
              value: _selectedSsid,
              decoration: const InputDecoration(
                labelText: 'WiFi Network',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.wifi),
              ),
              hint: const Text('Select a network'),
              items: state.networks
                  .map((ssid) => DropdownMenuItem(value: ssid, child: Text(ssid)))
                  .toList(),
              onChanged: (v) => setState(() => _selectedSsid = v),
            ),

            const SizedBox(height: 16),

            TextField(
              controller: _passController,
              obscureText: _obscure,
              decoration: InputDecoration(
                labelText: 'Password',
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.lock),
                suffixIcon: IconButton(
                  icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
              ),
            ),

            const SizedBox(height: 24),

            if (state.error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(state.error!, style: const TextStyle(color: Colors.red), textAlign: TextAlign.center),
              ),

            FilledButton(
              onPressed: _selectedSsid == null || state.isLoading ? null : _provision,
              child: state.isLoading
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Text('Provision Device'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _provision() async {
    await context.read<ProvisioningProvider>().provision(
      pop: widget.pop,
      ssid: _selectedSsid!,
      passphrase: _passController.text,
    );
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const ProvisioningResultScreen()),
      );
    }
  }
}