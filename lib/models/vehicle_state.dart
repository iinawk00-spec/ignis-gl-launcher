class VehicleState {
  final bool obdConnected;
  final String? obdDeviceName;
  final double? speedKmh; // from OBD if selected
  final double? batteryVoltage;
  final double? engineCoolantTempC;
  final bool reverseCameraSupported;
  final String? statusMessage;

  const VehicleState({
    this.obdConnected = false,
    this.obdDeviceName,
    this.speedKmh,
    this.batteryVoltage,
    this.engineCoolantTempC,
    this.reverseCameraSupported = false,
    this.statusMessage,
  });

  static const empty = VehicleState(statusMessage: 'OBD2 not connected');

  factory VehicleState.fromMap(Map<dynamic, dynamic> map) {
    double? d(String k) => (map[k] as num?)?.toDouble();
    return VehicleState(
      obdConnected: map['obdConnected'] as bool? ?? false,
      obdDeviceName: map['obdDeviceName'] as String?,
      speedKmh: d('speedKmh'),
      batteryVoltage: d('batteryVoltage'),
      engineCoolantTempC: d('engineCoolantTempC'),
      reverseCameraSupported: map['reverseCameraSupported'] as bool? ?? false,
      statusMessage: map['statusMessage'] as String?,
    );
  }
}
