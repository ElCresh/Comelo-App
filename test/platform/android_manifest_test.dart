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
}
