import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

const _channel = MethodChannel('comelo/device');

/// Whether the app runs on a Firebase Test Lab device, where the pre-launch
/// report of Google Play explores the app. Android sets the system setting
/// `firebase.test.lab` to "true" there; anywhere else this answers false.
Future<bool> isTestLabDevice() async {
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return false;
  try {
    return await _channel.invokeMethod<bool>('isTestLab') ?? false;
  } on MissingPluginException {
    return false;
  } on PlatformException {
    return false;
  }
}
