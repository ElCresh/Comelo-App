//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'instance.g.dart';

/// Instance
///
/// Properties:
/// * [registrationOpen] - Whether anyone can register without an invitation.
/// * [version] - Server version.
/// * [sourceUrl] - Where the source code of the running version is published (AGPL-3.0 section 13).
@BuiltValue()
abstract class Instance implements Built<Instance, InstanceBuilder> {
  /// Whether anyone can register without an invitation.
  @BuiltValueField(wireName: r'registration_open')
  bool get registrationOpen;

  /// Server version.
  @BuiltValueField(wireName: r'version')
  String get version;

  /// Where the source code of the running version is published (AGPL-3.0 section 13).
  @BuiltValueField(wireName: r'source_url')
  String get sourceUrl;

  Instance._();

  factory Instance([void updates(InstanceBuilder b)]) = _$Instance;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(InstanceBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<Instance> get serializer => _$InstanceSerializer();
}

class _$InstanceSerializer implements PrimitiveSerializer<Instance> {
  @override
  final Iterable<Type> types = const [Instance, _$Instance];

  @override
  final String wireName = r'Instance';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    Instance object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'registration_open';
    yield serializers.serialize(
      object.registrationOpen,
      specifiedType: const FullType(bool),
    );
    yield r'version';
    yield serializers.serialize(
      object.version,
      specifiedType: const FullType(String),
    );
    yield r'source_url';
    yield serializers.serialize(
      object.sourceUrl,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    Instance object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required InstanceBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'registration_open':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.registrationOpen = valueDes;
          break;
        case r'version':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.version = valueDes;
          break;
        case r'source_url':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.sourceUrl = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  Instance deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = InstanceBuilder();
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


