class InstalledPackage {
  const InstalledPackage({
    required this.packageName,
    required this.versionCode,
    required this.versionName,
    required this.label,
  });

  final String packageName;
  final int versionCode;
  final String versionName;
  final String label;

  factory InstalledPackage.fromMap(Map<dynamic, dynamic> map) {
    return InstalledPackage(
      packageName: '${map['packageName'] ?? ''}',
      versionCode: _int(map['versionCode']),
      versionName: '${map['versionName'] ?? ''}',
      label: '${map['label'] ?? ''}',
    );
  }
}

class ApkInfo {
  const ApkInfo({
    required this.packageName,
    required this.versionCode,
    required this.versionName,
    required this.sizeBytes,
    this.signerSha256,
  });

  final String packageName;
  final int versionCode;
  final String versionName;
  final int sizeBytes;
  final String? signerSha256;

  factory ApkInfo.fromMap(Map<dynamic, dynamic> map) {
    return ApkInfo(
      packageName: '${map['packageName'] ?? ''}',
      versionCode: _int(map['versionCode']),
      versionName: '${map['versionName'] ?? ''}',
      sizeBytes: _int(map['sizeBytes']),
      signerSha256: map['signerSha256'] is String
          ? map['signerSha256'] as String
          : null,
    );
  }
}

int _int(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value) ?? 0;
  return 0;
}
