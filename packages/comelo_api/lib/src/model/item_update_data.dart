//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:comelo_api/src/model/date.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'item_update_data.g.dart';

/// Writes the fields present; never changes count, place or product. `expiry_date` and `expiry_month_only` are one field and are sent together. `opened_on` and `opened_shelf_life_days` need an opened item (`not_opened`); `opened_on: null` is `opened_on_required`. A rejection applies no field; no field present is `applied` with no effect. `item_closed` on a closed item. 
///
/// Properties:
/// * [itemId] 
/// * [expiryDate] 
/// * [expiryMonthOnly] 
/// * [openedOn] - Null is valid here but always rejected with `opened_on_required`.
/// * [openedShelfLifeDays] 
@BuiltValue()
abstract class ItemUpdateData implements Built<ItemUpdateData, ItemUpdateDataBuilder> {
  @BuiltValueField(wireName: r'item_id')
  String get itemId;

  @BuiltValueField(wireName: r'expiry_date')
  Date? get expiryDate;

  @BuiltValueField(wireName: r'expiry_month_only')
  bool? get expiryMonthOnly;

  /// Null is valid here but always rejected with `opened_on_required`.
  @BuiltValueField(wireName: r'opened_on')
  Date? get openedOn;

  @BuiltValueField(wireName: r'opened_shelf_life_days')
  int? get openedShelfLifeDays;

  ItemUpdateData._();

  factory ItemUpdateData([void updates(ItemUpdateDataBuilder b)]) = _$ItemUpdateData;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ItemUpdateDataBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ItemUpdateData> get serializer => _$ItemUpdateDataSerializer();
}

class _$ItemUpdateDataSerializer implements PrimitiveSerializer<ItemUpdateData> {
  @override
  final Iterable<Type> types = const [ItemUpdateData, _$ItemUpdateData];

  @override
  final String wireName = r'ItemUpdateData';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ItemUpdateData object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'item_id';
    yield serializers.serialize(
      object.itemId,
      specifiedType: const FullType(String),
    );
    if (object.expiryDate != null) {
      yield r'expiry_date';
      yield serializers.serialize(
        object.expiryDate,
        specifiedType: const FullType.nullable(Date),
      );
    }
    if (object.expiryMonthOnly != null) {
      yield r'expiry_month_only';
      yield serializers.serialize(
        object.expiryMonthOnly,
        specifiedType: const FullType(bool),
      );
    }
    if (object.openedOn != null) {
      yield r'opened_on';
      yield serializers.serialize(
        object.openedOn,
        specifiedType: const FullType.nullable(Date),
      );
    }
    if (object.openedShelfLifeDays != null) {
      yield r'opened_shelf_life_days';
      yield serializers.serialize(
        object.openedShelfLifeDays,
        specifiedType: const FullType.nullable(int),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    ItemUpdateData object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ItemUpdateDataBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'item_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.itemId = valueDes;
          break;
        case r'expiry_date':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(Date),
          ) as Date?;
          if (valueDes == null) continue;
          result.expiryDate = valueDes;
          break;
        case r'expiry_month_only':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.expiryMonthOnly = valueDes;
          break;
        case r'opened_on':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(Date),
          ) as Date?;
          if (valueDes == null) continue;
          result.openedOn = valueDes;
          break;
        case r'opened_shelf_life_days':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.openedShelfLifeDays = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ItemUpdateData deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ItemUpdateDataBuilder();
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


