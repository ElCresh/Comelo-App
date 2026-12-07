import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:comelo/api/api_client.dart';
import 'package:comelo/api/api_error.dart';
import 'package:comelo/api/household_api.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

class _RoutingAdapter implements HttpClientAdapter {
  _RoutingAdapter(this.routes);

  final Map<String, (int, Object?)> routes;
  final Map<String, Object?> sent = {};
  final Map<String, Map<String, dynamic>> headers = {};

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final key = '${options.method} ${options.uri.path}';
    headers[key] = options.headers;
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

const _hid = 'aaaaaaaa-0000-4000-8000-000000000001';
const _summary = {
  'id': _hid,
  'name': 'Home',
  'role': 'owner',
  'notifications_muted': false,
  'member_count': 1,
};

void main() {
  late _RoutingAdapter adapter;

  GeneratedHouseholdApi api(
    Map<String, (int, Object?)> routes, {
    String? token = 'token',
  }) {
    adapter = _RoutingAdapter(routes);
    final client = buildApi(
      server: 'https://comelo.test',
      token: () async => token,
      languageCode: () => 'en',
    );
    client.dio.httpClientAdapter = adapter;
    return GeneratedHouseholdApi(client);
  }

  test('create sends the name and returns the household as owner', () async {
    final household = await api({
      'POST /api/v1/households': (201, _summary),
    }).create('Home');

    expect(adapter.sent['POST /api/v1/households'], {'name': 'Home'});
    expect(household.role, 'owner');
    expect(household.memberCount, 1);
    expect(household.id, _hid);
  });

  test('rename and setMuted send their fields', () async {
    final a = api({
      'PATCH /api/v1/households/$_hid': (200, {..._summary, 'name': 'Casa'}),
      'PATCH /api/v1/households/$_hid/membership': (
        200,
        {..._summary, 'notifications_muted': true},
      ),
    });

    expect((await a.rename(_hid, 'Casa')).name, 'Casa');
    expect((await a.setMuted(_hid, true)).notificationsMuted, isTrue);
    expect(adapter.sent['PATCH /api/v1/households/$_hid'], {'name': 'Casa'});
    expect(adapter.sent['PATCH /api/v1/households/$_hid/membership'], {
      'notifications_muted': true,
    });
  });

  test('members and invitations are read', () async {
    final a = api({
      'GET /api/v1/households/$_hid/members': (
        200,
        [
          {
            'user_id': 7,
            'name': 'Anna',
            'role': 'owner',
            'joined_at': '2026-12-01T10:00:00Z',
          },
        ],
      ),
      'GET /api/v1/households/$_hid/invitations': (
        200,
        [
          {'id': 'i1', 'expires_at': '2026-12-14T10:00:00Z'},
        ],
      ),
      'POST /api/v1/households/$_hid/invitations': (
        201,
        {
          'id': 'i2',
          'url': 'https://comelo.test/invite/tok',
          'token': 'tok',
          'expires_at': '2026-12-14T10:00:00Z',
        },
      ),
    });

    final members = await a.members(_hid);
    expect(members.single.role, 'owner');
    expect(members.single.userId, 7);
    expect((await a.invitations(_hid)).single.id, 'i1');
    final created = await a.createInvitation(_hid);
    expect(created.token, 'tok');
    expect(created.url, 'https://comelo.test/invite/tok');
  });

  test('delete, removeMember, transfer and revoke call the contract', () async {
    final a = api({
      'DELETE /api/v1/households/$_hid': (204, null),
      'DELETE /api/v1/households/$_hid/members/7': (204, null),
      'POST /api/v1/households/$_hid/owner': (200, _summary),
      'DELETE /api/v1/households/$_hid/invitations/i1': (204, null),
    });

    await a.delete(_hid);
    await a.removeMember(_hid, 7);
    final transferred = await a.transferOwnership(_hid, 8);
    await a.revokeInvitation(_hid, 'i1');
    expect(transferred.id, _hid);
    expect(adapter.sent['POST /api/v1/households/$_hid/owner'], {'user_id': 8});
  });

  test('leaving as the last member is a 409 last_member', () async {
    final call = api({
      'DELETE /api/v1/households/$_hid/members/7': (
        409,
        {'message': 'Last member.', 'error': 'last_member'},
      ),
    }).removeMember(_hid, 7);

    await expectLater(
      call,
      throwsA(
        isA<ServerFailure>()
            .having((f) => f.status, 'status', 409)
            .having((f) => f.code, 'code', 'last_member'),
      ),
    );
  });

  test('accept: 409 already_member and 404 not found', () async {
    final conflict = api({
      'POST /api/v1/invitations/tok/accept': (
        409,
        {'message': 'Already.', 'error': 'already_member'},
      ),
    }).accept('tok');
    await expectLater(
      conflict,
      throwsA(
        isA<ServerFailure>()
            .having((f) => f.status, 'status', 409)
            .having((f) => f.code, 'code', 'already_member'),
      ),
    );

    await expectLater(
      api({
        'POST /api/v1/invitations/tok/accept': (404, {'message': 'No.'}),
      }).accept('tok'),
      throwsA(isA<NotFoundFailure>()),
    );
  });

  test('preview works without a token and shows an expired one', () async {
    final preview = await api({
      'GET /api/v1/invitations/tok': (
        200,
        {'household_name': 'Home', 'invited_by': null, 'valid': false},
      ),
    }, token: null).preview('tok');

    expect(preview.valid, isFalse);
    expect(preview.householdName, 'Home');
    expect(preview.invitedBy, isNull);
    expect(
      adapter.headers['GET /api/v1/invitations/tok']!.containsKey(
        'Authorization',
      ),
      isFalse,
    );
  });

  test('a network error is a NetworkFailure', () async {
    final client = buildApi(
      server: 'https://comelo.test',
      token: () async => 'token',
      languageCode: () => 'en',
    );
    client.dio.httpClientAdapter = _OfflineAdapter();

    await expectLater(
      GeneratedHouseholdApi(client).create('Home'),
      throwsA(isA<NetworkFailure>()),
    );
  });
}
