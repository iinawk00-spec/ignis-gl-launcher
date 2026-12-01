import 'dart:typed_data';

class AppEntry {
  final String packageName;
  final String label;
  final Uint8List? iconBytes; // cached from native; may be null
  final bool isLaunchable;

  const AppEntry({
    required this.packageName,
    required this.label,
    this.iconBytes,
    this.isLaunchable = true,
  });

  AppEntry copyWith({Uint8List? iconBytes}) => AppEntry(
        packageName: packageName,
        label: label,
        iconBytes: iconBytes ?? this.iconBytes,
        isLaunchable: isLaunchable,
      );
}
