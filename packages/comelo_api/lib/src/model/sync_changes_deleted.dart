//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'sync_changes_deleted.g.dart';

/// SyncChangesDeleted
///
/// Properties:
/// * [places] - Ids of places deleted after the cursor.
@BuiltValue()
abstract class SyncChangesDeleted implements Built<SyncChangesDeleted, SyncChangesDeletedBuilder> {
  /// Ids of places deleted after the cursor.
  @BuiltValueField(wireName: r'places')
  BuiltList<String> get places;

  SyncChangesDeleted._();

  factory SyncChangesDeleted([void updates(SyncChangesDeletedBuilder b)]) = _$SyncChangesDeleted;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SyncChangesDeletedBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<SyncChangesDeleted> get serializer => _$SyncChangesDeletedSerializer();
}

class _$SyncChangesDeletedSerializer implements PrimitiveSerializer<SyncChangesDeleted> {
  @override
  final Iterable<Type> types = const [SyncChangesDeleted, _$SyncChangesDeleted];

  @override
  final String wireName = r'SyncChangesDeleted';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SyncChangesDeleted object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'places';
    yield serializers.serialize(
      object.places,
      specifiedType: const FullType(BuiltList, [FullType(String)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    SyncChangesDeleted object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required SyncChangesDeletedBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'places':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(String)]),
          ) as BuiltList<String>;
          result.places.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  SyncChangesDeleted deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SyncChangesDeletedBuilder();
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


