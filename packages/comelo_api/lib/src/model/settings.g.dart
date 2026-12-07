// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settings.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const SettingsLocaleEnum _$settingsLocaleEnum_en =
    const SettingsLocaleEnum._('en');
const SettingsLocaleEnum _$settingsLocaleEnum_it =
    const SettingsLocaleEnum._('it');
const SettingsLocaleEnum _$settingsLocaleEnum_unknownDefaultOpenApi =
    const SettingsLocaleEnum._('unknownDefaultOpenApi');

SettingsLocaleEnum _$settingsLocaleEnumValueOf(String name) {
  switch (name) {
    case 'en':
      return _$settingsLocaleEnum_en;
    case 'it':
      return _$settingsLocaleEnum_it;
    case 'unknownDefaultOpenApi':
      return _$settingsLocaleEnum_unknownDefaultOpenApi;
    default:
      return _$settingsLocaleEnum_unknownDefaultOpenApi;
  }
}

final BuiltSet<SettingsLocaleEnum> _$settingsLocaleEnumValues =
    BuiltSet<SettingsLocaleEnum>(const <SettingsLocaleEnum>[
  _$settingsLocaleEnum_en,
  _$settingsLocaleEnum_it,
  _$settingsLocaleEnum_unknownDefaultOpenApi,
]);

const SettingsNotificationScopeEnum _$settingsNotificationScopeEnum_dueSoon =
    const SettingsNotificationScopeEnum._('dueSoon');
const SettingsNotificationScopeEnum _$settingsNotificationScopeEnum_threshold =
    const SettingsNotificationScopeEnum._('threshold');
const SettingsNotificationScopeEnum
    _$settingsNotificationScopeEnum_unknownDefaultOpenApi =
    const SettingsNotificationScopeEnum._('unknownDefaultOpenApi');

SettingsNotificationScopeEnum _$settingsNotificationScopeEnumValueOf(
    String name) {
  switch (name) {
    case 'dueSoon':
      return _$settingsNotificationScopeEnum_dueSoon;
    case 'threshold':
      return _$settingsNotificationScopeEnum_threshold;
    case 'unknownDefaultOpenApi':
      return _$settingsNotificationScopeEnum_unknownDefaultOpenApi;
    default:
      return _$settingsNotificationScopeEnum_unknownDefaultOpenApi;
  }
}

final BuiltSet<SettingsNotificationScopeEnum>
    _$settingsNotificationScopeEnumValues = BuiltSet<
        SettingsNotificationScopeEnum>(const <SettingsNotificationScopeEnum>[
  _$settingsNotificationScopeEnum_dueSoon,
  _$settingsNotificationScopeEnum_threshold,
  _$settingsNotificationScopeEnum_unknownDefaultOpenApi,
]);

const SettingsAppearanceEnum _$settingsAppearanceEnum_system =
    const SettingsAppearanceEnum._('system');
const SettingsAppearanceEnum _$settingsAppearanceEnum_light =
    const SettingsAppearanceEnum._('light');
const SettingsAppearanceEnum _$settingsAppearanceEnum_dark =
    const SettingsAppearanceEnum._('dark');
const SettingsAppearanceEnum _$settingsAppearanceEnum_unknownDefaultOpenApi =
    const SettingsAppearanceEnum._('unknownDefaultOpenApi');

SettingsAppearanceEnum _$settingsAppearanceEnumValueOf(String name) {
  switch (name) {
    case 'system':
      return _$settingsAppearanceEnum_system;
    case 'light':
      return _$settingsAppearanceEnum_light;
    case 'dark':
      return _$settingsAppearanceEnum_dark;
    case 'unknownDefaultOpenApi':
      return _$settingsAppearanceEnum_unknownDefaultOpenApi;
    default:
      return _$settingsAppearanceEnum_unknownDefaultOpenApi;
  }
}

