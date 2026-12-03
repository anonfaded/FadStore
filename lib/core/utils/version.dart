import '../../features/catalog/domain/catalog_models.dart';
import '../platform/package_models.dart';

class AppVersion implements Comparable<AppVersion> {
  const AppVersion(this.parts, this.preRelease);

  final List<int> parts;
  final List<String> preRelease;

  static AppVersion? tryParse(String raw) {
    var value = raw.trim();
    if (value.isEmpty) return null;
    if (value.startsWith('v') || value.startsWith('V')) {
      value = value.substring(1);
    }
    value = value.split('+').first;
    final dash = value.indexOf('-');
    final core = dash >= 0 ? value.substring(0, dash) : value;
    final pre = dash >= 0 ? value.substring(dash + 1) : '';

    final parts = <int>[];
    for (final part in core.split('.')) {
      final digits = part.replaceAll(RegExp(r'[^0-9]'), '');
      if (digits.isEmpty) continue;
      final parsed = int.tryParse(digits);
      if (parsed != null) parts.add(parsed);
    }
    if (parts.isEmpty) return null;
    return AppVersion(
      List.unmodifiable(parts),
      pre.trim().isEmpty
          ? const []
          : List.unmodifiable(pre.split(RegExp(r'[._-]'))),
    );
  }

  @override
  int compareTo(AppVersion other) {
    final length = parts.length > other.parts.length
        ? parts.length
        : other.parts.length;
    for (var i = 0; i < length; i++) {
      final left = i < parts.length ? parts[i] : 0;
      final right = i < other.parts.length ? other.parts[i] : 0;
      if (left != right) return left.compareTo(right);
    }

    if (preRelease.isEmpty && other.preRelease.isNotEmpty) return 1;
    if (preRelease.isNotEmpty && other.preRelease.isEmpty) return -1;

    final preLength = preRelease.length > other.preRelease.length
        ? preRelease.length
        : other.preRelease.length;
    for (var i = 0; i < preLength; i++) {
      if (i >= preRelease.length) return -1;
      if (i >= other.preRelease.length) return 1;
      final left = preRelease[i];
      final right = other.preRelease[i];
      final leftNumber = int.tryParse(left);
      final rightNumber = int.tryParse(right);
      final result = (leftNumber != null && rightNumber != null)
          ? leftNumber.compareTo(rightNumber)
          : left.compareTo(right);
      if (result != 0) return result;
    }
    return 0;
  }

  bool isLowerThan(AppVersion other) => compareTo(other) < 0;
}

bool isUpdateAvailable({
  required CatalogApp app,
  required InstalledPackage installed,
}) {
  if (app.versionCode > 0 && installed.versionCode > 0) {
    return installed.versionCode < app.versionCode;
  }

  final remote = AppVersion.tryParse(app.versionName);
  final local = AppVersion.tryParse(installed.versionName);
  if (remote != null && local != null) {
    return local.isLowerThan(remote);
  }

  return installed.versionName.trim() != app.versionName.trim();
}

String installedVersionLabel(InstalledPackage installed) {
  if (installed.versionName.trim().isNotEmpty) return installed.versionName;
  return '${installed.versionCode}';
}
