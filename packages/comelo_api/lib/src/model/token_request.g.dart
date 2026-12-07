// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'token_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$TokenRequest extends TokenRequest {
  @override
  final String email;
  @override
  final String password;
  @override
  final String deviceName;
  @override
  final String? twoFactorCode;

  factory _$TokenRequest([void Function(TokenRequestBuilder)? updates]) =>
      (TokenRequestBuilder()..update(updates))._build();

  _$TokenRequest._(
      {required this.email,
      required this.password,
      required this.deviceName,
      this.twoFactorCode})
      : super._();
  @override
  TokenRequest rebuild(void Function(TokenRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  TokenRequestBuilder toBuilder() => TokenRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is TokenRequest &&
        email == other.email &&
        password == other.password &&
        deviceName == other.deviceName &&
        twoFactorCode == other.twoFactorCode;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, email.hashCode);
    _$hash = $jc(_$hash, password.hashCode);
    _$hash = $jc(_$hash, deviceName.hashCode);
    _$hash = $jc(_$hash, twoFactorCode.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'TokenRequest')
          ..add('email', email)
          ..add('password', password)
          ..add('deviceName', deviceName)
          ..add('twoFactorCode', twoFactorCode))
        .toString();
  }
}

class TokenRequestBuilder
    implements Builder<TokenRequest, TokenRequestBuilder> {
  _$TokenRequest? _$v;

  String? _email;
  String? get email => _$this._email;
  set email(String? email) => _$this._email = email;

  String? _password;
  String? get password => _$this._password;
  set password(String? password) => _$this._password = password;

  String? _deviceName;
  String? get deviceName => _$this._deviceName;
  set deviceName(String? deviceName) => _$this._deviceName = deviceName;

  String? _twoFactorCode;
  String? get twoFactorCode => _$this._twoFactorCode;
  set twoFactorCode(String? twoFactorCode) =>
      _$this._twoFactorCode = twoFactorCode;

  TokenRequestBuilder() {
    TokenRequest._defaults(this);
  }

  TokenRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _email = $v.email;
      _password = $v.password;
      _deviceName = $v.deviceName;
      _twoFactorCode = $v.twoFactorCode;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(TokenRequest other) {
    _$v = other as _$TokenRequest;
  }

  @override
  void update(void Function(TokenRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  TokenRequest build() => _build();

  _$TokenRequest _build() {
    final _$result = _$v ??
        _$TokenRequest._(
          email: BuiltValueNullFieldError.checkNotNull(
              email, r'TokenRequest', 'email'),
          password: BuiltValueNullFieldError.checkNotNull(
              password, r'TokenRequest', 'password'),
          deviceName: BuiltValueNullFieldError.checkNotNull(
              deviceName, r'TokenRequest', 'deviceName'),
          twoFactorCode: twoFactorCode,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
