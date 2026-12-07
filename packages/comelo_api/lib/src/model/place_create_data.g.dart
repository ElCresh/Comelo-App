// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'place_create_data.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$PlaceCreateData extends PlaceCreateData {
  @override
  final String placeId;
  @override
  final String name;
  @override
  final PlaceType type;
  @override
  final int position;

  factory _$PlaceCreateData([void Function(PlaceCreateDataBuilder)? updates]) =>
      (PlaceCreateDataBuilder()..update(updates))._build();

  _$PlaceCreateData._(
      {required this.placeId,
      required this.name,
      required this.type,
      required this.position})
      : super._();
  @override
  PlaceCreateData rebuild(void Function(PlaceCreateDataBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PlaceCreateDataBuilder toBuilder() => PlaceCreateDataBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PlaceCreateData &&
        placeId == other.placeId &&
        name == other.name &&
        type == other.type &&
        position == other.position;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, placeId.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, type.hashCode);
    _$hash = $jc(_$hash, position.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'PlaceCreateData')
          ..add('placeId', placeId)
          ..add('name', name)
          ..add('type', type)
          ..add('position', position))
        .toString();
  }
}

class PlaceCreateDataBuilder
    implements Builder<PlaceCreateData, PlaceCreateDataBuilder> {
  _$PlaceCreateData? _$v;

  String? _placeId;
  String? get placeId => _$this._placeId;
  set placeId(String? placeId) => _$this._placeId = placeId;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  PlaceType? _type;
  PlaceType? get type => _$this._type;
  set type(PlaceType? type) => _$this._type = type;

  int? _position;
  int? get position => _$this._position;
  set position(int? position) => _$this._position = position;

  PlaceCreateDataBuilder() {
    PlaceCreateData._defaults(this);
  }

  PlaceCreateDataBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _placeId = $v.placeId;
      _name = $v.name;
      _type = $v.type;
      _position = $v.position;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PlaceCreateData other) {
    _$v = other as _$PlaceCreateData;
  }

  @override
  void update(void Function(PlaceCreateDataBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PlaceCreateData build() => _build();

  _$PlaceCreateData _build() {
    final _$result = _$v ??
        _$PlaceCreateData._(
          placeId: BuiltValueNullFieldError.checkNotNull(
              placeId, r'PlaceCreateData', 'placeId'),
          name: BuiltValueNullFieldError.checkNotNull(
              name, r'PlaceCreateData', 'name'),
          type: BuiltValueNullFieldError.checkNotNull(
              type, r'PlaceCreateData', 'type'),
          position: BuiltValueNullFieldError.checkNotNull(
              position, r'PlaceCreateData', 'position'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
