/// Vietnamese number display: dots group thousands (`1.501`), a comma is the
/// decimal mark (`106,5 MB`), matching how prices are shown (UX-15).
String formatCount(int n) {
  final s = n.abs().toString();
  final out = StringBuffer(n < 0 ? '-' : '');
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) out.write('.');
    out.write(s[i]);
  }
  return out.toString();
}

/// `512 B`, `12 KB`, `106,5 MB`.
String formatBytes(int bytes) {
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) {
    return '${formatCount((bytes / 1024).round())} KB';
  }
  final mb = (bytes / (1024 * 1024)).toStringAsFixed(1).split('.');
  return '${formatCount(int.parse(mb[0]))},${mb[1]} MB';
}
