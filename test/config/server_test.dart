import 'package:comelo/config/server.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('apiBaseUrl', () {
    test('appends the API prefix', () {
      expect(
        apiBaseUrl('https://api.comeloapp.com'),
        'https://api.comeloapp.com/api/v1',
      );
    });

    test('drops a trailing slash', () {
      expect(
        apiBaseUrl('http://10.0.2.2:8000/'),
        'http://10.0.2.2:8000/api/v1',
      );
    });
  });

  test('comeloServer defaults to the hosted server', () {
    expect(comeloServer, 'https://api.comeloapp.com');
  });

  test('webPage joins the path to the web address', () {
    expect(webPage('/privacy'), Uri.parse('https://comeloapp.com/privacy'));
  });
}
