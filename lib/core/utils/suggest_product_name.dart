import 'url_utils.dart';

/// Default product name (spec 4.2): label -> link hostname -> generic.
String suggestProductName({String? label, String? url, required DateTime now}) {
  String two(int n) => n.toString().padLeft(2, '0');
  final date = '${two(now.day)}/${two(now.month)}';
  final trimmed = label?.trim() ?? '';
  if (trimmed.isNotEmpty) return '$trimmed – $date';
  final uri = url == null ? null : parseHttpUrl(url);
  if (uri != null) return '${hostLabel(uri)} – $date';
  return 'Món đồ – $date ${two(now.hour)}:${two(now.minute)}';
}
