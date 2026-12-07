import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:comelo/api/account_api.dart';
import 'package:comelo/api/api_client.dart';
import 'package:comelo/api/api_error.dart';
import 'package:comelo/data/account_models.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_credentials.dart';

/// Answers each `METHOD /path` with a status and a body, and keeps the
/// request bodies.
class _RoutingAdapter implements HttpClientAdapter {
  _RoutingAdapter(this.routes);

  final Map<String, (int, Object?)> routes;
  final Map<String, Object?> sent = {};

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final key = '${options.method} ${options.uri.path}';
    if (requestStream != null) {
      final bytes = await requestStream.fold<List<int>>(
        [],
        (all, chunk) => all..addAll(chunk),
      );
      sent[key] = jsonDecode(utf8.decode(bytes));
    }
    final (status, body) = routes[key] ?? (404, {'message': 'Not found.'});
    return ResponseBody.fromString(
      body == null ? '' : jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _OfflineAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async => throw const SocketException('No route to host');

  @override
  void close({bool force = false}) {}
}

const _user = {'id': 7, 'name': 'Anna', 'email': 'anna@example.com'};

void main() {
  late _RoutingAdapter adapter;

  GeneratedAccountApi api(Map<String, (int, Object?)> routes) {
    adapter = _RoutingAdapter(routes);
    final client = buildApi(
      server: 'https://comelo.test',
      token: () async => 'token',
      languageCode: () => 'en',
    );
    client.dio.httpClientAdapter = adapter;
    return GeneratedAccountApi(client);
  }

  test('createToken sends the contract fields and returns the grant', () async {
    final grant =
        await api({
          'POST /api/v1/auth/token': (200, {'token': '1|abc', 'user': _user}),
        }).createToken(
          'anna@example.com',
          kTestPassword,
          'Comelo for Android',
          twoFactorCode: '123456',
        );

    expect(grant.token, '1|abc');
    expect(grant.account.userId, 7);
    expect(adapter.sent['POST /api/v1/auth/token'], {
      'email': 'anna@example.com',
      'password': kTestPassword,
      'device_name': 'Comelo for Android',
      'two_factor_code': '123456',
    });
  });

  test('two_factor_required is a validation failure with its code', () async {
    final call = api({
      'POST /api/v1/auth/token': (
        422,
        {
          'message': 'The two factor code is required.',
          'error': 'two_factor_required',
          'errors': {
            'two_factor_code': ['The two factor code is required.'],
          },
        },
      ),
    }).createToken('anna@example.com', kTestPassword, 'Comelo');

    await expectLater(
      call,
      throwsA(
        isA<ValidationFailure>()
            .having((f) => f.code, 'code', 'two_factor_required')
            .having((f) => f.fields.keys, 'fields', ['two_factor_code']),
      ),
    );
  });

  test('register sends the contract fields', () async {
    final grant = await api({
      'POST /api/v1/auth/register': (201, {'token': '1|abc', 'user': _user}),
    }).register('Anna', 'anna@example.com', kTestPassword, 'Comelo');

    expect(grant.account.email, 'anna@example.com');
    expect(adapter.sent['POST /api/v1/auth/register'], {
      'name': 'Anna',
      'email': 'anna@example.com',
      'password': kTestPassword,
      'device_name': 'Comelo',
    });
  });

  test('registration_closed is a 403 server failure', () async {
    final call = api({
      'POST /api/v1/auth/register': (
        403,
        {'message': 'Closed.', 'error': 'registration_closed'},
      ),
    }).register('Anna', 'anna@example.com', kTestPassword, 'Comelo');

    await expectLater(
      call,
      throwsA(
        isA<ServerFailure>()
            .having((f) => f.status, 'status', 403)
            .having((f) => f.code, 'code', 'registration_closed'),
      ),
    );
  });

  test('instance, me, settings and households become app types', () async {
    final client = api({
      'GET /api/v1/instance': (
        200,
        {
          'registration_open': false,
          'version': '1.0.0',
          'source_url': 'https://github.com/ElCresh/Comelo-Web',
        },
      ),
      'GET /api/v1/me': (200, _user),
      'GET /api/v1/me/settings': (
        200,
        {
          'locale': 'it',
          'timezone': 'Europe/Rome',
          'showcase_threshold_days': 3,
          'notifications_enabled': true,
          'notification_time': '18:00',
          'notification_scope': 'threshold',
          'appearance': 'dark',
        },
      ),
      'GET /api/v1/households': (
        200,
        [
          {
            'id': 'aaaaaaaa-0000-4000-8000-000000000001',
            'name': 'Casa mia',
            'role': 'owner',
            'notifications_muted': true,
            'member_count': 2,
          },
        ],
      ),
    });

    final instance = await client.instance();
    expect(instance.registrationOpen, isFalse);
    expect(instance.sourceUrl, 'https://github.com/ElCresh/Comelo-Web');

    expect((await client.me()).name, 'Anna');

    final settings = await client.settings();
    expect(settings.toJson(), {
      'locale': 'it',
      'timezone': 'Europe/Rome',
      'showcase_threshold_days': 3,
      'notifications_enabled': true,
      'notification_time': '18:00',
      'notification_scope': 'threshold',
      'appearance': 'dark',
    });

    final households = await client.households();
    expect(households.single.name, 'Casa mia');
    expect(households.single.role, 'owner');
    expect(households.single.notificationsMuted, isTrue);
    expect(households.single.memberCount, 2);
  });

  test('revokeToken accepts an empty 204', () async {
    await api({'DELETE /api/v1/auth/token': (204, null)}).revokeToken();
  });

  test('no connection is a network failure', () async {
    final client = buildApi(
      server: 'https://comelo.test',
      token: () async => null,
      languageCode: () => 'en',
    );
    client.dio.httpClientAdapter = _OfflineAdapter();

    await expectLater(
      GeneratedAccountApi(client).me(),
      throwsA(isA<NetworkFailure>()),
    );
  });

  test('register sends the invitation token', () async {
    await api({
      'POST /api/v1/auth/register': (201, {'token': '1|abc', 'user': _user}),
    }).register(
      'Anna',
      'anna@example.com',
      kTestPassword,
      'Comelo',
      invitationToken: 'tok',
    );

    expect(
      (adapter.sent['POST /api/v1/auth/register'] as Map)['invitation_token'],
      'tok',
    );
  });

  test('updateMe sends name and email', () async {
    final account = await api({
      'PATCH /api/v1/me': (200, {..._user, 'name': 'Anna B'}),
    }).updateMe(name: 'Anna B', email: 'anna@example.com');

    expect(account.name, 'Anna B');
    expect(adapter.sent['PATCH /api/v1/me'], {
      'name': 'Anna B',
      'email': 'anna@example.com',
    });
  });

  test(
    'replaceSettings puts the settings and returns the stored ones',
    () async {
      const body = {
        'locale': 'it',
        'timezone': 'Europe/Rome',
        'showcase_threshold_days': 3,
        'notifications_enabled': true,
        'notification_time': '08:00',
        'notification_scope': 'due_soon',
        'appearance': 'system',
      };
      final saved = await api({
        'PUT /api/v1/me/settings': (200, body),
      }).replaceSettings(AppSettings.fromJson(body));

      expect(saved.locale, 'it');
      expect(adapter.sent['PUT /api/v1/me/settings'], body);
    },
  );
}
