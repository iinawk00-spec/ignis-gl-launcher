class TelemetryState {
  final double? cpuPercent; // 0..100
  final double? ramPercent;
  final int? ramUsedBytes;
  final int? ramTotalBytes;
  final double? storagePercent;
  final int? storageUsedBytes;
  final int? storageTotalBytes;
  final double? outsideTempC; // physical sensor only
  final String? outsideTempSource; // sensor/bt/none
  final double? headUnitTempC;
  final double? cpuTempC;
  final double? batteryVoltage;
  final double? engineCoolantTempC;
  final DateTime? updatedAt;

  const TelemetryState({
    this.cpuPercent,
    this.ramPercent,
    this.ramUsedBytes,
    this.ramTotalBytes,
    this.storagePercent,
    this.storageUsedBytes,
    this.storageTotalBytes,
    this.outsideTempC,
    this.outsideTempSource,
    this.headUnitTempC,
    this.cpuTempC,
    this.batteryVoltage,
    this.engineCoolantTempC,
    this.updatedAt,
  });

  static const empty = TelemetryState();

  TelemetryState copyWith({
    double? cpuPercent,
    double? ramPercent,
    int? ramUsedBytes,
    int? ramTotalBytes,
    double? storagePercent,
    int? storageUsedBytes,
    int? storageTotalBytes,
    double? outsideTempC,
    bool clearOutsideTemp = false,
    String? outsideTempSource,
    double? headUnitTempC,
    bool clearHeadUnitTemp = false,
    double? cpuTempC,
    bool clearCpuTemp = false,
    double? batteryVoltage,
    bool clearBatteryVoltage = false,
    double? engineCoolantTempC,
    bool clearEngineCoolant = false,
    DateTime? updatedAt,
  }) {
    return TelemetryState(
      cpuPercent: cpuPercent ?? this.cpuPercent,
      ramPercent: ramPercent ?? this.ramPercent,
      ramUsedBytes: ramUsedBytes ?? this.ramUsedBytes,
      ramTotalBytes: ramTotalBytes ?? this.ramTotalBytes,
      storagePercent: storagePercent ?? this.storagePercent,
      storageUsedBytes: storageUsedBytes ?? this.storageUsedBytes,
      storageTotalBytes: storageTotalBytes ?? this.storageTotalBytes,
      outsideTempC: clearOutsideTemp ? null : (outsideTempC ?? this.outsideTempC),
      outsideTempSource: outsideTempSource ?? this.outsideTempSource,
      headUnitTempC: clearHeadUnitTemp ? null : (headUnitTempC ?? this.headUnitTempC),
      cpuTempC: clearCpuTemp ? null : (cpuTempC ?? this.cpuTempC),
      batteryVoltage: clearBatteryVoltage ? null : (batteryVoltage ?? this.batteryVoltage),
      engineCoolantTempC: clearEngineCoolant ? null : (engineCoolantTempC ?? this.engineCoolantTempC),
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  factory TelemetryState.fromMap(Map<dynamic, dynamic> map) {
    double? d(String k) => (map[k] as num?)?.toDouble();
    int? i(String k) => (map[k] as num?)?.toInt();
    return TelemetryState(
      cpuPercent: d('cpuPercent'),
      ramPercent: d('ramPercent'),
      ramUsedBytes: i('ramUsedBytes'),
      ramTotalBytes: i('ramTotalBytes'),
      storagePercent: d('storagePercent'),
      storageUsedBytes: i('storageUsedBytes'),
      storageTotalBytes: i('storageTotalBytes'),
      outsideTempC: d('outsideTempC'),
      outsideTempSource: map['outsideTempSource'] as String?,
      headUnitTempC: d('headUnitTempC'),
      cpuTempC: d('cpuTempC'),
      batteryVoltage: d('batteryVoltage'),
      engineCoolantTempC: d('engineCoolantTempC'),
      updatedAt: DateTime.now(),
    );
  }
}
