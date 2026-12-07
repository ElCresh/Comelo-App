// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sync_changes_deleted.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$SyncChangesDeleted extends SyncChangesDeleted {
  @override
  final BuiltList<String> places;

  factory _$SyncChangesDeleted(
          [void Function(SyncChangesDeletedBuilder)? updates]) =>
      (SyncChangesDeletedBuilder()..update(updates))._build();

  _$SyncChangesDeleted._({required this.places}) : super._();
  @override
  SyncChangesDeleted rebuild(
          void Function(SyncChangesDeletedBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SyncChangesDeletedBuilder toBuilder() =>
      SyncChangesDeletedBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SyncChangesDeleted && places == other.places;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, places.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SyncChangesDeleted')
          ..add('places', places))
        .toString();
  }
}

class SyncChangesDeletedBuilder
    implements Builder<SyncChangesDeleted, SyncChangesDeletedBuilder> {
  _$SyncChangesDeleted? _$v;

  ListBuilder<String>? _places;
  ListBuilder<String> get places => _$this._places ??= ListBuilder<String>();
  set places(ListBuilder<String>? places) => _$this._places = places;

  SyncChangesDeletedBuilder() {
    SyncChangesDeleted._defaults(this);
  }

  SyncChangesDeletedBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _places = $v.places.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SyncChangesDeleted other) {
    _$v = other as _$SyncChangesDeleted;
  }

  @override
  void update(void Function(SyncChangesDeletedBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SyncChangesDeleted build() => _build();

  _$SyncChangesDeleted _build() {
    _$SyncChangesDeleted _$result;
    try {
      _$result = _$v ??
          _$SyncChangesDeleted._(
            places: places.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'places';
        places.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'SyncChangesDeleted', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