final BuiltSet<SettingsAppearanceEnum> _$settingsAppearanceEnumValues =
    BuiltSet<SettingsAppearanceEnum>(const <SettingsAppearanceEnum>[
  _$settingsAppearanceEnum_system,
  _$settingsAppearanceEnum_light,
  _$settingsAppearanceEnum_dark,
  _$settingsAppearanceEnum_unknownDefaultOpenApi,
]);

Serializer<SettingsLocaleEnum> _$settingsLocaleEnumSerializer =
    _$SettingsLocaleEnumSerializer();
Serializer<SettingsNotificationScopeEnum>
    _$settingsNotificationScopeEnumSerializer =
    _$SettingsNotificationScopeEnumSerializer();
Serializer<SettingsAppearanceEnum> _$settingsAppearanceEnumSerializer =
    _$SettingsAppearanceEnumSerializer();

class _$SettingsLocaleEnumSerializer
    implements PrimitiveSerializer<SettingsLocaleEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'en': 'en',
    'it': 'it',
    'unknownDefaultOpenApi': 'unknown_default_open_api',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'en': 'en',
    'it': 'it',
    'unknown_default_open_api': 'unknownDefaultOpenApi',
  };

  @override
  final Iterable<Type> types = const <Type>[SettingsLocaleEnum];
  @override
  final String wireName = 'SettingsLocaleEnum';

  @override
  Object serialize(Serializers serializers, SettingsLocaleEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  SettingsLocaleEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      SettingsLocaleEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$SettingsNotificationScopeEnumSerializer
    implements PrimitiveSerializer<SettingsNotificationScopeEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'dueSoon': 'due_soon',
    'threshold': 'threshold',
    'unknownDefaultOpenApi': 'unknown_default_open_api',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'due_soon': 'dueSoon',
    'threshold': 'threshold',
    'unknown_default_open_api': 'unknownDefaultOpenApi',
  };

  @override
  final Iterable<Type> types = const <Type>[SettingsNotificationScopeEnum];
  @override
  final String wireName = 'SettingsNotificationScopeEnum';

  @override
  Object serialize(
          Serializers serializers, SettingsNotificationScopeEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  SettingsNotificationScopeEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      SettingsNotificationScopeEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$SettingsAppearanceEnumSerializer
    implements PrimitiveSerializer<SettingsAppearanceEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'system': 'system',
    'light': 'light',
    'dark': 'dark',
    'unknownDefaultOpenApi': 'unknown_default_open_api',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'system': 'system',
    'light': 'light',
    'dark': 'dark',
    'unknown_default_open_api': 'unknownDefaultOpenApi',
  };

  @override
  final Iterable<Type> types = const <Type>[SettingsAppearanceEnum];
  @override
  final String wireName = 'SettingsAppearanceEnum';

  @override
  Object serialize(Serializers serializers, SettingsAppearanceEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  SettingsAppearanceEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      SettingsAppearanceEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$Settings extends Settings {
  @override
  final SettingsLocaleEnum locale;
  @override
  final String timezone;
  @override
  final int showcaseThresholdDays;
  @override
  final bool notificationsEnabled;
  @override
  final String notificationTime;
  @override
  final SettingsNotificationScopeEnum notificationScope;
  @override
  final SettingsAppearanceEnum appearance;

  factory _$Settings([void Function(SettingsBuilder)? updates]) =>
      (SettingsBuilder()..update(updates))._build();

  _$Settings._(
      {required this.locale,
      required this.timezone,
      required this.showcaseThresholdDays,
      required this.notificationsEnabled,
      required this.notificationTime,
      required this.notificationScope,
      required this.appearance})
      : super._();
  @override
  Settings rebuild(void Function(SettingsBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SettingsBuilder toBuilder() => SettingsBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Settings &&
        locale == other.locale &&
        timezone == other.timezone &&
        showcaseThresholdDays == other.showcaseThresholdDays &&
        notificationsEnabled == other.notificationsEnabled &&
        notificationTime == other.notificationTime &&
        notificationScope == other.notificationScope &&
        appearance == other.appearance;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, locale.hashCode);
    _$hash = $jc(_$hash, timezone.hashCode);
    _$hash = $jc(_$hash, showcaseThresholdDays.hashCode);
    _$hash = $jc(_$hash, notificationsEnabled.hashCode);
    _$hash = $jc(_$hash, notificationTime.hashCode);
    _$hash = $jc(_$hash, notificationScope.hashCode);
    _$hash = $jc(_$hash, appearance.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'Settings')
          ..add('locale', locale)
          ..add('timezone', timezone)
          ..add('showcaseThresholdDays', showcaseThresholdDays)
          ..add('notificationsEnabled', notificationsEnabled)
          ..add('notificationTime', notificationTime)
          ..add('notificationScope', notificationScope)
          ..add('appearance', appearance))
        .toString();
  }
}

