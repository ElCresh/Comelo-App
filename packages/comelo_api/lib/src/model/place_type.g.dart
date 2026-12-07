// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'place_type.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const PlaceType _$fridge = const PlaceType._('fridge');
const PlaceType _$freezer = const PlaceType._('freezer');
const PlaceType _$pantry = const PlaceType._('pantry');
const PlaceType _$other = const PlaceType._('other');
const PlaceType _$unknownDefaultOpenApi =
    const PlaceType._('unknownDefaultOpenApi');

PlaceType _$valueOf(String name) {
  switch (name) {
    case 'fridge':
      return _$fridge;
    case 'freezer':
      return _$freezer;
    case 'pantry':
      return _$pantry;
    case 'other':
      return _$other;
    case 'unknownDefaultOpenApi':
      return _$unknownDefaultOpenApi;
    default:
      return _$unknownDefaultOpenApi;
  }
}

final BuiltSet<PlaceType> _$values = BuiltSet<PlaceType>(const <PlaceType>[
  _$fridge,
  _$freezer,
  _$pantry,
  _$other,
  _$unknownDefaultOpenApi,
]);

class _$PlaceTypeMeta {
  const _$PlaceTypeMeta();
  PlaceType get fridge => _$fridge;
  PlaceType get freezer => _$freezer;
  PlaceType get pantry => _$pantry;
  PlaceType get other => _$other;
  PlaceType get unknownDefaultOpenApi => _$unknownDefaultOpenApi;
  PlaceType valueOf(String name) => _$valueOf(name);
  BuiltSet<PlaceType> get values => _$values;
}

abstract class _$PlaceTypeMixin {
  // ignore: non_constant_identifier_names
  _$PlaceTypeMeta get PlaceType => const _$PlaceTypeMeta();
}

Serializer<PlaceType> _$placeTypeSerializer = _$PlaceTypeSerializer();

class _$PlaceTypeSerializer implements PrimitiveSerializer<PlaceType> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'fridge': 'fridge',
    'freezer': 'freezer',
    'pantry': 'pantry',
    'other': 'other',
    'unknownDefaultOpenApi': 'unknown_default_open_api',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'fridge': 'fridge',
    'freezer': 'freezer',
    'pantry': 'pantry',
    'other': 'other',
    'unknown_default_open_api': 'unknownDefaultOpenApi',
  };

  @override
  final Iterable<Type> types = const <Type>[PlaceType];
  @override
  final String wireName = 'PlaceType';

  @override
  Object serialize(Serializers serializers, PlaceType object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  PlaceType deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      PlaceType.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
