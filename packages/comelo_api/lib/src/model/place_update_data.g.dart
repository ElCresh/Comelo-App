// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'place_update_data.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$PlaceUpdateData extends PlaceUpdateData {
  @override
  final String placeId;
  @override
  final String? name;
  @override
  final PlaceType? type;
  @override
  final int? position;

  factory _$PlaceUpdateData([void Function(PlaceUpdateDataBuilder)? updates]) =>
      (PlaceUpdateDataBuilder()..update(updates))._build();

  _$PlaceUpdateData._(
      {required this.placeId, this.name, this.type, this.position})
      : super._();
  @override
  PlaceUpdateData rebuild(void Function(PlaceUpdateDataBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PlaceUpdateDataBuilder toBuilder() => PlaceUpdateDataBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PlaceUpdateData &&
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
    return (newBuiltValueToStringHelper(r'PlaceUpdateData')
          ..add('placeId', placeId)
          ..add('name', name)
          ..add('type', type)
          ..add('position', position))
        .toString();
  }
}

class PlaceUpdateDataBuilder
    implements Builder<PlaceUpdateData, PlaceUpdateDataBuilder> {
  _$PlaceUpdateData? _$v;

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

  PlaceUpdateDataBuilder() {
    PlaceUpdateData._defaults(this);
  }

  PlaceUpdateDataBuilder get _$this {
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
  void replace(PlaceUpdateData other) {
    _$v = other as _$PlaceUpdateData;
  }

  @override
  void update(void Function(PlaceUpdateDataBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PlaceUpdateData build() => _build();

  _$PlaceUpdateData _build() {
    final _$result = _$v ??
        _$PlaceUpdateData._(
          placeId: BuiltValueNullFieldError.checkNotNull(
              placeId, r'PlaceUpdateData', 'placeId'),
          name: name,
          type: type,
          position: position,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
