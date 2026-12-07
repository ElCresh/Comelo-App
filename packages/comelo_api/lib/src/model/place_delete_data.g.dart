// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'place_delete_data.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$PlaceDeleteData extends PlaceDeleteData {
  @override
  final String placeId;

  factory _$PlaceDeleteData([void Function(PlaceDeleteDataBuilder)? updates]) =>
      (PlaceDeleteDataBuilder()..update(updates))._build();

  _$PlaceDeleteData._({required this.placeId}) : super._();
  @override
  PlaceDeleteData rebuild(void Function(PlaceDeleteDataBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PlaceDeleteDataBuilder toBuilder() => PlaceDeleteDataBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PlaceDeleteData && placeId == other.placeId;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, placeId.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'PlaceDeleteData')
          ..add('placeId', placeId))
        .toString();
  }
}

class PlaceDeleteDataBuilder
    implements Builder<PlaceDeleteData, PlaceDeleteDataBuilder> {
  _$PlaceDeleteData? _$v;

  String? _placeId;
  String? get placeId => _$this._placeId;
  set placeId(String? placeId) => _$this._placeId = placeId;

  PlaceDeleteDataBuilder() {
    PlaceDeleteData._defaults(this);
  }

  PlaceDeleteDataBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _placeId = $v.placeId;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PlaceDeleteData other) {
    _$v = other as _$PlaceDeleteData;
  }

  @override
  void update(void Function(PlaceDeleteDataBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PlaceDeleteData build() => _build();

  _$PlaceDeleteData _build() {
    final _$result = _$v ??
        _$PlaceDeleteData._(
          placeId: BuiltValueNullFieldError.checkNotNull(
              placeId, r'PlaceDeleteData', 'placeId'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
