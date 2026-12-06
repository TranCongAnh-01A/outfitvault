import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import 'url_utils.dart';

/// Opens [url] in the browser/app, only when it is a valid http(s) link (T04).
Future<void> openLink(BuildContext context, String url) async {
  final uri = parseHttpUrl(url);
  final messenger = ScaffoldMessenger.of(context);
  if (uri == null) {
    messenger.showSnackBar(
      const SnackBar(content: Text('Link không hợp lệ nên không mở được.')),
    );
    return;
  }
  var ok = false;
  try {
    ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
  } on Object {
    ok = false;
  }
  if (!ok) {
    messenger.showSnackBar(
      const SnackBar(
        content: Text('Không mở được link. Hãy thử sao chép link.'),
      ),
    );
  }
}

Future<void> copyLink(BuildContext context, String url) async {
  await Clipboard.setData(ClipboardData(text: url));
  if (context.mounted) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Đã sao chép link.')));
  }
}
