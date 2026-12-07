import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app_host.dart';
import 'app/bootstrap.dart';
import 'app/recovery_error_app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // UX2-10: the layouts are made for a phone held upright; landscape cut
  // Home cards and the create form, so the app stays in portrait.
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  final prefs = await SharedPreferences.getInstance();
  final result = await bootstrap();
  if (result.needsAttention) {
    runApp(const RecoveryErrorApp());
    return;
  }
  runApp(
    AppHost(
      paths: result.paths,
      initialDatasetId: result.datasetId!,
      prefs: prefs,
    ),
  );
}
