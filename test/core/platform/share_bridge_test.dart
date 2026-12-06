import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:outfitvault/core/platform/share_bridge.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  group('ShareBridge', () {
    const channel = MethodChannel('test/share');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

    tearDown(() => messenger.setMockMethodCallHandler(channel, null));

    test('takePending maps the payload and returns null when empty', () async {
      Object? reply = {'draftId': 'abc', 'text': 'https://x.vn'};
      messenger.setMockMethodCallHandler(channel, (_) async => reply);
      final bridge = ShareBridge(channel: channel);
      final got = await bridge.takePending();
      expect(got?.draftId, 'abc');
      expect(got?.text, 'https://x.vn');
      reply = null;
      expect(await bridge.takePending(), isNull);
    });

    test('a missing plugin means no share', () async {
      expect(await ShareBridge(channel: channel).takePending(), isNull);
    });
  });
}
