class Device {
  final int id;
  final String name;
  final bool connected;
  final DateTime? lastSeen;
  final int? lastHumidity; 
  final double? lastTemperature;
  final int activePreset;

  Device({
    required this.id,
    required this.name,
    required this.connected,
    required this.lastSeen,
    this.lastHumidity,
    this.lastTemperature,
    required this.activePreset,
  });

  factory Device.fromJson(Map<String, dynamic> json) {
    return Device(
      id: json['id'] as int,
      name: json['name'] as String,
      connected: json['connected'] as bool,
      lastSeen: json['lastSeen'] != null 
        ? DateTime.parse(json['lastSeen'] as String) 
        : null, 
      lastHumidity: json['lastHumidity'] as int?,
      lastTemperature: json['lastTemperature']?.toDouble(), 
      activePreset: json['activePreset'] as int,
    );
  }
}