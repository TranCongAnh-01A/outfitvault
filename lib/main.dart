import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app_host.dart';
import 'app/bootstrap.dart';
import 'app/recovery_error_app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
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
