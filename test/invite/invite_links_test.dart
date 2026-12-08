import 'dart:async';

import 'package:comelo/invite/invite_links.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('inviteTokenFrom', () {
    test('reads the token of an invitation link', () {
      expect(
        inviteTokenFrom(Uri.parse('https://comeloapp.com/invite/abc')),
        'abc',
      );
      expect(
        inviteTokenFrom(
          Uri.parse('https://comeloapp.com/invite/Zk3vQ9tLw2XbN7cRfY4m/'),
        ),
        'Zk3vQ9tLw2XbN7cRfY4m',
      );
      expect(
        inviteTokenFrom(Uri.parse('https://comeloapp.com/invite/a-b_C9')),
        'a-b_C9',
      );
    });

    test('refuses every other link', () {
      for (final link in [
        'http://comeloapp.com/invite/abc',
        'https://evil.com/invite/abc',
        'https://comeloapp.com.evil.com/invite/abc',
        'https://www.comeloapp.com/invite/abc',
        'https://comeloapp.com/settings',
        'https://comeloapp.com/invite',
        'https://comeloapp.com/invite/',
        'https://comeloapp.com/invite/abc/accept',
        'https://comeloapp.com/other/invite/abc',
        'https://comeloapp.com:8443/invite/abc',
        'https://user@comeloapp.com/invite/abc',
        'https://comeloapp.com/invite/a%20b',
        'comelo://invite/abc',
      ]) {
        expect(inviteTokenFrom(Uri.parse(link)), isNull, reason: link);
      }
    });
  });

  group('pendingInviteProvider', () {
    late ProviderContainer container;
    late StreamController<Uri> links;

    setUp(() {
      container = ProviderContainer();
      links = StreamController<Uri>();
      addTearDown(container.dispose);
      addTearDown(links.close);
    });

    Future<void> arrive(String link) async {
      links.add(Uri.parse(link));
      await Future<void>.delayed(Duration.zero);
    }

    test('keeps the token of the links that arrive', () async {
      listenToInviteLinks(container, links.stream);
      expect(container.read(pendingInviteProvider), isNull);

      await arrive('https://comeloapp.com/invite/first');
      expect(container.read(pendingInviteProvider), 'first');

      // Other links leave the invitation waiting.
      await arrive('https://comeloapp.com/settings');
      expect(container.read(pendingInviteProvider), 'first');

      await arrive('https://comeloapp.com/invite/second');
      expect(container.read(pendingInviteProvider), 'second');
    });

    test('until it is accepted or discarded', () async {
      listenToInviteLinks(container, links.stream);
      await arrive('https://comeloapp.com/invite/abc');

      container.read(pendingInviteProvider.notifier).clear();

      expect(container.read(pendingInviteProvider), isNull);
    });

    test('the same link opened again is told again', () async {
      listenToInviteLinks(container, links.stream);
      final told = <String?>[];
      container.listen(pendingInviteProvider, (_, next) => told.add(next));

      await arrive('https://comeloapp.com/invite/abc');
      await arrive('https://comeloapp.com/invite/abc');

      expect(told, ['abc', 'abc']);
    });

    test('a new link forgets what was asked for the old one', () async {
      listenToInviteLinks(container, links.stream);
      await arrive('https://comeloapp.com/invite/abc');
      final pending = container.read(pendingInviteProvider.notifier);
      pending.followUp = InviteFollowUp.acceptOnSignIn;

      await arrive('https://comeloapp.com/invite/def');

      expect(pending.followUp, InviteFollowUp.none);
    });

    test('an error of the links is not fatal', () async {
      listenToInviteLinks(container, links.stream);
      links.addError(StateError('no link'));
      await arrive('https://comeloapp.com/invite/abc');

      expect(container.read(pendingInviteProvider), 'abc');
    });
  });
}
