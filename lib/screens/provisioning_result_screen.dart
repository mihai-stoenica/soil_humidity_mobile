import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/provisioning_provider.dart';
import '../../models/provisioning_model.dart';

class ProvisioningResultScreen extends StatelessWidget {
  const ProvisioningResultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ProvisioningProvider>().state;
    final success = state.step == ProvisioningStep.done;

    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                success ? Icons.check_circle_rounded : Icons.cancel_rounded,
                size: 80,
                color: success ? Colors.green : Colors.red,
              ),
              const SizedBox(height: 24),
              Text(
                success ? 'Device Provisioned!' : 'Provisioning Failed',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                success
                    ? 'Your ESP32 is now connected to ${state.selectedSsid}.'
                    : state.error ?? 'Something went wrong.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              FilledButton(
                onPressed: () {
                  context.read<ProvisioningProvider>().reset();
                  Navigator.popUntil(context, (r) => r.isFirst);
                },
                child: Text(success ? 'Done' : 'Try Again'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}