//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'settings.g.dart';

/// Personal settings with their defaults, valid in all households of the person.
///
/// Properties:
/// * [locale] 
/// * [timezone] - IANA time zone name, for example `Europe/Rome`. \"Today\" is computed in this zone.
/// * [showcaseThresholdDays] - Items expiring within this many days appear in the showcase.
/// * [notificationsEnabled] 
/// * [notificationTime] - Local time of the daily notification, `HH:MM`, 24 hours, in `timezone`.
/// * [notificationScope] - `due_soon` notifies about expired items and items expiring today or tomorrow; `threshold` notifies about items up to `showcase_threshold_days`. 
/// * [appearance] - `system` follows the device's light or dark mode; `light` is the day look, `dark` the evening look. 
@BuiltValue()
abstract class Settings implements Built<Settings, SettingsBuilder> {
  @BuiltValueField(wireName: r'locale')
  SettingsLocaleEnum get locale;
  // enum localeEnum {  en,  it,  };

  /// IANA time zone name, for example `Europe/Rome`. \"Today\" is computed in this zone.
  @BuiltValueField(wireName: r'timezone')
  String get timezone;

  /// Items expiring within this many days appear in the showcase.
  @BuiltValueField(wireName: r'showcase_threshold_days')
  int get showcaseThresholdDays;

  @BuiltValueField(wireName: r'notifications_enabled')
  bool get notificationsEnabled;

  /// Local time of the daily notification, `HH:MM`, 24 hours, in `timezone`.
  @BuiltValueField(wireName: r'notification_time')
  String get notificationTime;

  /// `due_soon` notifies about expired items and items expiring today or tomorrow; `threshold` notifies about items up to `showcase_threshold_days`. 
  @BuiltValueField(wireName: r'notification_scope')
  SettingsNotificationScopeEnum get notificationScope;
  // enum notificationScopeEnum {  due_soon,  threshold,  };

  /// `system` follows the device's light or dark mode; `light` is the day look, `dark` the evening look. 
  @BuiltValueField(wireName: r'appearance')
  SettingsAppearanceEnum get appearance;
  // enum appearanceEnum {  system,  light,  dark,  };

  Settings._();

  factory Settings([void updates(SettingsBuilder b)]) = _$Settings;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SettingsBuilder b) => b
      ..locale = SettingsLocaleEnum.valueOf('en')
      ..timezone = 'UTC'
      ..showcaseThresholdDays = 7
      ..notificationsEnabled = true
      ..notificationTime = '08:00'
      ..notificationScope = SettingsNotificationScopeEnum.valueOf('due_soon')
      ..appearance = SettingsAppearanceEnum.valueOf('system');

  @BuiltValueSerializer(custom: true)
  static Serializer<Settings> get serializer => _$SettingsSerializer();
}

class _$SettingsSerializer implements PrimitiveSerializer<Settings> {
  @override
  final Iterable<Type> types = const [Settings, _$Settings];

  @override
  final String wireName = r'Settings';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    Settings object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'locale';
    yield serializers.serialize(
      object.locale,
      specifiedType: const FullType(SettingsLocaleEnum),
    );
    yield r'timezone';
    yield serializers.serialize(
      object.timezone,
      specifiedType: const FullType(String),
    );
    yield r'showcase_threshold_days';
    yield serializers.serialize(
      object.showcaseThresholdDays,
      specifiedType: const FullType(int),
    );
    yield r'notifications_enabled';
    yield serializers.serialize(
      object.notificationsEnabled,
      specifiedType: const FullType(bool),
    );
    yield r'notification_time';
    yield serializers.serialize(
      object.notificationTime,
      specifiedType: const FullType(String),
    );
    yield r'notification_scope';
    yield serializers.serialize(
      object.notificationScope,
      specifiedType: const FullType(SettingsNotificationScopeEnum),
    );
    yield r'appearance';
    yield serializers.serialize(
      object.appearance,
      specifiedType: const FullType(SettingsAppearanceEnum),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    Settings object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required SettingsBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'locale':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(SettingsLocaleEnum),
          ) as SettingsLocaleEnum;
          result.locale = valueDes;
          break;
        case r'timezone':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.timezone = valueDes;
          break;
        case r'showcase_threshold_days':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.showcaseThresholdDays = valueDes;
          break;
        case r'notifications_enabled':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.notificationsEnabled = valueDes;
          break;
        case r'notification_time':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.notificationTime = valueDes;
          break;
        case r'notification_scope':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(SettingsNotificationScopeEnum),
          ) as SettingsNotificationScopeEnum;
          result.notificationScope = valueDes;
          break;
        case r'appearance':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(SettingsAppearanceEnum),
          ) as SettingsAppearanceEnum;
          result.appearance = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  Settings deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SettingsBuilder();
    final serializedList = (serialized as Iterable<Object?>).toList();
    final unhandled = <Object?>[];
    _deserializeProperties(
      serializers,
      serialized,
      specifiedType: specifiedType,
      serializedList: serializedList,
      unhandled: unhandled,
      result: result,
    );
    return result.build();
  }
}


class SettingsLocaleEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'en')
  static const SettingsLocaleEnum en = _$settingsLocaleEnum_en;
  @BuiltValueEnumConst(wireName: r'it')
  static const SettingsLocaleEnum it = _$settingsLocaleEnum_it;
  @BuiltValueEnumConst(wireName: r'unknown_default_open_api', fallback: true)
  static const SettingsLocaleEnum unknownDefaultOpenApi = _$settingsLocaleEnum_unknownDefaultOpenApi;

  static Serializer<SettingsLocaleEnum> get serializer => _$settingsLocaleEnumSerializer;

  const SettingsLocaleEnum._(String name): super(name);

  static BuiltSet<SettingsLocaleEnum> get values => _$settingsLocaleEnumValues;
  static SettingsLocaleEnum valueOf(String name) => _$settingsLocaleEnumValueOf(name);
}

/// `due_soon` notifies about expired items and items expiring today or tomorrow; `threshold` notifies about items up to `showcase_threshold_days`. 
class SettingsNotificationScopeEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'due_soon')
  static const SettingsNotificationScopeEnum dueSoon = _$settingsNotificationScopeEnum_dueSoon;
  @BuiltValueEnumConst(wireName: r'threshold')
  static const SettingsNotificationScopeEnum threshold = _$settingsNotificationScopeEnum_threshold;
  @BuiltValueEnumConst(wireName: r'unknown_default_open_api', fallback: true)
  static const SettingsNotificationScopeEnum unknownDefaultOpenApi = _$settingsNotificationScopeEnum_unknownDefaultOpenApi;

  static Serializer<SettingsNotificationScopeEnum> get serializer => _$settingsNotificationScopeEnumSerializer;

  const SettingsNotificationScopeEnum._(String name): super(name);

  static BuiltSet<SettingsNotificationScopeEnum> get values => _$settingsNotificationScopeEnumValues;
  static SettingsNotificationScopeEnum valueOf(String name) => _$settingsNotificationScopeEnumValueOf(name);
}

/// `system` follows the device's light or dark mode; `light` is the day look, `dark` the evening look. 
class SettingsAppearanceEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'system')
  static const SettingsAppearanceEnum system = _$settingsAppearanceEnum_system;
  @BuiltValueEnumConst(wireName: r'light')
  static const SettingsAppearanceEnum light = _$settingsAppearanceEnum_light;
  @BuiltValueEnumConst(wireName: r'dark')
  static const SettingsAppearanceEnum dark = _$settingsAppearanceEnum_dark;
  @BuiltValueEnumConst(wireName: r'unknown_default_open_api', fallback: true)
  static const SettingsAppearanceEnum unknownDefaultOpenApi = _$settingsAppearanceEnum_unknownDefaultOpenApi;

  static Serializer<SettingsAppearanceEnum> get serializer => _$settingsAppearanceEnumSerializer;

  const SettingsAppearanceEnum._(String name): super(name);

  static BuiltSet<SettingsAppearanceEnum> get values => _$settingsAppearanceEnumValues;
  static SettingsAppearanceEnum valueOf(String name) => _$settingsAppearanceEnumValueOf(name);
}

