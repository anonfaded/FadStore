import 'package:intl/intl.dart';

String formatBytes(int? bytes) {
  if (bytes == null || bytes <= 0) return 'Unknown';
  const units = ['B', 'KB', 'MB', 'GB'];
  var value = bytes.toDouble();
  var unit = 0;
  while (value >= 1024 && unit < units.length - 1) {
    value /= 1024;
    unit++;
  }
  final decimals = value >= 100 || unit == 0 ? 0 : 1;
  return '${value.toStringAsFixed(decimals)} ${units[unit]}';
}

String formatCompactCount(int count) {
  if (count < 1000) return '$count';
  if (count < 1000000) {
    return '${(count / 1000).toStringAsFixed(count < 10000 ? 1 : 0)}K';
  }
  return '${(count / 1000000).toStringAsFixed(1)}M';
}

String formatDate(String raw) {
  final parsed = DateTime.tryParse(raw);
  if (parsed == null) return raw;
  return DateFormat.yMMMd().format(parsed);
}

String formatDateTime(DateTime value) {
  return DateFormat.yMMMd().add_jm().format(value.toLocal());
}

String formatRelativeDate(String raw) {
  final parsed = DateTime.tryParse(raw);
  if (parsed == null) return raw;
  final difference = DateTime.now().difference(parsed);
  if (difference.inDays >= 365) return formatDate(raw);
  if (difference.inDays >= 30) {
    final months = difference.inDays ~/ 30;
    return '$months mo ago';
  }
  if (difference.inDays >= 1) return '${difference.inDays}d ago';
  if (difference.inHours >= 1) return '${difference.inHours}h ago';
  return 'just now';
}

String initialsOf(String name) {
  final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
  if (words.isEmpty) return '?';
  if (words.length == 1) {
    return words.first.substring(0, 1).toUpperCase();
  }
  return (words.first.substring(0, 1) + words.last.substring(0, 1))
      .toUpperCase();
}
