//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'place_type.g.dart';

class PlaceType extends EnumClass {

  @BuiltValueEnumConst(wireName: r'fridge')
  static const PlaceType fridge = _$fridge;
  @BuiltValueEnumConst(wireName: r'freezer')
  static const PlaceType freezer = _$freezer;
  @BuiltValueEnumConst(wireName: r'pantry')
  static const PlaceType pantry = _$pantry;
  @BuiltValueEnumConst(wireName: r'other')
  static const PlaceType other = _$other;
  @BuiltValueEnumConst(wireName: r'unknown_default_open_api', fallback: true)
  static const PlaceType unknownDefaultOpenApi = _$unknownDefaultOpenApi;

  static Serializer<PlaceType> get serializer => _$placeTypeSerializer;

  const PlaceType._(String name): super(name);

  static BuiltSet<PlaceType> get values => _$values;
  static PlaceType valueOf(String name) => _$valueOf(name);
}

/// Optionally, enum_class can generate a mixin to go with your enum for use
/// with Angular. It exposes your enum constants as getters. So, if you mix it
/// in to your Dart component class, the values become available to the
/// corresponding Angular template.
///
/// Trigger mixin generation by writing a line like this one next to your enum.
abstract class PlaceTypeMixin = Object with _$PlaceTypeMixin;

