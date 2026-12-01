import 'dart:convert';

class DockSlot {
  final String id; // stable slot id for persistence
  final String? packageName; // null or empty means unassigned
  final String defaultLabel;
  final String defaultIconKey; // semantic key: video,music,zlink,maps,apps
  final bool locked;

  const DockSlot({
    required this.id,
    required this.packageName,
    required this.defaultLabel,
    required this.defaultIconKey,
    this.locked = false,
  });

  bool get isApps => defaultIconKey == 'apps' || id == '__apps__';
  bool get isEmpty => packageName == null || packageName!.isEmpty;

  DockSlot copyWith({String? packageName, bool clearPackage = false}) {
    return DockSlot(
      id: id,
      packageName: clearPackage ? null : (packageName ?? this.packageName),
      defaultLabel: defaultLabel,
      defaultIconKey: defaultIconKey,
      locked: locked,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'packageName': packageName,
        'defaultLabel': defaultLabel,
        'defaultIconKey': defaultIconKey,
        'locked': locked,
      };

  factory DockSlot.fromMap(Map<String, dynamic> map) => DockSlot(
        id: map['id'] as String? ?? '',
        packageName: map['packageName'] as String?,
        defaultLabel: map['defaultLabel'] as String? ?? 'App',
        defaultIconKey: map['defaultIconKey'] as String? ?? 'app',
        locked: map['locked'] as bool? ?? false,
      );

  String toJson() => jsonEncode(toMap());
  factory DockSlot.fromJson(String s) => DockSlot.fromMap(jsonDecode(s) as Map<String, dynamic>);

  static List<DockSlot> defaults() => const [
        DockSlot(id: 'slot_1', packageName: null, defaultLabel: 'Video', defaultIconKey: 'video'),
        DockSlot(id: 'slot_2', packageName: null, defaultLabel: 'Music', defaultIconKey: 'music'),
        DockSlot(id: 'slot_3', packageName: null, defaultLabel: 'ZLink', defaultIconKey: 'zlink'),
        DockSlot(id: 'slot_4', packageName: null, defaultLabel: 'Maps', defaultIconKey: 'maps'),
        DockSlot(id: 'slot_apps', packageName: '__apps__', defaultLabel: 'Apps', defaultIconKey: 'apps', locked: true),
      ];
}
