enum ProvisioningStep { scan, selectNetwork, provision, done }

class ProvisioningState {
  final List<String> devices;
  final List<String> networks;
  final String? selectedDevice;
  final String? selectedSsid;
  final ProvisioningStep step;
  final bool isLoading;
  final String? error;

  const ProvisioningState({
    this.devices = const [],
    this.networks = const [],
    this.selectedDevice,
    this.selectedSsid,
    this.step = ProvisioningStep.scan,
    this.isLoading = false,
    this.error,
  });

  ProvisioningState copyWith({
    List<String>? devices,
    List<String>? networks,
    String? selectedDevice,
    String? selectedSsid,
    ProvisioningStep? step,
    bool? isLoading,
    String? error,
  }) {
    return ProvisioningState(
      devices: devices ?? this.devices,
      networks: networks ?? this.networks,
      selectedDevice: selectedDevice ?? this.selectedDevice,
      selectedSsid: selectedSsid ?? this.selectedSsid,
      step: step ?? this.step,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}