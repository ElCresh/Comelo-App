import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final manifest = File(
    'android/app/src/main/AndroidManifest.xml',
  ).readAsStringSync();

  /// The main activity, from its opening tag to its closing one.
  String mainActivity() {
    final start = manifest.indexOf('android:name=".MainActivity"');
    expect(start, isNot(-1));
    final end = manifest.indexOf('</activity>', start);
    return manifest.substring(start, end);
  }

  test('the invitation links open the main activity, verified', () {
    final filters = RegExp(
      r'<intent-filter([^>]*)>(.*?)</intent-filter>',
      dotAll: true,
    ).allMatches(mainActivity()).toList();
    final links = filters.where(
      (f) => f.group(2)!.contains('android:host="comeloapp.com"'),
    );

    expect(links, hasLength(1));
    final filter = links.single;
    expect(filter.group(1), contains('android:autoVerify="true"'));
    final body = filter.group(2)!;
    expect(body, contains('android.intent.action.VIEW'));
    expect(body, contains('android.intent.category.DEFAULT'));
    expect(body, contains('android.intent.category.BROWSABLE'));
    expect(body, contains('android:scheme="https"'));
    expect(body, contains('android:pathPrefix="/invite/"'));
    expect(body, isNot(contains('android:scheme="http"')));
  });

  test('the links reach the app, not the router of Flutter', () {
    // Flutter would push the path of the link as a route of its own.
    expect(
      mainActivity(),
      matches(
        RegExp(
          r'android:name="flutter_deeplinking_enabled"\s+'
          r'android:value="false"',
        ),
      ),
    );
  });
  test('the scheduled notifications: permissions and receivers', () {
    expect(manifest, contains('android.permission.POST_NOTIFICATIONS'));
    expect(manifest, contains('android.permission.RECEIVE_BOOT_COMPLETED'));
    expect(
      manifest,
      contains(
        'com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver',
      ),
    );
    expect(
      manifest,
      contains(
        'com.dexterous.flutterlocalnotifications.'
        'ScheduledNotificationBootReceiver',
      ),
    );
  });

  test('no exact alarms, also from the libraries', () {
    for (final permission in const [
      'SCHEDULE_EXACT_ALARM',
      'USE_EXACT_ALARM',
    ]) {
      expect(
        manifest,
        matches(
          RegExp(
            '<uses-permission android:name="android.permission.$permission"'
            r'\s+tools:node="remove"\s*/>',
          ),
        ),
      );
    }
  });

  test('the small icon of the notifications is there', () {
    expect(
      File('android/app/src/main/res/drawable/ic_stat_comelo.xml').existsSync(),
      isTrue,
    );
  });

  test('the small icon survives the shrinking of the release build', () {
    // Named only from Dart: without this the release build drops it and
    // the plugin cannot show any notification.
    final keep = File('android/app/src/main/res/raw/keep.xml');
    expect(keep.existsSync(), isTrue);
    final text = keep.readAsStringSync();
    expect(text, contains('xmlns:tools="http://schemas.android.com/tools"'));
    final kept = RegExp(r'tools:keep="([^"]*)"').firstMatch(text);
    expect(kept, isNotNull);
    expect(
      kept!.group(1)!.split(',').map((r) => r.trim()),
      contains('@drawable/ic_stat_comelo'),
    );
  });
}
