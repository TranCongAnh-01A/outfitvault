import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:outfitvault/core/platform/document_bridge.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel(DocumentBridge.channelName);
  final calls = <MethodCall>[];
  Object? Function(MethodCall call) handler = (_) => null;

  setUp(() {
    calls.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          calls.add(call);
          return handler(call);
        });
  });
  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('pickCreateDocument passes name and mime, returns the URI', () async {
    handler = (_) => 'content://x/doc/1';
    final uri = await DocumentBridge().pickCreateDocument(
      suggestedName: 'outfitvault.zip',
    );
    expect(uri, 'content://x/doc/1');
    expect(calls.single.method, 'pickCreateDocument');
    expect(calls.single.arguments, {
      'suggestedName': 'outfitvault.zip',
      'mimeType': 'application/zip',
    });
  });

  test(
    'a cancelled picker (null URI) is returned as null, not an error',
    () async {
      handler = (_) => null;
      expect(await DocumentBridge().pickOpenDocument(), isNull);
      expect(calls.single.arguments, {
        'mimeTypes': DocumentBridge.zipMimeTypes,
      });
    },
  );

  test('copy calls forward arguments and return the byte count', () async {
    handler = (call) => call.method == 'copyFileToUri' ? 1234 : 99;
    final bridge = DocumentBridge();
    expect(
      await bridge.copyFileToUri(
        sourcePath: '/data/a.zip',
        uri: 'content://x/1',
        operationId: 'op1',
      ),
      1234,
    );
    expect(
      await bridge.copyUriToFile(
        uri: 'content://x/1',
        destPath: '/data/in.zip',
        maxBytes: 100,
      ),
      99,
    );
    expect(calls.last.arguments, {
      'uri': 'content://x/1',
      'destPath': '/data/in.zip',
      'maxBytes': 100,
      'operationId': null,
    });
  });

  test('platform error codes map to DocumentFailure', () async {
    final expected = {
      'ERR_NULL_URI': DocumentFailure.badUri,
      'ERR_BAD_URI': DocumentFailure.badUri,
      'ERR_BAD_PATH': DocumentFailure.badPath,
      'ERR_PERMISSION': DocumentFailure.permissionDenied,
      'ERR_NOT_FOUND': DocumentFailure.notFound,
      'ERR_PROVIDER': DocumentFailure.provider,
      'ERR_NO_SPACE': DocumentFailure.noSpace,
      'ERR_IO': DocumentFailure.io,
      'ERR_CANCELLED': DocumentFailure.cancelled,
      'ERR_TOO_LARGE': DocumentFailure.tooLarge,
      'ERR_BUSY': DocumentFailure.busy,
      'SOMETHING_NEW': DocumentFailure.unknown,
    };
    for (final entry in expected.entries) {
      handler = (_) => throw PlatformException(code: entry.key, message: 'm');
      await expectLater(
        DocumentBridge().copyFileToUri(sourcePath: '/a', uri: 'content://x'),
        throwsA(
          isA<DocumentBridgeException>().having(
            (e) => e.failure,
            'failure',
            entry.value,
          ),
        ),
        reason: entry.key,
      );
    }
  });

  test('without the native side the error is a provider failure', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
    await expectLater(
      DocumentBridge().pickOpenDocument(),
      throwsA(
        isA<DocumentBridgeException>().having(
          (e) => e.failure,
          'failure',
          DocumentFailure.provider,
        ),
      ),
    );
  });

  test('cancel forwards the operation id', () async {
    handler = (_) => null;
    await DocumentBridge().cancel('op9');
    expect(calls.single.method, 'cancel');
    expect(calls.single.arguments, {'operationId': 'op9'});
  });
}
