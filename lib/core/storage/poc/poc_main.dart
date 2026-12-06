// Debug-only entry point for the Phase A3 proof of concept.
//
//   flutter run -t lib/core/storage/poc/poc_main.dart
//
// It is not referenced by lib/main.dart, so release builds never include it.
// It works in its own folder (`<app support>/poc`) and never touches real data.
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../platform/document_bridge.dart';
import '../dataset_paths.dart';
import 'poc_runner.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  runApp(const _PocApp());
}

class _PocApp extends StatelessWidget {
  const _PocApp();

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'OutfitVault PoC (debug)',
    theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
    home: const _PocPage(),
  );
}

class _PocPage extends StatefulWidget {
  const _PocPage();

  @override
  State<_PocPage> createState() => _PocPageState();
}

class _PocPageState extends State<_PocPage> {
  final _bridge = DocumentBridge();
  final _log = StringBuffer();
  bool _busy = false;
  PocRunner? _runner;
  DatasetPaths? _paths;

  void _say(String text) => setState(() => _log.writeln(text));

  Future<PocRunner> _ensureRunner() async {
    if (_runner != null) return _runner!;
    final base = await getApplicationSupportDirectory();
    _paths = DatasetPaths(p.join(base.path, 'poc'));
    return _runner = PocRunner(paths: _paths!);
  }

  Future<void> _guard(String title, Future<void> Function() body) async {
    if (_busy) return;
    setState(() => _busy = true);
    _say('▶ $title');
    final watch = Stopwatch()..start();
    try {
      await body();
      _say('✔ xong sau ${watch.elapsedMilliseconds} ms');
    } on Object catch (e) {
      _say('✖ lỗi: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _runPipeline() => _guard('Snapshot → ZIP → khôi phục', () async {
    final runner = await _ensureRunner();
    await runner.cleanUp();
    _say((await runner.runAll()).toText());
  });

  Future<void> _exportToPicker() => _guard('Xuất ZIP qua SAF', () async {
    final runner = await _ensureRunner();
    await runner.cleanUp();
    final steps = <PocStep>[];
    final source = await runner.seedSource(steps);
    final zip = await runner.createZip(source, steps);
    await source.close();
    final localHash = await _hash(zip.file);
    _say(
      'ZIP local ${zip.file.lengthSync()} B, sha256 ${localHash.substring(0, 12)}…',
    );
    final uri = await _bridge.pickCreateDocument(
      suggestedName: 'outfitvault_poc.zip',
    );
    if (uri == null) {
      _say('Người dùng hủy picker (không ghi gì).');
      return;
    }
    _say('Đã chọn: ${Uri.parse(uri).host}');
    final bytes = await _bridge.copyFileToUri(
      sourcePath: zip.file.path,
      uri: uri,
      operationId: 'poc-export',
    );
    _say('Đã ghi $bytes B ra đích.');
  });

  Future<void> _importFromPicker() => _guard(
    'Nhập ZIP qua SAF và xác minh',
    () async {
      final runner = await _ensureRunner();
      final uri = await _bridge.pickOpenDocument();
      if (uri == null) {
        _say('Người dùng hủy picker.');
        return;
      }
      _say('Đã chọn: ${Uri.parse(uri).host}');
      final dest = File(p.join(_paths!.stagingDir, 'poc_import.zip'));
      final bytes = await _bridge.copyUriToFile(
        uri: uri,
        destPath: dest.path,
        maxBytes: 512 * 1024 * 1024,
        operationId: 'poc-import',
      );
      _say('Đã đọc $bytes B, sha256 ${(await _hash(dest)).substring(0, 12)}…');
      final steps = <PocStep>[];
      await runner.restoreAndVerify(dest, 'poc-restored-saf', steps);
      for (final s in steps) {
        _say('• ${s.name}: ${s.millis} ms — ${s.detail}');
      }
    },
  );

  Future<String> _hash(File f) => PocRunner.sha256Of(f);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('PoC snapshot / SAF (debug)')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FilledButton(
              onPressed: _busy ? null : _runPipeline,
              child: const Text('1. Chạy snapshot → ZIP → khôi phục'),
            ),
            const SizedBox(height: 8),
            FilledButton.tonal(
              onPressed: _busy ? null : _exportToPicker,
              child: const Text('2. Xuất ZIP ra nơi chọn (SAF)'),
            ),
            const SizedBox(height: 8),
            FilledButton.tonal(
              onPressed: _busy ? null : _importFromPicker,
              child: const Text('3. Chọn ZIP và khôi phục thử'),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: SingleChildScrollView(
                child: SelectableText(
                  _log.toString(),
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
