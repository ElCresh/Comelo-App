import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('iOS declares why the app uses the camera', () {
    // iOS ends an app that opens the camera without this key.
    final plist = File('ios/Runner/Info.plist').readAsStringSync();
    final entry = RegExp(
      r'<key>NSCameraUsageDescription</key>\s*<string>([^<]+)</string>',
    ).firstMatch(plist);
    expect(entry, isNotNull);
    expect(entry!.group(1), contains('barcode'));
  });
}
