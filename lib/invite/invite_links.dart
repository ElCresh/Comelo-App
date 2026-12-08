// The invitation links (https://comeloapp.com/invite/{token}) that the
// system hands to the app, and the invitation they bring while it waits to
// be accepted or discarded.

import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The host whose invitation links open the app (Android App Links).
const inviteLinkHost = 'comeloapp.com';

final _token = RegExp(r'^[A-Za-z0-9_-]+$');

/// The token of an invitation link: only `https://comeloapp.com/invite/{token}`,
/// also with a final `/`; null for any other link.
String? inviteTokenFrom(Uri uri) {
  if (!uri.isScheme('https') ||
      uri.host != inviteLinkHost ||
      uri.userInfo.isNotEmpty ||
      uri.port != 443) {
    return null;
  }
  final segments = uri.pathSegments;
  final ok = switch (segments) {
    ['invite', _] => true,
    ['invite', _, ''] => true,
    _ => false,
  };
  if (!ok) return null;
  final token = segments[1];
  return _token.hasMatch(token) ? token : null;
}

/// What to do with the invitation once someone is signed in.
enum InviteFollowUp {
  /// Ask the person: the invitation was opened by someone signed in.
  none,

  /// The person signed in (or is creating an account) to accept it.
  acceptOnSignIn,

  /// The account was created with the invitation: the server already
  /// added the person to the household.
  joinedOnRegistration,
}

/// The token of the invitation opened last, kept in memory until it is
/// accepted or discarded; null when there is none.
class PendingInvite extends Notifier<String?> {
  /// What to do with it once someone is signed in.
  InviteFollowUp followUp = InviteFollowUp.none;

  @override
  String? build() => null;

  /// A link given to the app: an invitation replaces the one waiting, and
  /// the same one opened again is told again, so it is shown again.
  void open(Uri uri) {
    final token = inviteTokenFrom(uri);
    if (token == null) return;
    followUp = InviteFollowUp.none;
    if (token == state) {
      ref.notifyListeners();
    } else {
      state = token;
    }
  }

  /// Accepted or discarded.
  void clear() {
    followUp = InviteFollowUp.none;
    state = null;
  }
}

final pendingInviteProvider = NotifierProvider<PendingInvite, String?>(
  PendingInvite.new,
);

/// Passes the invitation links of [links] to [pendingInviteProvider]. The
/// stream of the system gives the link that opened the app, then the ones
/// that arrive while it runs.
StreamSubscription<Uri> listenToInviteLinks(
  ProviderContainer container,
  Stream<Uri> links,
) => links.listen(
  (uri) => container.read(pendingInviteProvider.notifier).open(uri),
  onError: (Object error, StackTrace stack) => developer.log(
    'A link could not be read (${error.runtimeType})',
    name: 'comelo.links',
    stackTrace: stack,
  ),
);
