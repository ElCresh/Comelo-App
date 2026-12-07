//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'shape.g.dart';

/// Package shape; the same names as the shape assets of this repository.
class Shape extends EnumClass {

  @BuiltValueEnumConst(wireName: r'jar')
  static const Shape jar = _$jar;
  @BuiltValueEnumConst(wireName: r'bottle')
  static const Shape bottle = _$bottle;
  @BuiltValueEnumConst(wireName: r'can')
  static const Shape can = _$can;
  @BuiltValueEnumConst(wireName: r'box')
  static const Shape box = _$box;
  @BuiltValueEnumConst(wireName: r'carton')
  static const Shape carton = _$carton;
  @BuiltValueEnumConst(wireName: r'bag')
  static const Shape bag = _$bag;
  @BuiltValueEnumConst(wireName: r'tray')
  static const Shape tray = _$tray;
  @BuiltValueEnumConst(wireName: r'egg-carton')
  static const Shape eggCarton = _$eggCarton;
  @BuiltValueEnumConst(wireName: r'generic')
  static const Shape generic = _$generic;
  @BuiltValueEnumConst(wireName: r'unknown_default_open_api', fallback: true)
  static const Shape unknownDefaultOpenApi = _$unknownDefaultOpenApi;

  static Serializer<Shape> get serializer => _$shapeSerializer;

  const Shape._(String name): super(name);

  static BuiltSet<Shape> get values => _$values;
  static Shape valueOf(String name) => _$valueOf(name);
}

/// Optionally, enum_class can generate a mixin to go with your enum for use
/// with Angular. It exposes your enum constants as getters. So, if you mix it
/// in to your Dart component class, the values become available to the
/// corresponding Angular template.
///
/// Trigger mixin generation by writing a line like this one next to your enum.
abstract class ShapeMixin = Object with _$ShapeMixin;

