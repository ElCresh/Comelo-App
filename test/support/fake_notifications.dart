import 'package:comelo/notifications/notification_scheduler.dart';
import 'package:timezone/timezone.dart' as tz;

typedef ScheduledCall = ({
  int id,
  tz.TZDateTime at,
  String title,
  String body,
  String payload,
});

/// Notifications of the system that only record what they are asked.
class FakeNotificationPlatform implements NotificationPlatform {
  FakeNotificationPlatform({this.allowed = true, this.allowOnRequest});

  /// Whether the person lets the app post notifications.
  bool? allowed;

  /// What the person answers when asked; [allowed] becomes it.
  bool? allowOnRequest;

  /// The payload of the notification that started the app.
  String? launchedWith;

  /// The calls, by name, in order.
  final calls = <String>[];
  final scheduled = <ScheduledCall>[];
  void Function(String payload)? onTap;

  @override
  Future<void> initialize(void Function(String payload) onTap) async {
    calls.add('initialize');
    this.onTap = onTap;
  }

  @override
  Future<String?> launchPayload() async => launchedWith;

  @override
  Future<bool?> permitted() async {
    calls.add('permitted');
    return allowed;
  }

  @override
  Future<bool?> requestPermission() async {
    calls.add('requestPermission');
    if (allowOnRequest != null) allowed = allowOnRequest;
    return allowed;
  }

  @override
  Future<void> openSettings() async => calls.add('openSettings');

  @override
  Future<void> cancelPending() async {
    calls.add('cancelPending');
    scheduled.clear();
  }

  @override
  Future<void> cancelAll() async {
    calls.add('cancelAll');
    scheduled.clear();
  }

  @override
  Future<void> schedule({
    required int id,
    required tz.TZDateTime at,
    required String title,
    required String body,
    required String payload,
    required String channelName,
  }) async {
    calls.add('schedule');
    scheduled.add((id: id, at: at, title: title, body: body, payload: payload));
  }
}
