/// Address of the Comelo API server. Override at build time with
/// `--dart-define=COMELO_SERVER=http://10.0.2.2:8000` (no trailing slash).
const String comeloServer = String.fromEnvironment(
  'COMELO_SERVER',
  defaultValue: 'https://api.comeloapp.com',
);

/// Address of the Comelo web site, used for public pages (privacy, terms).
const String comeloWeb = String.fromEnvironment(
  'COMELO_WEB',
  defaultValue: 'https://comeloapp.com',
);

/// Base URL of the versioned API for [server]; a trailing slash is dropped.
String apiBaseUrl(String server) {
  final base = server.endsWith('/')
      ? server.substring(0, server.length - 1)
      : server;
  return '$base/api/v1';
}

/// Absolute URI of a page on the web site; [path] starts with `/`.
Uri webPage(String path) => Uri.parse('$comeloWeb$path');

/// Where the password and two-factor authentication are changed.
final Uri securityUrl = webPage('/settings/security');

/// Where the account is deleted, after the password is asked again.
final Uri accountDeletionUrl = webPage('/settings/account');

/// The privacy policy, on the web site this app is built for.
final Uri privacyUrl = webPage('/privacy');

/// Where the source code of this app is published; shown when the server
/// cannot tell where its own source is.
const String comeloAppSource = 'https://github.com/ElCresh/Comelo-App';