class SettingsBuilder implements Builder<Settings, SettingsBuilder> {
  _$Settings? _$v;

  SettingsLocaleEnum? _locale;
  SettingsLocaleEnum? get locale => _$this._locale;
  set locale(SettingsLocaleEnum? locale) => _$this._locale = locale;

  String? _timezone;
  String? get timezone => _$this._timezone;
  set timezone(String? timezone) => _$this._timezone = timezone;

  int? _showcaseThresholdDays;
  int? get showcaseThresholdDays => _$this._showcaseThresholdDays;
  set showcaseThresholdDays(int? showcaseThresholdDays) =>
      _$this._showcaseThresholdDays = showcaseThresholdDays;

  bool? _notificationsEnabled;
  bool? get notificationsEnabled => _$this._notificationsEnabled;
  set notificationsEnabled(bool? notificationsEnabled) =>
      _$this._notificationsEnabled = notificationsEnabled;

  String? _notificationTime;
  String? get notificationTime => _$this._notificationTime;
  set notificationTime(String? notificationTime) =>
      _$this._notificationTime = notificationTime;

  SettingsNotificationScopeEnum? _notificationScope;
  SettingsNotificationScopeEnum? get notificationScope =>
      _$this._notificationScope;
  set notificationScope(SettingsNotificationScopeEnum? notificationScope) =>
      _$this._notificationScope = notificationScope;

  SettingsAppearanceEnum? _appearance;
  SettingsAppearanceEnum? get appearance => _$this._appearance;
  set appearance(SettingsAppearanceEnum? appearance) =>
      _$this._appearance = appearance;

  SettingsBuilder() {
    Settings._defaults(this);
  }

  SettingsBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _locale = $v.locale;
      _timezone = $v.timezone;
      _showcaseThresholdDays = $v.showcaseThresholdDays;
      _notificationsEnabled = $v.notificationsEnabled;
      _notificationTime = $v.notificationTime;
      _notificationScope = $v.notificationScope;
      _appearance = $v.appearance;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Settings other) {
    _$v = other as _$Settings;
  }

  @override
  void update(void Function(SettingsBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Settings build() => _build();

  _$Settings _build() {
    final _$result = _$v ??
        _$Settings._(
          locale: BuiltValueNullFieldError.checkNotNull(
              locale, r'Settings', 'locale'),
          timezone: BuiltValueNullFieldError.checkNotNull(
              timezone, r'Settings', 'timezone'),
          showcaseThresholdDays: BuiltValueNullFieldError.checkNotNull(
              showcaseThresholdDays, r'Settings', 'showcaseThresholdDays'),
          notificationsEnabled: BuiltValueNullFieldError.checkNotNull(
              notificationsEnabled, r'Settings', 'notificationsEnabled'),
          notificationTime: BuiltValueNullFieldError.checkNotNull(
              notificationTime, r'Settings', 'notificationTime'),
          notificationScope: BuiltValueNullFieldError.checkNotNull(
              notificationScope, r'Settings', 'notificationScope'),
          appearance: BuiltValueNullFieldError.checkNotNull(
              appearance, r'Settings', 'appearance'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
