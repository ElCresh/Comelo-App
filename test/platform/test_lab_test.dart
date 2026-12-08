import 'package:comelo/platform/test_lab.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('comelo/device');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  tearDown(() {
    messenger.setMockMethodCallHandler(channel, null);
    debugDefaultTargetPlatformOverride = null;
  });

  test('answers what Android says', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    messenger.setMockMethodCallHandler(channel, (call) async {
      expect(call.method, 'isTestLab');
      return true;
    });

    expect(await isTestLabDevice(), isTrue);
  });

  test('a missing or failing channel means a normal device', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    expect(await isTestLabDevice(), isFalse);

    messenger.setMockMethodCallHandler(
      channel,
      (call) async => throw PlatformException(code: 'error'),
    );
    expect(await isTestLabDevice(), isFalse);
  });

  test('iOS never asks', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    messenger.setMockMethodCallHandler(channel, (call) async => true);

    expect(await isTestLabDevice(), isFalse);
  });
}
