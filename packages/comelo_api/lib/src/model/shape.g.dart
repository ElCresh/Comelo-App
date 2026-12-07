// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shape.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const Shape _$jar = const Shape._('jar');
const Shape _$bottle = const Shape._('bottle');
const Shape _$can = const Shape._('can');
const Shape _$box = const Shape._('box');
const Shape _$carton = const Shape._('carton');
const Shape _$bag = const Shape._('bag');
const Shape _$tray = const Shape._('tray');
const Shape _$eggCarton = const Shape._('eggCarton');
const Shape _$generic = const Shape._('generic');
const Shape _$unknownDefaultOpenApi = const Shape._('unknownDefaultOpenApi');

Shape _$valueOf(String name) {
  switch (name) {
    case 'jar':
      return _$jar;
    case 'bottle':
      return _$bottle;
    case 'can':
      return _$can;
    case 'box':
      return _$box;
    case 'carton':
      return _$carton;
    case 'bag':
      return _$bag;
    case 'tray':
      return _$tray;
    case 'eggCarton':
      return _$eggCarton;
    case 'generic':
      return _$generic;
    case 'unknownDefaultOpenApi':
      return _$unknownDefaultOpenApi;
    default:
      return _$unknownDefaultOpenApi;
  }
}

final BuiltSet<Shape> _$values = BuiltSet<Shape>(const <Shape>[
  _$jar,
  _$bottle,
  _$can,
  _$box,
  _$carton,
  _$bag,
  _$tray,
  _$eggCarton,
  _$generic,
  _$unknownDefaultOpenApi,
]);

class _$ShapeMeta {
  const _$ShapeMeta();
  Shape get jar => _$jar;
  Shape get bottle => _$bottle;
  Shape get can => _$can;
  Shape get box => _$box;
  Shape get carton => _$carton;
  Shape get bag => _$bag;
  Shape get tray => _$tray;
  Shape get eggCarton => _$eggCarton;
  Shape get generic => _$generic;
  Shape get unknownDefaultOpenApi => _$unknownDefaultOpenApi;
  Shape valueOf(String name) => _$valueOf(name);
  BuiltSet<Shape> get values => _$values;
}

abstract class _$ShapeMixin {
  // ignore: non_constant_identifier_names
  _$ShapeMeta get Shape => const _$ShapeMeta();
}

Serializer<Shape> _$shapeSerializer = _$ShapeSerializer();

class _$ShapeSerializer implements PrimitiveSerializer<Shape> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'jar': 'jar',
    'bottle': 'bottle',
    'can': 'can',
    'box': 'box',
    'carton': 'carton',
    'bag': 'bag',
    'tray': 'tray',
    'eggCarton': 'egg-carton',
    'generic': 'generic',
    'unknownDefaultOpenApi': 'unknown_default_open_api',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'jar': 'jar',
    'bottle': 'bottle',
    'can': 'can',
    'box': 'box',
    'carton': 'carton',
    'bag': 'bag',
    'tray': 'tray',
    'egg-carton': 'eggCarton',
    'generic': 'generic',
    'unknown_default_open_api': 'unknownDefaultOpenApi',
  };

  @override
  final Iterable<Type> types = const <Type>[Shape];
  @override
  final String wireName = 'Shape';

  @override
  Object serialize(Serializers serializers, Shape object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  Shape deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      Shape.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
