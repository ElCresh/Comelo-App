// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'place.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$Place extends Place {
  @override
  final String id;
  @override
  final String name;
  @override
  final PlaceType type;
  @override
  final int position;

  factory _$Place([void Function(PlaceBuilder)? updates]) =>
      (PlaceBuilder()..update(updates))._build();

  _$Place._(
      {required this.id,
      required this.name,
      required this.type,
      required this.position})
      : super._();
  @override
  Place rebuild(void Function(PlaceBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PlaceBuilder toBuilder() => PlaceBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Place &&
        id == other.id &&
        name == other.name &&
        type == other.type &&
        position == other.position;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, type.hashCode);
    _$hash = $jc(_$hash, position.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'Place')
          ..add('id', id)
          ..add('name', name)
          ..add('type', type)
          ..add('position', position))
        .toString();
  }
}

class PlaceBuilder implements Builder<Place, PlaceBuilder> {
  _$Place? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  PlaceType? _type;
  PlaceType? get type => _$this._type;
  set type(PlaceType? type) => _$this._type = type;

  int? _position;
  int? get position => _$this._position;
  set position(int? position) => _$this._position = position;

  PlaceBuilder() {
    Place._defaults(this);
  }

  PlaceBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _name = $v.name;
      _type = $v.type;
      _position = $v.position;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Place other) {
    _$v = other as _$Place;
  }

  @override
  void update(void Function(PlaceBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Place build() => _build();

  _$Place _build() {
    final _$result = _$v ??
        _$Place._(
          id: BuiltValueNullFieldError.checkNotNull(id, r'Place', 'id'),
          name: BuiltValueNullFieldError.checkNotNull(name, r'Place', 'name'),
          type: BuiltValueNullFieldError.checkNotNull(type, r'Place', 'type'),
          position: BuiltValueNullFieldError.checkNotNull(
              position, r'Place', 'position'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
