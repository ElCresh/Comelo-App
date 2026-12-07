// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'instance.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$Instance extends Instance {
  @override
  final bool registrationOpen;
  @override
  final String version;
  @override
  final String sourceUrl;

  factory _$Instance([void Function(InstanceBuilder)? updates]) =>
      (InstanceBuilder()..update(updates))._build();

  _$Instance._(
      {required this.registrationOpen,
      required this.version,
      required this.sourceUrl})
      : super._();
  @override
  Instance rebuild(void Function(InstanceBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  InstanceBuilder toBuilder() => InstanceBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Instance &&
        registrationOpen == other.registrationOpen &&
        version == other.version &&
        sourceUrl == other.sourceUrl;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, registrationOpen.hashCode);
    _$hash = $jc(_$hash, version.hashCode);
    _$hash = $jc(_$hash, sourceUrl.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'Instance')
          ..add('registrationOpen', registrationOpen)
          ..add('version', version)
          ..add('sourceUrl', sourceUrl))
        .toString();
  }
}

class InstanceBuilder implements Builder<Instance, InstanceBuilder> {
  _$Instance? _$v;

  bool? _registrationOpen;
  bool? get registrationOpen => _$this._registrationOpen;
  set registrationOpen(bool? registrationOpen) =>
      _$this._registrationOpen = registrationOpen;

  String? _version;
  String? get version => _$this._version;
  set version(String? version) => _$this._version = version;

  String? _sourceUrl;
  String? get sourceUrl => _$this._sourceUrl;
  set sourceUrl(String? sourceUrl) => _$this._sourceUrl = sourceUrl;

  InstanceBuilder() {
    Instance._defaults(this);
  }

  InstanceBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _registrationOpen = $v.registrationOpen;
      _version = $v.version;
      _sourceUrl = $v.sourceUrl;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Instance other) {
    _$v = other as _$Instance;
  }

  @override
  void update(void Function(InstanceBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Instance build() => _build();

  _$Instance _build() {
    final _$result = _$v ??
        _$Instance._(
          registrationOpen: BuiltValueNullFieldError.checkNotNull(
              registrationOpen, r'Instance', 'registrationOpen'),
          version: BuiltValueNullFieldError.checkNotNull(
              version, r'Instance', 'version'),
          sourceUrl: BuiltValueNullFieldError.checkNotNull(
              sourceUrl, r'Instance', 'sourceUrl'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
