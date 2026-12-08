import 'package:comelo/account/session.dart';

typedef SignInCall = ({String email, String password, String? code});
typedef RegisterCall = ({
  String name,
  String email,
  String password,
  String? invitationToken,
});

/// A session that answers with prepared outcomes and records the calls.
class FakeSession extends SessionController {
  FakeSession([this.initial = const SignedOutState()]);

  final SessionState initial;

  final signInCalls = <SignInCall>[];
  final registerCalls = <RegisterCall>[];

  Future<SignInOutcome> Function(SignInCall call) onSignIn = (_) async =>
      const SignInSucceeded();
  Future<RegisterOutcome> Function(RegisterCall call) onRegister = (_) async =>
      const Registered();

  @override
  SessionState build() => initial;

  @override
  Future<void> restore() async {}

  @override
  Future<SignInOutcome> signIn(
    String email,
    String password, {
    String? twoFactorCode,
  }) {
    final call = (email: email, password: password, code: twoFactorCode);
    signInCalls.add(call);
    return onSignIn(call);
  }

  @override
  Future<RegisterOutcome> register(
    String name,
    String email,
    String password, {
    String? invitationToken,
  }) {
    final call = (
      name: name,
      email: email,
      password: password,
      invitationToken: invitationToken,
    );
    registerCalls.add(call);
    return onRegister(call);
  }

  /// Moves the session to [next], as a real sign-in or sign-out would.
  void emit(SessionState next) => state = next;
}
