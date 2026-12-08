// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $AccountTable extends Account
    with TableInfo<$AccountTable, AccountRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AccountTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<int> userId = GeneratedColumn<int>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
    'email',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _settingsJsonMeta = const VerificationMeta(
    'settingsJson',
  );
  @override
  late final GeneratedColumn<String> settingsJson = GeneratedColumn<String>(
    'settings_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [userId, name, email, settingsJson];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'account';
  @override
  VerificationContext validateIntegrity(
    Insertable<AccountRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    }
    if (data.containsKey('email')) {
      context.handle(
        _emailMeta,
        email.isAcceptableOrUnknown(data['email']!, _emailMeta),
      );
    }
    if (data.containsKey('settings_json')) {
      context.handle(
        _settingsJsonMeta,
        settingsJson.isAcceptableOrUnknown(
          data['settings_json']!,
          _settingsJsonMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {userId};
  @override
  AccountRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AccountRecord(
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}user_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      ),
      email: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email'],
      ),
      settingsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}settings_json'],
      ),
    );
  }

  @override
  $AccountTable createAlias(String alias) {
    return $AccountTable(attachedDatabase, alias);
  }
}

class AccountRecord extends DataClass implements Insertable<AccountRecord> {
  final int userId;
  final String? name;
  final String? email;

  /// `Settings` of the contract, as JSON.
  final String? settingsJson;
  const AccountRecord({
    required this.userId,
    this.name,
    this.email,
    this.settingsJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['user_id'] = Variable<int>(userId);
    if (!nullToAbsent || name != null) {
      map['name'] = Variable<String>(name);
    }
    if (!nullToAbsent || email != null) {
      map['email'] = Variable<String>(email);
    }
    if (!nullToAbsent || settingsJson != null) {
      map['settings_json'] = Variable<String>(settingsJson);
    }
    return map;
  }

  AccountCompanion toCompanion(bool nullToAbsent) {
    return AccountCompanion(
      userId: Value(userId),
      name: name == null && nullToAbsent ? const Value.absent() : Value(name),
      email: email == null && nullToAbsent
          ? const Value.absent()
          : Value(email),
      settingsJson: settingsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(settingsJson),
    );
  }

  factory AccountRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AccountRecord(
      userId: serializer.fromJson<int>(json['userId']),
      name: serializer.fromJson<String?>(json['name']),
      email: serializer.fromJson<String?>(json['email']),
      settingsJson: serializer.fromJson<String?>(json['settingsJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'userId': serializer.toJson<int>(userId),
      'name': serializer.toJson<String?>(name),
      'email': serializer.toJson<String?>(email),
      'settingsJson': serializer.toJson<String?>(settingsJson),
    };
  }

  AccountRecord copyWith({
    int? userId,
    Value<String?> name = const Value.absent(),
    Value<String?> email = const Value.absent(),
    Value<String?> settingsJson = const Value.absent(),
  }) => AccountRecord(
    userId: userId ?? this.userId,
    name: name.present ? name.value : this.name,
    email: email.present ? email.value : this.email,
    settingsJson: settingsJson.present ? settingsJson.value : this.settingsJson,
  );
  AccountRecord copyWithCompanion(AccountCompanion data) {
    return AccountRecord(
      userId: data.userId.present ? data.userId.value : this.userId,
      name: data.name.present ? data.name.value : this.name,
      email: data.email.present ? data.email.value : this.email,
      settingsJson: data.settingsJson.present
          ? data.settingsJson.value
          : this.settingsJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AccountRecord(')
          ..write('userId: $userId, ')
          ..write('name: $name, ')
          ..write('email: $email, ')
          ..write('settingsJson: $settingsJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(userId, name, email, settingsJson);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AccountRecord &&
          other.userId == this.userId &&
          other.name == this.name &&
          other.email == this.email &&
          other.settingsJson == this.settingsJson);
}

class AccountCompanion extends UpdateCompanion<AccountRecord> {
  final Value<int> userId;
  final Value<String?> name;
  final Value<String?> email;
  final Value<String?> settingsJson;
  const AccountCompanion({
    this.userId = const Value.absent(),
    this.name = const Value.absent(),
    this.email = const Value.absent(),
    this.settingsJson = const Value.absent(),
  });
  AccountCompanion.insert({
    this.userId = const Value.absent(),
    this.name = const Value.absent(),
    this.email = const Value.absent(),
    this.settingsJson = const Value.absent(),
  });
  static Insertable<AccountRecord> custom({
    Expression<int>? userId,
    Expression<String>? name,
    Expression<String>? email,
    Expression<String>? settingsJson,
  }) {
    return RawValuesInsertable({
      if (userId != null) 'user_id': userId,
      if (name != null) 'name': name,
      if (email != null) 'email': email,
      if (settingsJson != null) 'settings_json': settingsJson,
    });
  }

  AccountCompanion copyWith({
    Value<int>? userId,
    Value<String?>? name,
    Value<String?>? email,
    Value<String?>? settingsJson,
  }) {
    return AccountCompanion(
      userId: userId ?? this.userId,
      name: name ?? this.name,
      email: email ?? this.email,
      settingsJson: settingsJson ?? this.settingsJson,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (userId.present) {
      map['user_id'] = Variable<int>(userId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (settingsJson.present) {
      map['settings_json'] = Variable<String>(settingsJson.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AccountCompanion(')
          ..write('userId: $userId, ')
          ..write('name: $name, ')
          ..write('email: $email, ')
          ..write('settingsJson: $settingsJson')
          ..write(')'))
        .toString();
  }
}

class $HouseholdsTable extends Households
    with TableInfo<$HouseholdsTable, HouseholdRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HouseholdsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notificationsMutedMeta =
      const VerificationMeta('notificationsMuted');
  @override
  late final GeneratedColumn<bool> notificationsMuted = GeneratedColumn<bool>(
    'notifications_muted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("notifications_muted" IN (0, 1))',
    ),
  );
  static const VerificationMeta _memberCountMeta = const VerificationMeta(
    'memberCount',
  );
  @override
  late final GeneratedColumn<int> memberCount = GeneratedColumn<int>(
    'member_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cursorMeta = const VerificationMeta('cursor');
  @override
  late final GeneratedColumn<int> cursor = GeneratedColumn<int>(
    'cursor',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastSyncedAtMeta = const VerificationMeta(
    'lastSyncedAt',
  );
  @override
  late final GeneratedColumn<String> lastSyncedAt = GeneratedColumn<String>(
    'last_synced_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    role,
    notificationsMuted,
    memberCount,
    cursor,
    lastSyncedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'households';
  @override
  VerificationContext validateIntegrity(
    Insertable<HouseholdRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    } else if (isInserting) {
      context.missing(_roleMeta);
    }
    if (data.containsKey('notifications_muted')) {
      context.handle(
        _notificationsMutedMeta,
        notificationsMuted.isAcceptableOrUnknown(
          data['notifications_muted']!,
          _notificationsMutedMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_notificationsMutedMeta);
    }
    if (data.containsKey('member_count')) {
      context.handle(
        _memberCountMeta,
        memberCount.isAcceptableOrUnknown(
          data['member_count']!,
          _memberCountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_memberCountMeta);
    }
    if (data.containsKey('cursor')) {
      context.handle(
        _cursorMeta,
        cursor.isAcceptableOrUnknown(data['cursor']!, _cursorMeta),
      );
    }
    if (data.containsKey('last_synced_at')) {
      context.handle(
        _lastSyncedAtMeta,
        lastSyncedAt.isAcceptableOrUnknown(
          data['last_synced_at']!,
          _lastSyncedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  HouseholdRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HouseholdRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      )!,
      notificationsMuted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}notifications_muted'],
      )!,
      memberCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}member_count'],
      )!,
      cursor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cursor'],
      ),
      lastSyncedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_synced_at'],
      ),
    );
  }

  @override
  $HouseholdsTable createAlias(String alias) {
    return $HouseholdsTable(attachedDatabase, alias);
  }
}

class HouseholdRecord extends DataClass implements Insertable<HouseholdRecord> {
  final String id;
  final String name;

  /// `owner` or `member`.
  final String role;
  final bool notificationsMuted;
  final int memberCount;

  /// Sync cursor; null until the first snapshot.
  final int? cursor;

  /// UTC ISO 8601 time of the last snapshot or changes stored.
  final String? lastSyncedAt;
  const HouseholdRecord({
    required this.id,
    required this.name,
    required this.role,
    required this.notificationsMuted,
    required this.memberCount,
    this.cursor,
    this.lastSyncedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['role'] = Variable<String>(role);
    map['notifications_muted'] = Variable<bool>(notificationsMuted);
    map['member_count'] = Variable<int>(memberCount);
    if (!nullToAbsent || cursor != null) {
      map['cursor'] = Variable<int>(cursor);
    }
    if (!nullToAbsent || lastSyncedAt != null) {
      map['last_synced_at'] = Variable<String>(lastSyncedAt);
    }
    return map;
  }

  HouseholdsCompanion toCompanion(bool nullToAbsent) {
    return HouseholdsCompanion(
      id: Value(id),
      name: Value(name),
      role: Value(role),
      notificationsMuted: Value(notificationsMuted),
      memberCount: Value(memberCount),
      cursor: cursor == null && nullToAbsent
          ? const Value.absent()
          : Value(cursor),
      lastSyncedAt: lastSyncedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSyncedAt),
    );
  }

  factory HouseholdRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HouseholdRecord(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      role: serializer.fromJson<String>(json['role']),
      notificationsMuted: serializer.fromJson<bool>(json['notificationsMuted']),
      memberCount: serializer.fromJson<int>(json['memberCount']),
      cursor: serializer.fromJson<int?>(json['cursor']),
      lastSyncedAt: serializer.fromJson<String?>(json['lastSyncedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'role': serializer.toJson<String>(role),
      'notificationsMuted': serializer.toJson<bool>(notificationsMuted),
      'memberCount': serializer.toJson<int>(memberCount),
      'cursor': serializer.toJson<int?>(cursor),
      'lastSyncedAt': serializer.toJson<String?>(lastSyncedAt),
    };
  }

  HouseholdRecord copyWith({
    String? id,
    String? name,
    String? role,
    bool? notificationsMuted,
    int? memberCount,
    Value<int?> cursor = const Value.absent(),
    Value<String?> lastSyncedAt = const Value.absent(),
  }) => HouseholdRecord(
    id: id ?? this.id,
    name: name ?? this.name,
    role: role ?? this.role,
    notificationsMuted: notificationsMuted ?? this.notificationsMuted,
    memberCount: memberCount ?? this.memberCount,
    cursor: cursor.present ? cursor.value : this.cursor,
    lastSyncedAt: lastSyncedAt.present ? lastSyncedAt.value : this.lastSyncedAt,
  );
  HouseholdRecord copyWithCompanion(HouseholdsCompanion data) {
    return HouseholdRecord(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      role: data.role.present ? data.role.value : this.role,
      notificationsMuted: data.notificationsMuted.present
          ? data.notificationsMuted.value
          : this.notificationsMuted,
      memberCount: data.memberCount.present
          ? data.memberCount.value
          : this.memberCount,
      cursor: data.cursor.present ? data.cursor.value : this.cursor,
      lastSyncedAt: data.lastSyncedAt.present
          ? data.lastSyncedAt.value
          : this.lastSyncedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HouseholdRecord(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('role: $role, ')
          ..write('notificationsMuted: $notificationsMuted, ')
          ..write('memberCount: $memberCount, ')
          ..write('cursor: $cursor, ')
          ..write('lastSyncedAt: $lastSyncedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    role,
    notificationsMuted,
    memberCount,
    cursor,
    lastSyncedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HouseholdRecord &&
          other.id == this.id &&
          other.name == this.name &&
          other.role == this.role &&
          other.notificationsMuted == this.notificationsMuted &&
          other.memberCount == this.memberCount &&
          other.cursor == this.cursor &&
          other.lastSyncedAt == this.lastSyncedAt);
}

class HouseholdsCompanion extends UpdateCompanion<HouseholdRecord> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> role;
  final Value<bool> notificationsMuted;
  final Value<int> memberCount;
  final Value<int?> cursor;
  final Value<String?> lastSyncedAt;
  final Value<int> rowid;
  const HouseholdsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.role = const Value.absent(),
    this.notificationsMuted = const Value.absent(),
    this.memberCount = const Value.absent(),
    this.cursor = const Value.absent(),
    this.lastSyncedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HouseholdsCompanion.insert({
    required String id,
    required String name,
    required String role,
    required bool notificationsMuted,
    required int memberCount,
    this.cursor = const Value.absent(),
    this.lastSyncedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       role = Value(role),
       notificationsMuted = Value(notificationsMuted),
       memberCount = Value(memberCount);
  static Insertable<HouseholdRecord> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? role,
    Expression<bool>? notificationsMuted,
    Expression<int>? memberCount,
    Expression<int>? cursor,
    Expression<String>? lastSyncedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (role != null) 'role': role,
      if (notificationsMuted != null) 'notifications_muted': notificationsMuted,
      if (memberCount != null) 'member_count': memberCount,
      if (cursor != null) 'cursor': cursor,
      if (lastSyncedAt != null) 'last_synced_at': lastSyncedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HouseholdsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? role,
    Value<bool>? notificationsMuted,
    Value<int>? memberCount,
    Value<int?>? cursor,
    Value<String?>? lastSyncedAt,
    Value<int>? rowid,
  }) {
    return HouseholdsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      role: role ?? this.role,
      notificationsMuted: notificationsMuted ?? this.notificationsMuted,
      memberCount: memberCount ?? this.memberCount,
      cursor: cursor ?? this.cursor,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (notificationsMuted.present) {
      map['notifications_muted'] = Variable<bool>(notificationsMuted.value);
    }
    if (memberCount.present) {
      map['member_count'] = Variable<int>(memberCount.value);
    }
    if (cursor.present) {
      map['cursor'] = Variable<int>(cursor.value);
    }
    if (lastSyncedAt.present) {
      map['last_synced_at'] = Variable<String>(lastSyncedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HouseholdsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('role: $role, ')
          ..write('notificationsMuted: $notificationsMuted, ')
          ..write('memberCount: $memberCount, ')
          ..write('cursor: $cursor, ')
          ..write('lastSyncedAt: $lastSyncedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PlacesTable extends Places with TableInfo<$PlacesTable, PlaceRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlacesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _householdIdMeta = const VerificationMeta(
    'householdId',
  );
  @override
  late final GeneratedColumn<String> householdId = GeneratedColumn<String>(
    'household_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    householdId,
    id,
    name,
    type,
    position,
    deleted,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'places';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlaceRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('household_id')) {
      context.handle(
        _householdIdMeta,
        householdId.isAcceptableOrUnknown(
          data['household_id']!,
          _householdIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_householdIdMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {householdId, id};
  @override
  PlaceRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlaceRecord(
      householdId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}household_id'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
    );
  }

  @override
  $PlacesTable createAlias(String alias) {
    return $PlacesTable(attachedDatabase, alias);
  }
}

class PlaceRecord extends DataClass implements Insertable<PlaceRecord> {
  final String householdId;
  final String id;
  final String name;
  final String type;
  final int position;

  /// Deleted on the server: kept because closed items refer to it and an
  /// update can restore it.
  final bool deleted;
  const PlaceRecord({
    required this.householdId,
    required this.id,
    required this.name,
    required this.type,
    required this.position,
    required this.deleted,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['household_id'] = Variable<String>(householdId);
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['type'] = Variable<String>(type);
    map['position'] = Variable<int>(position);
    map['deleted'] = Variable<bool>(deleted);
    return map;
  }

  PlacesCompanion toCompanion(bool nullToAbsent) {
    return PlacesCompanion(
      householdId: Value(householdId),
      id: Value(id),
      name: Value(name),
      type: Value(type),
      position: Value(position),
      deleted: Value(deleted),
    );
  }

  factory PlaceRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlaceRecord(
      householdId: serializer.fromJson<String>(json['householdId']),
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      type: serializer.fromJson<String>(json['type']),
      position: serializer.fromJson<int>(json['position']),
      deleted: serializer.fromJson<bool>(json['deleted']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'householdId': serializer.toJson<String>(householdId),
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'type': serializer.toJson<String>(type),
      'position': serializer.toJson<int>(position),
      'deleted': serializer.toJson<bool>(deleted),
    };
  }

  PlaceRecord copyWith({
    String? householdId,
    String? id,
    String? name,
    String? type,
    int? position,
    bool? deleted,
  }) => PlaceRecord(
    householdId: householdId ?? this.householdId,
    id: id ?? this.id,
    name: name ?? this.name,
    type: type ?? this.type,
    position: position ?? this.position,
    deleted: deleted ?? this.deleted,
  );
  PlaceRecord copyWithCompanion(PlacesCompanion data) {
    return PlaceRecord(
      householdId: data.householdId.present
          ? data.householdId.value
          : this.householdId,
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      type: data.type.present ? data.type.value : this.type,
      position: data.position.present ? data.position.value : this.position,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlaceRecord(')
          ..write('householdId: $householdId, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('position: $position, ')
          ..write('deleted: $deleted')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(householdId, id, name, type, position, deleted);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlaceRecord &&
          other.householdId == this.householdId &&
          other.id == this.id &&
          other.name == this.name &&
          other.type == this.type &&
          other.position == this.position &&
          other.deleted == this.deleted);
}

class PlacesCompanion extends UpdateCompanion<PlaceRecord> {
  final Value<String> householdId;
  final Value<String> id;
  final Value<String> name;
  final Value<String> type;
  final Value<int> position;
  final Value<bool> deleted;
  final Value<int> rowid;
  const PlacesCompanion({
    this.householdId = const Value.absent(),
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.type = const Value.absent(),
    this.position = const Value.absent(),
    this.deleted = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlacesCompanion.insert({
    required String householdId,
    required String id,
    required String name,
    required String type,
    required int position,
    this.deleted = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : householdId = Value(householdId),
       id = Value(id),
       name = Value(name),
       type = Value(type),
       position = Value(position);
  static Insertable<PlaceRecord> custom({
    Expression<String>? householdId,
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? type,
    Expression<int>? position,
    Expression<bool>? deleted,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (householdId != null) 'household_id': householdId,
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (type != null) 'type': type,
      if (position != null) 'position': position,
      if (deleted != null) 'deleted': deleted,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlacesCompanion copyWith({
    Value<String>? householdId,
    Value<String>? id,
    Value<String>? name,
    Value<String>? type,
    Value<int>? position,
    Value<bool>? deleted,
    Value<int>? rowid,
  }) {
    return PlacesCompanion(
      householdId: householdId ?? this.householdId,
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      position: position ?? this.position,
      deleted: deleted ?? this.deleted,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (householdId.present) {
      map['household_id'] = Variable<String>(householdId.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlacesCompanion(')
          ..write('householdId: $householdId, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('position: $position, ')
          ..write('deleted: $deleted, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProductsTable extends Products
    with TableInfo<$ProductsTable, ProductRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProductsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _householdIdMeta = const VerificationMeta(
    'householdId',
  );
  @override
  late final GeneratedColumn<String> householdId = GeneratedColumn<String>(
    'household_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _barcodeMeta = const VerificationMeta(
    'barcode',
  );
  @override
  late final GeneratedColumn<String> barcode = GeneratedColumn<String>(
    'barcode',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _brandMeta = const VerificationMeta('brand');
  @override
  late final GeneratedColumn<String> brand = GeneratedColumn<String>(
    'brand',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _packageDescriptionMeta =
      const VerificationMeta('packageDescription');
  @override
  late final GeneratedColumn<String> packageDescription =
      GeneratedColumn<String>(
        'package_description',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _shapeMeta = const VerificationMeta('shape');
  @override
  late final GeneratedColumn<String> shape = GeneratedColumn<String>(
    'shape',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _resolvedShapeMeta = const VerificationMeta(
    'resolvedShape',
  );
  @override
  late final GeneratedColumn<String> resolvedShape = GeneratedColumn<String>(
    'resolved_shape',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typicalShelfLifeDaysMeta =
      const VerificationMeta('typicalShelfLifeDays');
  @override
  late final GeneratedColumn<int> typicalShelfLifeDays = GeneratedColumn<int>(
    'typical_shelf_life_days',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _openedShelfLifeDaysMeta =
      const VerificationMeta('openedShelfLifeDays');
  @override
  late final GeneratedColumn<int> openedShelfLifeDays = GeneratedColumn<int>(
    'opened_shelf_life_days',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _unitsPerPackageMeta = const VerificationMeta(
    'unitsPerPackage',
  );
  @override
  late final GeneratedColumn<int> unitsPerPackage = GeneratedColumn<int>(
    'units_per_package',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    householdId,
    id,
    barcode,
    name,
    brand,
    packageDescription,
    shape,
    resolvedShape,
    typicalShelfLifeDays,
    openedShelfLifeDays,
    unitsPerPackage,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'products';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProductRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('household_id')) {
      context.handle(
        _householdIdMeta,
        householdId.isAcceptableOrUnknown(
          data['household_id']!,
          _householdIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_householdIdMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('barcode')) {
      context.handle(
        _barcodeMeta,
        barcode.isAcceptableOrUnknown(data['barcode']!, _barcodeMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    }
    if (data.containsKey('brand')) {
      context.handle(
        _brandMeta,
        brand.isAcceptableOrUnknown(data['brand']!, _brandMeta),
      );
    }
    if (data.containsKey('package_description')) {
      context.handle(
        _packageDescriptionMeta,
        packageDescription.isAcceptableOrUnknown(
          data['package_description']!,
          _packageDescriptionMeta,
        ),
      );
    }
    if (data.containsKey('shape')) {
      context.handle(
        _shapeMeta,
        shape.isAcceptableOrUnknown(data['shape']!, _shapeMeta),
      );
    }
    if (data.containsKey('resolved_shape')) {
      context.handle(
        _resolvedShapeMeta,
        resolvedShape.isAcceptableOrUnknown(
          data['resolved_shape']!,
          _resolvedShapeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_resolvedShapeMeta);
    }
    if (data.containsKey('typical_shelf_life_days')) {
      context.handle(
        _typicalShelfLifeDaysMeta,
        typicalShelfLifeDays.isAcceptableOrUnknown(
          data['typical_shelf_life_days']!,
          _typicalShelfLifeDaysMeta,
        ),
      );
    }
    if (data.containsKey('opened_shelf_life_days')) {
      context.handle(
        _openedShelfLifeDaysMeta,
        openedShelfLifeDays.isAcceptableOrUnknown(
          data['opened_shelf_life_days']!,
          _openedShelfLifeDaysMeta,
        ),
      );
    }
    if (data.containsKey('units_per_package')) {
      context.handle(
        _unitsPerPackageMeta,
        unitsPerPackage.isAcceptableOrUnknown(
          data['units_per_package']!,
          _unitsPerPackageMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {householdId, id};
  @override
  ProductRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProductRecord(
      householdId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}household_id'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      barcode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}barcode'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      ),
      brand: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}brand'],
      ),
      packageDescription: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}package_description'],
      ),
      shape: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shape'],
      ),
      resolvedShape: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}resolved_shape'],
      )!,
      typicalShelfLifeDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}typical_shelf_life_days'],
      ),
      openedShelfLifeDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}opened_shelf_life_days'],
      ),
      unitsPerPackage: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}units_per_package'],
      ),
    );
  }

  @override
  $ProductsTable createAlias(String alias) {
    return $ProductsTable(attachedDatabase, alias);
  }
}

class ProductRecord extends DataClass implements Insertable<ProductRecord> {
  final String householdId;
  final String id;
  final String? barcode;
  final String? name;
  final String? brand;
  final String? packageDescription;
  final String? shape;
  final String resolvedShape;
  final int? typicalShelfLifeDays;
  final int? openedShelfLifeDays;
  final int? unitsPerPackage;
  const ProductRecord({
    required this.householdId,
    required this.id,
    this.barcode,
    this.name,
    this.brand,
    this.packageDescription,
    this.shape,
    required this.resolvedShape,
    this.typicalShelfLifeDays,
    this.openedShelfLifeDays,
    this.unitsPerPackage,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['household_id'] = Variable<String>(householdId);
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || barcode != null) {
      map['barcode'] = Variable<String>(barcode);
    }
    if (!nullToAbsent || name != null) {
      map['name'] = Variable<String>(name);
    }
    if (!nullToAbsent || brand != null) {
      map['brand'] = Variable<String>(brand);
    }
    if (!nullToAbsent || packageDescription != null) {
      map['package_description'] = Variable<String>(packageDescription);
    }
    if (!nullToAbsent || shape != null) {
      map['shape'] = Variable<String>(shape);
    }
    map['resolved_shape'] = Variable<String>(resolvedShape);
    if (!nullToAbsent || typicalShelfLifeDays != null) {
      map['typical_shelf_life_days'] = Variable<int>(typicalShelfLifeDays);
    }
    if (!nullToAbsent || openedShelfLifeDays != null) {
      map['opened_shelf_life_days'] = Variable<int>(openedShelfLifeDays);
    }
    if (!nullToAbsent || unitsPerPackage != null) {
      map['units_per_package'] = Variable<int>(unitsPerPackage);
    }
    return map;
  }

  ProductsCompanion toCompanion(bool nullToAbsent) {
    return ProductsCompanion(
      householdId: Value(householdId),
      id: Value(id),
      barcode: barcode == null && nullToAbsent
          ? const Value.absent()
          : Value(barcode),
      name: name == null && nullToAbsent ? const Value.absent() : Value(name),
      brand: brand == null && nullToAbsent
          ? const Value.absent()
          : Value(brand),
      packageDescription: packageDescription == null && nullToAbsent
          ? const Value.absent()
          : Value(packageDescription),
      shape: shape == null && nullToAbsent
          ? const Value.absent()
          : Value(shape),
      resolvedShape: Value(resolvedShape),
      typicalShelfLifeDays: typicalShelfLifeDays == null && nullToAbsent
          ? const Value.absent()
          : Value(typicalShelfLifeDays),
      openedShelfLifeDays: openedShelfLifeDays == null && nullToAbsent
          ? const Value.absent()
          : Value(openedShelfLifeDays),
      unitsPerPackage: unitsPerPackage == null && nullToAbsent
          ? const Value.absent()
          : Value(unitsPerPackage),
    );
  }

  factory ProductRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProductRecord(
      householdId: serializer.fromJson<String>(json['householdId']),
      id: serializer.fromJson<String>(json['id']),
      barcode: serializer.fromJson<String?>(json['barcode']),
      name: serializer.fromJson<String?>(json['name']),
      brand: serializer.fromJson<String?>(json['brand']),
      packageDescription: serializer.fromJson<String?>(
        json['packageDescription'],
      ),
      shape: serializer.fromJson<String?>(json['shape']),
      resolvedShape: serializer.fromJson<String>(json['resolvedShape']),
      typicalShelfLifeDays: serializer.fromJson<int?>(
        json['typicalShelfLifeDays'],
      ),
      openedShelfLifeDays: serializer.fromJson<int?>(
        json['openedShelfLifeDays'],
      ),
      unitsPerPackage: serializer.fromJson<int?>(json['unitsPerPackage']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'householdId': serializer.toJson<String>(householdId),
      'id': serializer.toJson<String>(id),
      'barcode': serializer.toJson<String?>(barcode),
      'name': serializer.toJson<String?>(name),
      'brand': serializer.toJson<String?>(brand),
      'packageDescription': serializer.toJson<String?>(packageDescription),
      'shape': serializer.toJson<String?>(shape),
      'resolvedShape': serializer.toJson<String>(resolvedShape),
      'typicalShelfLifeDays': serializer.toJson<int?>(typicalShelfLifeDays),
      'openedShelfLifeDays': serializer.toJson<int?>(openedShelfLifeDays),
      'unitsPerPackage': serializer.toJson<int?>(unitsPerPackage),
    };
  }

  ProductRecord copyWith({
    String? householdId,
    String? id,
    Value<String?> barcode = const Value.absent(),
    Value<String?> name = const Value.absent(),
    Value<String?> brand = const Value.absent(),
    Value<String?> packageDescription = const Value.absent(),
    Value<String?> shape = const Value.absent(),
    String? resolvedShape,
    Value<int?> typicalShelfLifeDays = const Value.absent(),
    Value<int?> openedShelfLifeDays = const Value.absent(),
    Value<int?> unitsPerPackage = const Value.absent(),
  }) => ProductRecord(
    householdId: householdId ?? this.householdId,
    id: id ?? this.id,
    barcode: barcode.present ? barcode.value : this.barcode,
    name: name.present ? name.value : this.name,
    brand: brand.present ? brand.value : this.brand,
    packageDescription: packageDescription.present
        ? packageDescription.value
        : this.packageDescription,
    shape: shape.present ? shape.value : this.shape,
    resolvedShape: resolvedShape ?? this.resolvedShape,
    typicalShelfLifeDays: typicalShelfLifeDays.present
        ? typicalShelfLifeDays.value
        : this.typicalShelfLifeDays,
    openedShelfLifeDays: openedShelfLifeDays.present
        ? openedShelfLifeDays.value
        : this.openedShelfLifeDays,
    unitsPerPackage: unitsPerPackage.present
        ? unitsPerPackage.value
        : this.unitsPerPackage,
  );
  ProductRecord copyWithCompanion(ProductsCompanion data) {
    return ProductRecord(
      householdId: data.householdId.present
          ? data.householdId.value
          : this.householdId,
      id: data.id.present ? data.id.value : this.id,
      barcode: data.barcode.present ? data.barcode.value : this.barcode,
      name: data.name.present ? data.name.value : this.name,
      brand: data.brand.present ? data.brand.value : this.brand,
      packageDescription: data.packageDescription.present
          ? data.packageDescription.value
          : this.packageDescription,
      shape: data.shape.present ? data.shape.value : this.shape,
      resolvedShape: data.resolvedShape.present
          ? data.resolvedShape.value
          : this.resolvedShape,
      typicalShelfLifeDays: data.typicalShelfLifeDays.present
          ? data.typicalShelfLifeDays.value
          : this.typicalShelfLifeDays,
      openedShelfLifeDays: data.openedShelfLifeDays.present
          ? data.openedShelfLifeDays.value
          : this.openedShelfLifeDays,
      unitsPerPackage: data.unitsPerPackage.present
          ? data.unitsPerPackage.value
          : this.unitsPerPackage,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProductRecord(')
          ..write('householdId: $householdId, ')
          ..write('id: $id, ')
          ..write('barcode: $barcode, ')
          ..write('name: $name, ')
          ..write('brand: $brand, ')
          ..write('packageDescription: $packageDescription, ')
          ..write('shape: $shape, ')
          ..write('resolvedShape: $resolvedShape, ')
          ..write('typicalShelfLifeDays: $typicalShelfLifeDays, ')
          ..write('openedShelfLifeDays: $openedShelfLifeDays, ')
          ..write('unitsPerPackage: $unitsPerPackage')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    householdId,
    id,
    barcode,
    name,
    brand,
    packageDescription,
    shape,
    resolvedShape,
    typicalShelfLifeDays,
    openedShelfLifeDays,
    unitsPerPackage,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProductRecord &&
          other.householdId == this.householdId &&
          other.id == this.id &&
          other.barcode == this.barcode &&
          other.name == this.name &&
          other.brand == this.brand &&
          other.packageDescription == this.packageDescription &&
          other.shape == this.shape &&
          other.resolvedShape == this.resolvedShape &&
          other.typicalShelfLifeDays == this.typicalShelfLifeDays &&
          other.openedShelfLifeDays == this.openedShelfLifeDays &&
          other.unitsPerPackage == this.unitsPerPackage);
}

class ProductsCompanion extends UpdateCompanion<ProductRecord> {
  final Value<String> householdId;
  final Value<String> id;
  final Value<String?> barcode;
  final Value<String?> name;
  final Value<String?> brand;
  final Value<String?> packageDescription;
  final Value<String?> shape;
  final Value<String> resolvedShape;
  final Value<int?> typicalShelfLifeDays;
  final Value<int?> openedShelfLifeDays;
  final Value<int?> unitsPerPackage;
  final Value<int> rowid;
  const ProductsCompanion({
    this.householdId = const Value.absent(),
    this.id = const Value.absent(),
    this.barcode = const Value.absent(),
    this.name = const Value.absent(),
    this.brand = const Value.absent(),
    this.packageDescription = const Value.absent(),
    this.shape = const Value.absent(),
    this.resolvedShape = const Value.absent(),
    this.typicalShelfLifeDays = const Value.absent(),
    this.openedShelfLifeDays = const Value.absent(),
    this.unitsPerPackage = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProductsCompanion.insert({
    required String householdId,
    required String id,
    this.barcode = const Value.absent(),
    this.name = const Value.absent(),
    this.brand = const Value.absent(),
    this.packageDescription = const Value.absent(),
    this.shape = const Value.absent(),
    required String resolvedShape,
    this.typicalShelfLifeDays = const Value.absent(),
    this.openedShelfLifeDays = const Value.absent(),
    this.unitsPerPackage = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : householdId = Value(householdId),
       id = Value(id),
       resolvedShape = Value(resolvedShape);
  static Insertable<ProductRecord> custom({
    Expression<String>? householdId,
    Expression<String>? id,
    Expression<String>? barcode,
    Expression<String>? name,
    Expression<String>? brand,
    Expression<String>? packageDescription,
    Expression<String>? shape,
    Expression<String>? resolvedShape,
    Expression<int>? typicalShelfLifeDays,
    Expression<int>? openedShelfLifeDays,
    Expression<int>? unitsPerPackage,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (householdId != null) 'household_id': householdId,
      if (id != null) 'id': id,
      if (barcode != null) 'barcode': barcode,
      if (name != null) 'name': name,
      if (brand != null) 'brand': brand,
      if (packageDescription != null) 'package_description': packageDescription,
      if (shape != null) 'shape': shape,
      if (resolvedShape != null) 'resolved_shape': resolvedShape,
      if (typicalShelfLifeDays != null)
        'typical_shelf_life_days': typicalShelfLifeDays,
      if (openedShelfLifeDays != null)
        'opened_shelf_life_days': openedShelfLifeDays,
      if (unitsPerPackage != null) 'units_per_package': unitsPerPackage,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProductsCompanion copyWith({
    Value<String>? householdId,
    Value<String>? id,
    Value<String?>? barcode,
    Value<String?>? name,
    Value<String?>? brand,
    Value<String?>? packageDescription,
    Value<String?>? shape,
    Value<String>? resolvedShape,
    Value<int?>? typicalShelfLifeDays,
    Value<int?>? openedShelfLifeDays,
    Value<int?>? unitsPerPackage,
    Value<int>? rowid,
  }) {
    return ProductsCompanion(
      householdId: householdId ?? this.householdId,
      id: id ?? this.id,
      barcode: barcode ?? this.barcode,
      name: name ?? this.name,
      brand: brand ?? this.brand,
      packageDescription: packageDescription ?? this.packageDescription,
      shape: shape ?? this.shape,
      resolvedShape: resolvedShape ?? this.resolvedShape,
      typicalShelfLifeDays: typicalShelfLifeDays ?? this.typicalShelfLifeDays,
      openedShelfLifeDays: openedShelfLifeDays ?? this.openedShelfLifeDays,
      unitsPerPackage: unitsPerPackage ?? this.unitsPerPackage,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (householdId.present) {
      map['household_id'] = Variable<String>(householdId.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (barcode.present) {
      map['barcode'] = Variable<String>(barcode.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (brand.present) {
      map['brand'] = Variable<String>(brand.value);
    }
    if (packageDescription.present) {
      map['package_description'] = Variable<String>(packageDescription.value);
    }
    if (shape.present) {
      map['shape'] = Variable<String>(shape.value);
    }
    if (resolvedShape.present) {
      map['resolved_shape'] = Variable<String>(resolvedShape.value);
    }
    if (typicalShelfLifeDays.present) {
      map['typical_shelf_life_days'] = Variable<int>(
        typicalShelfLifeDays.value,
      );
    }
    if (openedShelfLifeDays.present) {
      map['opened_shelf_life_days'] = Variable<int>(openedShelfLifeDays.value);
    }
    if (unitsPerPackage.present) {
      map['units_per_package'] = Variable<int>(unitsPerPackage.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProductsCompanion(')
          ..write('householdId: $householdId, ')
          ..write('id: $id, ')
          ..write('barcode: $barcode, ')
          ..write('name: $name, ')
          ..write('brand: $brand, ')
          ..write('packageDescription: $packageDescription, ')
          ..write('shape: $shape, ')
          ..write('resolvedShape: $resolvedShape, ')
          ..write('typicalShelfLifeDays: $typicalShelfLifeDays, ')
          ..write('openedShelfLifeDays: $openedShelfLifeDays, ')
          ..write('unitsPerPackage: $unitsPerPackage, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProductAliasesTable extends ProductAliases
    with TableInfo<$ProductAliasesTable, ProductAliasRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProductAliasesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _householdIdMeta = const VerificationMeta(
    'householdId',
  );
  @override
  late final GeneratedColumn<String> householdId = GeneratedColumn<String>(
    'household_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _oldProductIdMeta = const VerificationMeta(
    'oldProductId',
  );
  @override
  late final GeneratedColumn<String> oldProductId = GeneratedColumn<String>(
    'old_product_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _productIdMeta = const VerificationMeta(
    'productId',
  );
  @override
  late final GeneratedColumn<String> productId = GeneratedColumn<String>(
    'product_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [householdId, oldProductId, productId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'product_aliases';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProductAliasRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('household_id')) {
      context.handle(
        _householdIdMeta,
        householdId.isAcceptableOrUnknown(
          data['household_id']!,
          _householdIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_householdIdMeta);
    }
    if (data.containsKey('old_product_id')) {
      context.handle(
        _oldProductIdMeta,
        oldProductId.isAcceptableOrUnknown(
          data['old_product_id']!,
          _oldProductIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_oldProductIdMeta);
    }
    if (data.containsKey('product_id')) {
      context.handle(
        _productIdMeta,
        productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta),
      );
    } else if (isInserting) {
      context.missing(_productIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {householdId, oldProductId};
  @override
  ProductAliasRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProductAliasRecord(
      householdId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}household_id'],
      )!,
      oldProductId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}old_product_id'],
      )!,
      productId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_id'],
      )!,
    );
  }

  @override
  $ProductAliasesTable createAlias(String alias) {
    return $ProductAliasesTable(attachedDatabase, alias);
  }
}

class ProductAliasRecord extends DataClass
    implements Insertable<ProductAliasRecord> {
  final String householdId;
  final String oldProductId;
  final String productId;
  const ProductAliasRecord({
    required this.householdId,
    required this.oldProductId,
    required this.productId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['household_id'] = Variable<String>(householdId);
    map['old_product_id'] = Variable<String>(oldProductId);
    map['product_id'] = Variable<String>(productId);
    return map;
  }

  ProductAliasesCompanion toCompanion(bool nullToAbsent) {
    return ProductAliasesCompanion(
      householdId: Value(householdId),
      oldProductId: Value(oldProductId),
      productId: Value(productId),
    );
  }

  factory ProductAliasRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProductAliasRecord(
      householdId: serializer.fromJson<String>(json['householdId']),
      oldProductId: serializer.fromJson<String>(json['oldProductId']),
      productId: serializer.fromJson<String>(json['productId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'householdId': serializer.toJson<String>(householdId),
      'oldProductId': serializer.toJson<String>(oldProductId),
      'productId': serializer.toJson<String>(productId),
    };
  }

  ProductAliasRecord copyWith({
    String? householdId,
    String? oldProductId,
    String? productId,
  }) => ProductAliasRecord(
    householdId: householdId ?? this.householdId,
    oldProductId: oldProductId ?? this.oldProductId,
    productId: productId ?? this.productId,
  );
  ProductAliasRecord copyWithCompanion(ProductAliasesCompanion data) {
    return ProductAliasRecord(
      householdId: data.householdId.present
          ? data.householdId.value
          : this.householdId,
      oldProductId: data.oldProductId.present
          ? data.oldProductId.value
          : this.oldProductId,
      productId: data.productId.present ? data.productId.value : this.productId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProductAliasRecord(')
          ..write('householdId: $householdId, ')
          ..write('oldProductId: $oldProductId, ')
          ..write('productId: $productId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(householdId, oldProductId, productId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProductAliasRecord &&
          other.householdId == this.householdId &&
          other.oldProductId == this.oldProductId &&
          other.productId == this.productId);
}

class ProductAliasesCompanion extends UpdateCompanion<ProductAliasRecord> {
  final Value<String> householdId;
  final Value<String> oldProductId;
  final Value<String> productId;
  final Value<int> rowid;
  const ProductAliasesCompanion({
    this.householdId = const Value.absent(),
    this.oldProductId = const Value.absent(),
    this.productId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProductAliasesCompanion.insert({
    required String householdId,
    required String oldProductId,
    required String productId,
    this.rowid = const Value.absent(),
  }) : householdId = Value(householdId),
       oldProductId = Value(oldProductId),
       productId = Value(productId);
  static Insertable<ProductAliasRecord> custom({
    Expression<String>? householdId,
    Expression<String>? oldProductId,
    Expression<String>? productId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (householdId != null) 'household_id': householdId,
      if (oldProductId != null) 'old_product_id': oldProductId,
      if (productId != null) 'product_id': productId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProductAliasesCompanion copyWith({
    Value<String>? householdId,
    Value<String>? oldProductId,
    Value<String>? productId,
    Value<int>? rowid,
  }) {
    return ProductAliasesCompanion(
      householdId: householdId ?? this.householdId,
      oldProductId: oldProductId ?? this.oldProductId,
      productId: productId ?? this.productId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (householdId.present) {
      map['household_id'] = Variable<String>(householdId.value);
    }
    if (oldProductId.present) {
      map['old_product_id'] = Variable<String>(oldProductId.value);
    }
    if (productId.present) {
      map['product_id'] = Variable<String>(productId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProductAliasesCompanion(')
          ..write('householdId: $householdId, ')
          ..write('oldProductId: $oldProductId, ')
          ..write('productId: $productId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ItemsTable extends Items with TableInfo<$ItemsTable, ItemRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _householdIdMeta = const VerificationMeta(
    'householdId',
  );
  @override
  late final GeneratedColumn<String> householdId = GeneratedColumn<String>(
    'household_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _productIdMeta = const VerificationMeta(
    'productId',
  );
  @override
  late final GeneratedColumn<String> productId = GeneratedColumn<String>(
    'product_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _placeIdMeta = const VerificationMeta(
    'placeId',
  );
  @override
  late final GeneratedColumn<String> placeId = GeneratedColumn<String>(
    'place_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _itemCountMeta = const VerificationMeta(
    'itemCount',
  );
  @override
  late final GeneratedColumn<int> itemCount = GeneratedColumn<int>(
    'count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _expiryDateMeta = const VerificationMeta(
    'expiryDate',
  );
  @override
  late final GeneratedColumn<String> expiryDate = GeneratedColumn<String>(
    'expiry_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _expiryMonthOnlyMeta = const VerificationMeta(
    'expiryMonthOnly',
  );
  @override
  late final GeneratedColumn<bool> expiryMonthOnly = GeneratedColumn<bool>(
    'expiry_month_only',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("expiry_month_only" IN (0, 1))',
    ),
  );
  static const VerificationMeta _openedOnMeta = const VerificationMeta(
    'openedOn',
  );
  @override
  late final GeneratedColumn<String> openedOn = GeneratedColumn<String>(
    'opened_on',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _openedShelfLifeDaysMeta =
      const VerificationMeta('openedShelfLifeDays');
  @override
  late final GeneratedColumn<int> openedShelfLifeDays = GeneratedColumn<int>(
    'opened_shelf_life_days',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _closedMeta = const VerificationMeta('closed');
  @override
  late final GeneratedColumn<bool> closed = GeneratedColumn<bool>(
    'closed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("closed" IN (0, 1))',
    ),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _countsPiecesMeta = const VerificationMeta(
    'countsPieces',
  );
  @override
  late final GeneratedColumn<bool> countsPieces = GeneratedColumn<bool>(
    'counts_pieces',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("counts_pieces" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    householdId,
    id,
    productId,
    placeId,
    itemCount,
    expiryDate,
    expiryMonthOnly,
    openedOn,
    openedShelfLifeDays,
    closed,
    createdAt,
    countsPieces,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'items';
  @override
  VerificationContext validateIntegrity(
    Insertable<ItemRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('household_id')) {
      context.handle(
        _householdIdMeta,
        householdId.isAcceptableOrUnknown(
          data['household_id']!,
          _householdIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_householdIdMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('product_id')) {
      context.handle(
        _productIdMeta,
        productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta),
      );
    } else if (isInserting) {
      context.missing(_productIdMeta);
    }
    if (data.containsKey('place_id')) {
      context.handle(
        _placeIdMeta,
        placeId.isAcceptableOrUnknown(data['place_id']!, _placeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_placeIdMeta);
    }
    if (data.containsKey('count')) {
      context.handle(
        _itemCountMeta,
        itemCount.isAcceptableOrUnknown(data['count']!, _itemCountMeta),
      );
    } else if (isInserting) {
      context.missing(_itemCountMeta);
    }
    if (data.containsKey('expiry_date')) {
      context.handle(
        _expiryDateMeta,
        expiryDate.isAcceptableOrUnknown(data['expiry_date']!, _expiryDateMeta),
      );
    }
    if (data.containsKey('expiry_month_only')) {
      context.handle(
        _expiryMonthOnlyMeta,
        expiryMonthOnly.isAcceptableOrUnknown(
          data['expiry_month_only']!,
          _expiryMonthOnlyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_expiryMonthOnlyMeta);
    }
    if (data.containsKey('opened_on')) {
      context.handle(
        _openedOnMeta,
        openedOn.isAcceptableOrUnknown(data['opened_on']!, _openedOnMeta),
      );
    }
    if (data.containsKey('opened_shelf_life_days')) {
      context.handle(
        _openedShelfLifeDaysMeta,
        openedShelfLifeDays.isAcceptableOrUnknown(
          data['opened_shelf_life_days']!,
          _openedShelfLifeDaysMeta,
        ),
      );
    }
    if (data.containsKey('closed')) {
      context.handle(
        _closedMeta,
        closed.isAcceptableOrUnknown(data['closed']!, _closedMeta),
      );
    } else if (isInserting) {
      context.missing(_closedMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('counts_pieces')) {
      context.handle(
        _countsPiecesMeta,
        countsPieces.isAcceptableOrUnknown(
          data['counts_pieces']!,
          _countsPiecesMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {householdId, id};
  @override
  ItemRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ItemRecord(
      householdId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}household_id'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      productId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_id'],
      )!,
      placeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}place_id'],
      )!,
      itemCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}count'],
      )!,
      expiryDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}expiry_date'],
      ),
      expiryMonthOnly: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}expiry_month_only'],
      )!,
      openedOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}opened_on'],
      ),
      openedShelfLifeDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}opened_shelf_life_days'],
      ),
      closed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}closed'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
      countsPieces: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}counts_pieces'],
      )!,
    );
  }

  @override
  $ItemsTable createAlias(String alias) {
    return $ItemsTable(attachedDatabase, alias);
  }
}

class ItemRecord extends DataClass implements Insertable<ItemRecord> {
  final String householdId;
  final String id;
  final String productId;
  final String placeId;
  final int itemCount;
  final String? expiryDate;
  final bool expiryMonthOnly;
  final String? openedOn;
  final int? openedShelfLifeDays;
  final bool closed;
  final String createdAt;
  final bool countsPieces;
  const ItemRecord({
    required this.householdId,
    required this.id,
    required this.productId,
    required this.placeId,
    required this.itemCount,
    this.expiryDate,
    required this.expiryMonthOnly,
    this.openedOn,
    this.openedShelfLifeDays,
    required this.closed,
    required this.createdAt,
    required this.countsPieces,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['household_id'] = Variable<String>(householdId);
    map['id'] = Variable<String>(id);
    map['product_id'] = Variable<String>(productId);
    map['place_id'] = Variable<String>(placeId);
    map['count'] = Variable<int>(itemCount);
    if (!nullToAbsent || expiryDate != null) {
      map['expiry_date'] = Variable<String>(expiryDate);
    }
    map['expiry_month_only'] = Variable<bool>(expiryMonthOnly);
    if (!nullToAbsent || openedOn != null) {
      map['opened_on'] = Variable<String>(openedOn);
    }
    if (!nullToAbsent || openedShelfLifeDays != null) {
      map['opened_shelf_life_days'] = Variable<int>(openedShelfLifeDays);
    }
    map['closed'] = Variable<bool>(closed);
    map['created_at'] = Variable<String>(createdAt);
    map['counts_pieces'] = Variable<bool>(countsPieces);
    return map;
  }

  ItemsCompanion toCompanion(bool nullToAbsent) {
    return ItemsCompanion(
      householdId: Value(householdId),
      id: Value(id),
      productId: Value(productId),
      placeId: Value(placeId),
      itemCount: Value(itemCount),
      expiryDate: expiryDate == null && nullToAbsent
          ? const Value.absent()
          : Value(expiryDate),
      expiryMonthOnly: Value(expiryMonthOnly),
      openedOn: openedOn == null && nullToAbsent
          ? const Value.absent()
          : Value(openedOn),
      openedShelfLifeDays: openedShelfLifeDays == null && nullToAbsent
          ? const Value.absent()
          : Value(openedShelfLifeDays),
      closed: Value(closed),
      createdAt: Value(createdAt),
      countsPieces: Value(countsPieces),
    );
  }

  factory ItemRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ItemRecord(
      householdId: serializer.fromJson<String>(json['householdId']),
      id: serializer.fromJson<String>(json['id']),
      productId: serializer.fromJson<String>(json['productId']),
      placeId: serializer.fromJson<String>(json['placeId']),
      itemCount: serializer.fromJson<int>(json['itemCount']),
      expiryDate: serializer.fromJson<String?>(json['expiryDate']),
      expiryMonthOnly: serializer.fromJson<bool>(json['expiryMonthOnly']),
      openedOn: serializer.fromJson<String?>(json['openedOn']),
      openedShelfLifeDays: serializer.fromJson<int?>(
        json['openedShelfLifeDays'],
      ),
      closed: serializer.fromJson<bool>(json['closed']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      countsPieces: serializer.fromJson<bool>(json['countsPieces']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'householdId': serializer.toJson<String>(householdId),
      'id': serializer.toJson<String>(id),
      'productId': serializer.toJson<String>(productId),
      'placeId': serializer.toJson<String>(placeId),
      'itemCount': serializer.toJson<int>(itemCount),
      'expiryDate': serializer.toJson<String?>(expiryDate),
      'expiryMonthOnly': serializer.toJson<bool>(expiryMonthOnly),
      'openedOn': serializer.toJson<String?>(openedOn),
      'openedShelfLifeDays': serializer.toJson<int?>(openedShelfLifeDays),
      'closed': serializer.toJson<bool>(closed),
      'createdAt': serializer.toJson<String>(createdAt),
      'countsPieces': serializer.toJson<bool>(countsPieces),
    };
  }

  ItemRecord copyWith({
    String? householdId,
    String? id,
    String? productId,
    String? placeId,
    int? itemCount,
    Value<String?> expiryDate = const Value.absent(),
    bool? expiryMonthOnly,
    Value<String?> openedOn = const Value.absent(),
    Value<int?> openedShelfLifeDays = const Value.absent(),
    bool? closed,
    String? createdAt,
    bool? countsPieces,
  }) => ItemRecord(
    householdId: householdId ?? this.householdId,
    id: id ?? this.id,
    productId: productId ?? this.productId,
    placeId: placeId ?? this.placeId,
    itemCount: itemCount ?? this.itemCount,
    expiryDate: expiryDate.present ? expiryDate.value : this.expiryDate,
    expiryMonthOnly: expiryMonthOnly ?? this.expiryMonthOnly,
    openedOn: openedOn.present ? openedOn.value : this.openedOn,
    openedShelfLifeDays: openedShelfLifeDays.present
        ? openedShelfLifeDays.value
        : this.openedShelfLifeDays,
    closed: closed ?? this.closed,
    createdAt: createdAt ?? this.createdAt,
    countsPieces: countsPieces ?? this.countsPieces,
  );
  ItemRecord copyWithCompanion(ItemsCompanion data) {
    return ItemRecord(
      householdId: data.householdId.present
          ? data.householdId.value
          : this.householdId,
      id: data.id.present ? data.id.value : this.id,
      productId: data.productId.present ? data.productId.value : this.productId,
      placeId: data.placeId.present ? data.placeId.value : this.placeId,
      itemCount: data.itemCount.present ? data.itemCount.value : this.itemCount,
      expiryDate: data.expiryDate.present
          ? data.expiryDate.value
          : this.expiryDate,
      expiryMonthOnly: data.expiryMonthOnly.present
          ? data.expiryMonthOnly.value
          : this.expiryMonthOnly,
      openedOn: data.openedOn.present ? data.openedOn.value : this.openedOn,
      openedShelfLifeDays: data.openedShelfLifeDays.present
          ? data.openedShelfLifeDays.value
          : this.openedShelfLifeDays,
      closed: data.closed.present ? data.closed.value : this.closed,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      countsPieces: data.countsPieces.present
          ? data.countsPieces.value
          : this.countsPieces,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ItemRecord(')
          ..write('householdId: $householdId, ')
          ..write('id: $id, ')
          ..write('productId: $productId, ')
          ..write('placeId: $placeId, ')
          ..write('itemCount: $itemCount, ')
          ..write('expiryDate: $expiryDate, ')
          ..write('expiryMonthOnly: $expiryMonthOnly, ')
          ..write('openedOn: $openedOn, ')
          ..write('openedShelfLifeDays: $openedShelfLifeDays, ')
          ..write('closed: $closed, ')
          ..write('createdAt: $createdAt, ')
          ..write('countsPieces: $countsPieces')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    householdId,
    id,
    productId,
    placeId,
    itemCount,
    expiryDate,
    expiryMonthOnly,
    openedOn,
    openedShelfLifeDays,
    closed,
    createdAt,
    countsPieces,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ItemRecord &&
          other.householdId == this.householdId &&
          other.id == this.id &&
          other.productId == this.productId &&
          other.placeId == this.placeId &&
          other.itemCount == this.itemCount &&
          other.expiryDate == this.expiryDate &&
          other.expiryMonthOnly == this.expiryMonthOnly &&
          other.openedOn == this.openedOn &&
          other.openedShelfLifeDays == this.openedShelfLifeDays &&
          other.closed == this.closed &&
          other.createdAt == this.createdAt &&
          other.countsPieces == this.countsPieces);
}

class ItemsCompanion extends UpdateCompanion<ItemRecord> {
  final Value<String> householdId;
  final Value<String> id;
  final Value<String> productId;
  final Value<String> placeId;
  final Value<int> itemCount;
  final Value<String?> expiryDate;
  final Value<bool> expiryMonthOnly;
  final Value<String?> openedOn;
  final Value<int?> openedShelfLifeDays;
  final Value<bool> closed;
  final Value<String> createdAt;
  final Value<bool> countsPieces;
  final Value<int> rowid;
  const ItemsCompanion({
    this.householdId = const Value.absent(),
    this.id = const Value.absent(),
    this.productId = const Value.absent(),
    this.placeId = const Value.absent(),
    this.itemCount = const Value.absent(),
    this.expiryDate = const Value.absent(),
    this.expiryMonthOnly = const Value.absent(),
    this.openedOn = const Value.absent(),
    this.openedShelfLifeDays = const Value.absent(),
    this.closed = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.countsPieces = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ItemsCompanion.insert({
    required String householdId,
    required String id,
    required String productId,
    required String placeId,
    required int itemCount,
    this.expiryDate = const Value.absent(),
    required bool expiryMonthOnly,
    this.openedOn = const Value.absent(),
    this.openedShelfLifeDays = const Value.absent(),
    required bool closed,
    required String createdAt,
    this.countsPieces = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : householdId = Value(householdId),
       id = Value(id),
       productId = Value(productId),
       placeId = Value(placeId),
       itemCount = Value(itemCount),
       expiryMonthOnly = Value(expiryMonthOnly),
       closed = Value(closed),
       createdAt = Value(createdAt);
  static Insertable<ItemRecord> custom({
    Expression<String>? householdId,
    Expression<String>? id,
    Expression<String>? productId,
    Expression<String>? placeId,
    Expression<int>? itemCount,
    Expression<String>? expiryDate,
    Expression<bool>? expiryMonthOnly,
    Expression<String>? openedOn,
    Expression<int>? openedShelfLifeDays,
    Expression<bool>? closed,
    Expression<String>? createdAt,
    Expression<bool>? countsPieces,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (householdId != null) 'household_id': householdId,
      if (id != null) 'id': id,
      if (productId != null) 'product_id': productId,
      if (placeId != null) 'place_id': placeId,
      if (itemCount != null) 'count': itemCount,
      if (expiryDate != null) 'expiry_date': expiryDate,
      if (expiryMonthOnly != null) 'expiry_month_only': expiryMonthOnly,
      if (openedOn != null) 'opened_on': openedOn,
      if (openedShelfLifeDays != null)
        'opened_shelf_life_days': openedShelfLifeDays,
      if (closed != null) 'closed': closed,
      if (createdAt != null) 'created_at': createdAt,
      if (countsPieces != null) 'counts_pieces': countsPieces,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ItemsCompanion copyWith({
    Value<String>? householdId,
    Value<String>? id,
    Value<String>? productId,
    Value<String>? placeId,
    Value<int>? itemCount,
    Value<String?>? expiryDate,
    Value<bool>? expiryMonthOnly,
    Value<String?>? openedOn,
    Value<int?>? openedShelfLifeDays,
    Value<bool>? closed,
    Value<String>? createdAt,
    Value<bool>? countsPieces,
    Value<int>? rowid,
  }) {
    return ItemsCompanion(
      householdId: householdId ?? this.householdId,
      id: id ?? this.id,
      productId: productId ?? this.productId,
      placeId: placeId ?? this.placeId,
      itemCount: itemCount ?? this.itemCount,
      expiryDate: expiryDate ?? this.expiryDate,
      expiryMonthOnly: expiryMonthOnly ?? this.expiryMonthOnly,
      openedOn: openedOn ?? this.openedOn,
      openedShelfLifeDays: openedShelfLifeDays ?? this.openedShelfLifeDays,
      closed: closed ?? this.closed,
      createdAt: createdAt ?? this.createdAt,
      countsPieces: countsPieces ?? this.countsPieces,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (householdId.present) {
      map['household_id'] = Variable<String>(householdId.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (productId.present) {
      map['product_id'] = Variable<String>(productId.value);
    }
    if (placeId.present) {
      map['place_id'] = Variable<String>(placeId.value);
    }
    if (itemCount.present) {
      map['count'] = Variable<int>(itemCount.value);
    }
    if (expiryDate.present) {
      map['expiry_date'] = Variable<String>(expiryDate.value);
    }
    if (expiryMonthOnly.present) {
      map['expiry_month_only'] = Variable<bool>(expiryMonthOnly.value);
    }
    if (openedOn.present) {
      map['opened_on'] = Variable<String>(openedOn.value);
    }
    if (openedShelfLifeDays.present) {
      map['opened_shelf_life_days'] = Variable<int>(openedShelfLifeDays.value);
    }
    if (closed.present) {
      map['closed'] = Variable<bool>(closed.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (countsPieces.present) {
      map['counts_pieces'] = Variable<bool>(countsPieces.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ItemsCompanion(')
          ..write('householdId: $householdId, ')
          ..write('id: $id, ')
          ..write('productId: $productId, ')
          ..write('placeId: $placeId, ')
          ..write('itemCount: $itemCount, ')
          ..write('expiryDate: $expiryDate, ')
          ..write('expiryMonthOnly: $expiryMonthOnly, ')
          ..write('openedOn: $openedOn, ')
          ..write('openedShelfLifeDays: $openedShelfLifeDays, ')
          ..write('closed: $closed, ')
          ..write('createdAt: $createdAt, ')
          ..write('countsPieces: $countsPieces, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PendingOperationsTable extends PendingOperations
    with TableInfo<$PendingOperationsTable, PendingOperationRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PendingOperationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
    'seq',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _householdIdMeta = const VerificationMeta(
    'householdId',
  );
  @override
  late final GeneratedColumn<String> householdId = GeneratedColumn<String>(
    'household_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _occurredAtMeta = const VerificationMeta(
    'occurredAt',
  );
  @override
  late final GeneratedColumn<String> occurredAt = GeneratedColumn<String>(
    'occurred_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dataJsonMeta = const VerificationMeta(
    'dataJson',
  );
  @override
  late final GeneratedColumn<String> dataJson = GeneratedColumn<String>(
    'data_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    seq,
    id,
    householdId,
    type,
    occurredAt,
    dataJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pending_operations';
  @override
  VerificationContext validateIntegrity(
    Insertable<PendingOperationRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('seq')) {
      context.handle(
        _seqMeta,
        seq.isAcceptableOrUnknown(data['seq']!, _seqMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('household_id')) {
      context.handle(
        _householdIdMeta,
        householdId.isAcceptableOrUnknown(
          data['household_id']!,
          _householdIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_householdIdMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('occurred_at')) {
      context.handle(
        _occurredAtMeta,
        occurredAt.isAcceptableOrUnknown(data['occurred_at']!, _occurredAtMeta),
      );
    } else if (isInserting) {
      context.missing(_occurredAtMeta);
    }
    if (data.containsKey('data_json')) {
      context.handle(
        _dataJsonMeta,
        dataJson.isAcceptableOrUnknown(data['data_json']!, _dataJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_dataJsonMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {seq};
  @override
  PendingOperationRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PendingOperationRecord(
      seq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seq'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      householdId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}household_id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      occurredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}occurred_at'],
      )!,
      dataJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}data_json'],
      )!,
    );
  }

  @override
  $PendingOperationsTable createAlias(String alias) {
    return $PendingOperationsTable(attachedDatabase, alias);
  }
}

class PendingOperationRecord extends DataClass
    implements Insertable<PendingOperationRecord> {
  final int seq;
  final String id;
  final String householdId;
  final String type;
  final String occurredAt;

  /// `data` of the operation, as JSON.
  final String dataJson;
  const PendingOperationRecord({
    required this.seq,
    required this.id,
    required this.householdId,
    required this.type,
    required this.occurredAt,
    required this.dataJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['seq'] = Variable<int>(seq);
    map['id'] = Variable<String>(id);
    map['household_id'] = Variable<String>(householdId);
    map['type'] = Variable<String>(type);
    map['occurred_at'] = Variable<String>(occurredAt);
    map['data_json'] = Variable<String>(dataJson);
    return map;
  }

  PendingOperationsCompanion toCompanion(bool nullToAbsent) {
    return PendingOperationsCompanion(
      seq: Value(seq),
      id: Value(id),
      householdId: Value(householdId),
      type: Value(type),
      occurredAt: Value(occurredAt),
      dataJson: Value(dataJson),
    );
  }

  factory PendingOperationRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PendingOperationRecord(
      seq: serializer.fromJson<int>(json['seq']),
      id: serializer.fromJson<String>(json['id']),
      householdId: serializer.fromJson<String>(json['householdId']),
      type: serializer.fromJson<String>(json['type']),
      occurredAt: serializer.fromJson<String>(json['occurredAt']),
      dataJson: serializer.fromJson<String>(json['dataJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'seq': serializer.toJson<int>(seq),
      'id': serializer.toJson<String>(id),
      'householdId': serializer.toJson<String>(householdId),
      'type': serializer.toJson<String>(type),
      'occurredAt': serializer.toJson<String>(occurredAt),
      'dataJson': serializer.toJson<String>(dataJson),
    };
  }

  PendingOperationRecord copyWith({
    int? seq,
    String? id,
    String? householdId,
    String? type,
    String? occurredAt,
    String? dataJson,
  }) => PendingOperationRecord(
    seq: seq ?? this.seq,
    id: id ?? this.id,
    householdId: householdId ?? this.householdId,
    type: type ?? this.type,
    occurredAt: occurredAt ?? this.occurredAt,
    dataJson: dataJson ?? this.dataJson,
  );
  PendingOperationRecord copyWithCompanion(PendingOperationsCompanion data) {
    return PendingOperationRecord(
      seq: data.seq.present ? data.seq.value : this.seq,
      id: data.id.present ? data.id.value : this.id,
      householdId: data.householdId.present
          ? data.householdId.value
          : this.householdId,
      type: data.type.present ? data.type.value : this.type,
      occurredAt: data.occurredAt.present
          ? data.occurredAt.value
          : this.occurredAt,
      dataJson: data.dataJson.present ? data.dataJson.value : this.dataJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PendingOperationRecord(')
          ..write('seq: $seq, ')
          ..write('id: $id, ')
          ..write('householdId: $householdId, ')
          ..write('type: $type, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('dataJson: $dataJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(seq, id, householdId, type, occurredAt, dataJson);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PendingOperationRecord &&
          other.seq == this.seq &&
          other.id == this.id &&
          other.householdId == this.householdId &&
          other.type == this.type &&
          other.occurredAt == this.occurredAt &&
          other.dataJson == this.dataJson);
}

class PendingOperationsCompanion
    extends UpdateCompanion<PendingOperationRecord> {
  final Value<int> seq;
  final Value<String> id;
  final Value<String> householdId;
  final Value<String> type;
  final Value<String> occurredAt;
  final Value<String> dataJson;
  const PendingOperationsCompanion({
    this.seq = const Value.absent(),
    this.id = const Value.absent(),
    this.householdId = const Value.absent(),
    this.type = const Value.absent(),
    this.occurredAt = const Value.absent(),
    this.dataJson = const Value.absent(),
  });
  PendingOperationsCompanion.insert({
    this.seq = const Value.absent(),
    required String id,
    required String householdId,
    required String type,
    required String occurredAt,
    required String dataJson,
  }) : id = Value(id),
       householdId = Value(householdId),
       type = Value(type),
       occurredAt = Value(occurredAt),
       dataJson = Value(dataJson);
  static Insertable<PendingOperationRecord> custom({
    Expression<int>? seq,
    Expression<String>? id,
    Expression<String>? householdId,
    Expression<String>? type,
    Expression<String>? occurredAt,
    Expression<String>? dataJson,
  }) {
    return RawValuesInsertable({
      if (seq != null) 'seq': seq,
      if (id != null) 'id': id,
      if (householdId != null) 'household_id': householdId,
      if (type != null) 'type': type,
      if (occurredAt != null) 'occurred_at': occurredAt,
      if (dataJson != null) 'data_json': dataJson,
    });
  }

  PendingOperationsCompanion copyWith({
    Value<int>? seq,
    Value<String>? id,
    Value<String>? householdId,
    Value<String>? type,
    Value<String>? occurredAt,
    Value<String>? dataJson,
  }) {
    return PendingOperationsCompanion(
      seq: seq ?? this.seq,
      id: id ?? this.id,
      householdId: householdId ?? this.householdId,
      type: type ?? this.type,
      occurredAt: occurredAt ?? this.occurredAt,
      dataJson: dataJson ?? this.dataJson,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (householdId.present) {
      map['household_id'] = Variable<String>(householdId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (occurredAt.present) {
      map['occurred_at'] = Variable<String>(occurredAt.value);
    }
    if (dataJson.present) {
      map['data_json'] = Variable<String>(dataJson.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PendingOperationsCompanion(')
          ..write('seq: $seq, ')
          ..write('id: $id, ')
          ..write('householdId: $householdId, ')
          ..write('type: $type, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('dataJson: $dataJson')
          ..write(')'))
        .toString();
  }
}

class $PreferencesTable extends Preferences
    with TableInfo<$PreferencesTable, PreferenceRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PreferencesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'preferences';
  @override
  VerificationContext validateIntegrity(
    Insertable<PreferenceRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  PreferenceRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PreferenceRecord(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $PreferencesTable createAlias(String alias) {
    return $PreferencesTable(attachedDatabase, alias);
  }
}

class PreferenceRecord extends DataClass
    implements Insertable<PreferenceRecord> {
  final String key;
  final String value;
  const PreferenceRecord({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  PreferencesCompanion toCompanion(bool nullToAbsent) {
    return PreferencesCompanion(key: Value(key), value: Value(value));
  }

  factory PreferenceRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PreferenceRecord(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  PreferenceRecord copyWith({String? key, String? value}) =>
      PreferenceRecord(key: key ?? this.key, value: value ?? this.value);
  PreferenceRecord copyWithCompanion(PreferencesCompanion data) {
    return PreferenceRecord(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PreferenceRecord(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PreferenceRecord &&
          other.key == this.key &&
          other.value == this.value);
}

class PreferencesCompanion extends UpdateCompanion<PreferenceRecord> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const PreferencesCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PreferencesCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<PreferenceRecord> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PreferencesCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return PreferencesCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PreferencesCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $AccountTable account = $AccountTable(this);
  late final $HouseholdsTable households = $HouseholdsTable(this);
  late final $PlacesTable places = $PlacesTable(this);
  late final $ProductsTable products = $ProductsTable(this);
  late final $ProductAliasesTable productAliases = $ProductAliasesTable(this);
  late final $ItemsTable items = $ItemsTable(this);
  late final $PendingOperationsTable pendingOperations =
      $PendingOperationsTable(this);
  late final $PreferencesTable preferences = $PreferencesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    account,
    households,
    places,
    products,
    productAliases,
    items,
    pendingOperations,
    preferences,
  ];
}

typedef $$AccountTableCreateCompanionBuilder =
    AccountCompanion Function({
      Value<int> userId,
      Value<String?> name,
      Value<String?> email,
      Value<String?> settingsJson,
    });
typedef $$AccountTableUpdateCompanionBuilder =
    AccountCompanion Function({
      Value<int> userId,
      Value<String?> name,
      Value<String?> email,
      Value<String?> settingsJson,
    });

class $$AccountTableFilterComposer
    extends Composer<_$AppDatabase, $AccountTable> {
  $$AccountTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get settingsJson => $composableBuilder(
    column: $table.settingsJson,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AccountTableOrderingComposer
    extends Composer<_$AppDatabase, $AccountTable> {
  $$AccountTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get settingsJson => $composableBuilder(
    column: $table.settingsJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AccountTableAnnotationComposer
    extends Composer<_$AppDatabase, $AccountTable> {
  $$AccountTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<String> get settingsJson => $composableBuilder(
    column: $table.settingsJson,
    builder: (column) => column,
  );
}

class $$AccountTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AccountTable,
          AccountRecord,
          $$AccountTableFilterComposer,
          $$AccountTableOrderingComposer,
          $$AccountTableAnnotationComposer,
          $$AccountTableCreateCompanionBuilder,
          $$AccountTableUpdateCompanionBuilder,
          (
            AccountRecord,
            BaseReferences<_$AppDatabase, $AccountTable, AccountRecord>,
          ),
          AccountRecord,
          PrefetchHooks Function()
        > {
  $$AccountTableTableManager(_$AppDatabase db, $AccountTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AccountTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AccountTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AccountTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> userId = const Value.absent(),
                Value<String?> name = const Value.absent(),
                Value<String?> email = const Value.absent(),
                Value<String?> settingsJson = const Value.absent(),
              }) => AccountCompanion(
                userId: userId,
                name: name,
                email: email,
                settingsJson: settingsJson,
              ),
          createCompanionCallback:
              ({
                Value<int> userId = const Value.absent(),
                Value<String?> name = const Value.absent(),
                Value<String?> email = const Value.absent(),
                Value<String?> settingsJson = const Value.absent(),
              }) => AccountCompanion.insert(
                userId: userId,
                name: name,
                email: email,
                settingsJson: settingsJson,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AccountTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AccountTable,
      AccountRecord,
      $$AccountTableFilterComposer,
      $$AccountTableOrderingComposer,
      $$AccountTableAnnotationComposer,
      $$AccountTableCreateCompanionBuilder,
      $$AccountTableUpdateCompanionBuilder,
      (
        AccountRecord,
        BaseReferences<_$AppDatabase, $AccountTable, AccountRecord>,
      ),
      AccountRecord,
      PrefetchHooks Function()
    >;
typedef $$HouseholdsTableCreateCompanionBuilder =
    HouseholdsCompanion Function({
      required String id,
      required String name,
      required String role,
      required bool notificationsMuted,
      required int memberCount,
      Value<int?> cursor,
      Value<String?> lastSyncedAt,
      Value<int> rowid,
    });
typedef $$HouseholdsTableUpdateCompanionBuilder =
    HouseholdsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> role,
      Value<bool> notificationsMuted,
      Value<int> memberCount,
      Value<int?> cursor,
      Value<String?> lastSyncedAt,
      Value<int> rowid,
    });

class $$HouseholdsTableFilterComposer
    extends Composer<_$AppDatabase, $HouseholdsTable> {
  $$HouseholdsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get notificationsMuted => $composableBuilder(
    column: $table.notificationsMuted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get memberCount => $composableBuilder(
    column: $table.memberCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cursor => $composableBuilder(
    column: $table.cursor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastSyncedAt => $composableBuilder(
    column: $table.lastSyncedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$HouseholdsTableOrderingComposer
    extends Composer<_$AppDatabase, $HouseholdsTable> {
  $$HouseholdsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get notificationsMuted => $composableBuilder(
    column: $table.notificationsMuted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get memberCount => $composableBuilder(
    column: $table.memberCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cursor => $composableBuilder(
    column: $table.cursor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastSyncedAt => $composableBuilder(
    column: $table.lastSyncedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HouseholdsTableAnnotationComposer
    extends Composer<_$AppDatabase, $HouseholdsTable> {
  $$HouseholdsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<bool> get notificationsMuted => $composableBuilder(
    column: $table.notificationsMuted,
    builder: (column) => column,
  );

  GeneratedColumn<int> get memberCount => $composableBuilder(
    column: $table.memberCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get cursor =>
      $composableBuilder(column: $table.cursor, builder: (column) => column);

  GeneratedColumn<String> get lastSyncedAt => $composableBuilder(
    column: $table.lastSyncedAt,
    builder: (column) => column,
  );
}

class $$HouseholdsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HouseholdsTable,
          HouseholdRecord,
          $$HouseholdsTableFilterComposer,
          $$HouseholdsTableOrderingComposer,
          $$HouseholdsTableAnnotationComposer,
          $$HouseholdsTableCreateCompanionBuilder,
          $$HouseholdsTableUpdateCompanionBuilder,
          (
            HouseholdRecord,
            BaseReferences<_$AppDatabase, $HouseholdsTable, HouseholdRecord>,
          ),
          HouseholdRecord,
          PrefetchHooks Function()
        > {
  $$HouseholdsTableTableManager(_$AppDatabase db, $HouseholdsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HouseholdsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HouseholdsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HouseholdsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<bool> notificationsMuted = const Value.absent(),
                Value<int> memberCount = const Value.absent(),
                Value<int?> cursor = const Value.absent(),
                Value<String?> lastSyncedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HouseholdsCompanion(
                id: id,
                name: name,
                role: role,
                notificationsMuted: notificationsMuted,
                memberCount: memberCount,
                cursor: cursor,
                lastSyncedAt: lastSyncedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String role,
                required bool notificationsMuted,
                required int memberCount,
                Value<int?> cursor = const Value.absent(),
                Value<String?> lastSyncedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HouseholdsCompanion.insert(
                id: id,
                name: name,
                role: role,
                notificationsMuted: notificationsMuted,
                memberCount: memberCount,
                cursor: cursor,
                lastSyncedAt: lastSyncedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HouseholdsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HouseholdsTable,
      HouseholdRecord,
      $$HouseholdsTableFilterComposer,
      $$HouseholdsTableOrderingComposer,
      $$HouseholdsTableAnnotationComposer,
      $$HouseholdsTableCreateCompanionBuilder,
      $$HouseholdsTableUpdateCompanionBuilder,
      (
        HouseholdRecord,
        BaseReferences<_$AppDatabase, $HouseholdsTable, HouseholdRecord>,
      ),
      HouseholdRecord,
      PrefetchHooks Function()
    >;
typedef $$PlacesTableCreateCompanionBuilder =
    PlacesCompanion Function({
      required String householdId,
      required String id,
      required String name,
      required String type,
      required int position,
      Value<bool> deleted,
      Value<int> rowid,
    });
typedef $$PlacesTableUpdateCompanionBuilder =
    PlacesCompanion Function({
      Value<String> householdId,
      Value<String> id,
      Value<String> name,
      Value<String> type,
      Value<int> position,
      Value<bool> deleted,
      Value<int> rowid,
    });

class $$PlacesTableFilterComposer
    extends Composer<_$AppDatabase, $PlacesTable> {
  $$PlacesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get householdId => $composableBuilder(
    column: $table.householdId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PlacesTableOrderingComposer
    extends Composer<_$AppDatabase, $PlacesTable> {
  $$PlacesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get householdId => $composableBuilder(
    column: $table.householdId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PlacesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlacesTable> {
  $$PlacesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get householdId => $composableBuilder(
    column: $table.householdId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);
}

class $$PlacesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlacesTable,
          PlaceRecord,
          $$PlacesTableFilterComposer,
          $$PlacesTableOrderingComposer,
          $$PlacesTableAnnotationComposer,
          $$PlacesTableCreateCompanionBuilder,
          $$PlacesTableUpdateCompanionBuilder,
          (
            PlaceRecord,
            BaseReferences<_$AppDatabase, $PlacesTable, PlaceRecord>,
          ),
          PlaceRecord,
          PrefetchHooks Function()
        > {
  $$PlacesTableTableManager(_$AppDatabase db, $PlacesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlacesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlacesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlacesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> householdId = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlacesCompanion(
                householdId: householdId,
                id: id,
                name: name,
                type: type,
                position: position,
                deleted: deleted,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String householdId,
                required String id,
                required String name,
                required String type,
                required int position,
                Value<bool> deleted = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlacesCompanion.insert(
                householdId: householdId,
                id: id,
                name: name,
                type: type,
                position: position,
                deleted: deleted,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PlacesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlacesTable,
      PlaceRecord,
      $$PlacesTableFilterComposer,
      $$PlacesTableOrderingComposer,
      $$PlacesTableAnnotationComposer,
      $$PlacesTableCreateCompanionBuilder,
      $$PlacesTableUpdateCompanionBuilder,
      (PlaceRecord, BaseReferences<_$AppDatabase, $PlacesTable, PlaceRecord>),
      PlaceRecord,
      PrefetchHooks Function()
    >;
typedef $$ProductsTableCreateCompanionBuilder =
    ProductsCompanion Function({
      required String householdId,
      required String id,
      Value<String?> barcode,
      Value<String?> name,
      Value<String?> brand,
      Value<String?> packageDescription,
      Value<String?> shape,
      required String resolvedShape,
      Value<int?> typicalShelfLifeDays,
      Value<int?> openedShelfLifeDays,
      Value<int?> unitsPerPackage,
      Value<int> rowid,
    });
typedef $$ProductsTableUpdateCompanionBuilder =
    ProductsCompanion Function({
      Value<String> householdId,
      Value<String> id,
      Value<String?> barcode,
      Value<String?> name,
      Value<String?> brand,
      Value<String?> packageDescription,
      Value<String?> shape,
      Value<String> resolvedShape,
      Value<int?> typicalShelfLifeDays,
      Value<int?> openedShelfLifeDays,
      Value<int?> unitsPerPackage,
      Value<int> rowid,
    });

class $$ProductsTableFilterComposer
    extends Composer<_$AppDatabase, $ProductsTable> {
  $$ProductsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get householdId => $composableBuilder(
    column: $table.householdId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get barcode => $composableBuilder(
    column: $table.barcode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get brand => $composableBuilder(
    column: $table.brand,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get packageDescription => $composableBuilder(
    column: $table.packageDescription,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get shape => $composableBuilder(
    column: $table.shape,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get resolvedShape => $composableBuilder(
    column: $table.resolvedShape,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get typicalShelfLifeDays => $composableBuilder(
    column: $table.typicalShelfLifeDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get openedShelfLifeDays => $composableBuilder(
    column: $table.openedShelfLifeDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get unitsPerPackage => $composableBuilder(
    column: $table.unitsPerPackage,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProductsTableOrderingComposer
    extends Composer<_$AppDatabase, $ProductsTable> {
  $$ProductsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get householdId => $composableBuilder(
    column: $table.householdId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get barcode => $composableBuilder(
    column: $table.barcode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get brand => $composableBuilder(
    column: $table.brand,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get packageDescription => $composableBuilder(
    column: $table.packageDescription,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shape => $composableBuilder(
    column: $table.shape,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get resolvedShape => $composableBuilder(
    column: $table.resolvedShape,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get typicalShelfLifeDays => $composableBuilder(
    column: $table.typicalShelfLifeDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get openedShelfLifeDays => $composableBuilder(
    column: $table.openedShelfLifeDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get unitsPerPackage => $composableBuilder(
    column: $table.unitsPerPackage,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProductsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProductsTable> {
  $$ProductsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get householdId => $composableBuilder(
    column: $table.householdId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get barcode =>
      $composableBuilder(column: $table.barcode, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get brand =>
      $composableBuilder(column: $table.brand, builder: (column) => column);

  GeneratedColumn<String> get packageDescription => $composableBuilder(
    column: $table.packageDescription,
    builder: (column) => column,
  );

  GeneratedColumn<String> get shape =>
      $composableBuilder(column: $table.shape, builder: (column) => column);

  GeneratedColumn<String> get resolvedShape => $composableBuilder(
    column: $table.resolvedShape,
    builder: (column) => column,
  );

  GeneratedColumn<int> get typicalShelfLifeDays => $composableBuilder(
    column: $table.typicalShelfLifeDays,
    builder: (column) => column,
  );

  GeneratedColumn<int> get openedShelfLifeDays => $composableBuilder(
    column: $table.openedShelfLifeDays,
    builder: (column) => column,
  );

  GeneratedColumn<int> get unitsPerPackage => $composableBuilder(
    column: $table.unitsPerPackage,
    builder: (column) => column,
  );
}

class $$ProductsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProductsTable,
          ProductRecord,
          $$ProductsTableFilterComposer,
          $$ProductsTableOrderingComposer,
          $$ProductsTableAnnotationComposer,
          $$ProductsTableCreateCompanionBuilder,
          $$ProductsTableUpdateCompanionBuilder,
          (
            ProductRecord,
            BaseReferences<_$AppDatabase, $ProductsTable, ProductRecord>,
          ),
          ProductRecord,
          PrefetchHooks Function()
        > {
  $$ProductsTableTableManager(_$AppDatabase db, $ProductsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProductsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProductsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProductsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> householdId = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String?> barcode = const Value.absent(),
                Value<String?> name = const Value.absent(),
                Value<String?> brand = const Value.absent(),
                Value<String?> packageDescription = const Value.absent(),
                Value<String?> shape = const Value.absent(),
                Value<String> resolvedShape = const Value.absent(),
                Value<int?> typicalShelfLifeDays = const Value.absent(),
                Value<int?> openedShelfLifeDays = const Value.absent(),
                Value<int?> unitsPerPackage = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProductsCompanion(
                householdId: householdId,
                id: id,
                barcode: barcode,
                name: name,
                brand: brand,
                packageDescription: packageDescription,
                shape: shape,
                resolvedShape: resolvedShape,
                typicalShelfLifeDays: typicalShelfLifeDays,
                openedShelfLifeDays: openedShelfLifeDays,
                unitsPerPackage: unitsPerPackage,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String householdId,
                required String id,
                Value<String?> barcode = const Value.absent(),
                Value<String?> name = const Value.absent(),
                Value<String?> brand = const Value.absent(),
                Value<String?> packageDescription = const Value.absent(),
                Value<String?> shape = const Value.absent(),
                required String resolvedShape,
                Value<int?> typicalShelfLifeDays = const Value.absent(),
                Value<int?> openedShelfLifeDays = const Value.absent(),
                Value<int?> unitsPerPackage = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProductsCompanion.insert(
                householdId: householdId,
                id: id,
                barcode: barcode,
                name: name,
                brand: brand,
                packageDescription: packageDescription,
                shape: shape,
                resolvedShape: resolvedShape,
                typicalShelfLifeDays: typicalShelfLifeDays,
                openedShelfLifeDays: openedShelfLifeDays,
                unitsPerPackage: unitsPerPackage,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ProductsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProductsTable,
      ProductRecord,
      $$ProductsTableFilterComposer,
      $$ProductsTableOrderingComposer,
      $$ProductsTableAnnotationComposer,
      $$ProductsTableCreateCompanionBuilder,
      $$ProductsTableUpdateCompanionBuilder,
      (
        ProductRecord,
        BaseReferences<_$AppDatabase, $ProductsTable, ProductRecord>,
      ),
      ProductRecord,
      PrefetchHooks Function()
    >;
typedef $$ProductAliasesTableCreateCompanionBuilder =
    ProductAliasesCompanion Function({
      required String householdId,
      required String oldProductId,
      required String productId,
      Value<int> rowid,
    });
typedef $$ProductAliasesTableUpdateCompanionBuilder =
    ProductAliasesCompanion Function({
      Value<String> householdId,
      Value<String> oldProductId,
      Value<String> productId,
      Value<int> rowid,
    });

class $$ProductAliasesTableFilterComposer
    extends Composer<_$AppDatabase, $ProductAliasesTable> {
  $$ProductAliasesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get householdId => $composableBuilder(
    column: $table.householdId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get oldProductId => $composableBuilder(
    column: $table.oldProductId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProductAliasesTableOrderingComposer
    extends Composer<_$AppDatabase, $ProductAliasesTable> {
  $$ProductAliasesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get householdId => $composableBuilder(
    column: $table.householdId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get oldProductId => $composableBuilder(
    column: $table.oldProductId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProductAliasesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProductAliasesTable> {
  $$ProductAliasesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get householdId => $composableBuilder(
    column: $table.householdId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get oldProductId => $composableBuilder(
    column: $table.oldProductId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get productId =>
      $composableBuilder(column: $table.productId, builder: (column) => column);
}

class $$ProductAliasesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProductAliasesTable,
          ProductAliasRecord,
          $$ProductAliasesTableFilterComposer,
          $$ProductAliasesTableOrderingComposer,
          $$ProductAliasesTableAnnotationComposer,
          $$ProductAliasesTableCreateCompanionBuilder,
          $$ProductAliasesTableUpdateCompanionBuilder,
          (
            ProductAliasRecord,
            BaseReferences<
              _$AppDatabase,
              $ProductAliasesTable,
              ProductAliasRecord
            >,
          ),
          ProductAliasRecord,
          PrefetchHooks Function()
        > {
  $$ProductAliasesTableTableManager(
    _$AppDatabase db,
    $ProductAliasesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProductAliasesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProductAliasesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProductAliasesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> householdId = const Value.absent(),
                Value<String> oldProductId = const Value.absent(),
                Value<String> productId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProductAliasesCompanion(
                householdId: householdId,
                oldProductId: oldProductId,
                productId: productId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String householdId,
                required String oldProductId,
                required String productId,
                Value<int> rowid = const Value.absent(),
              }) => ProductAliasesCompanion.insert(
                householdId: householdId,
                oldProductId: oldProductId,
                productId: productId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ProductAliasesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProductAliasesTable,
      ProductAliasRecord,
      $$ProductAliasesTableFilterComposer,
      $$ProductAliasesTableOrderingComposer,
      $$ProductAliasesTableAnnotationComposer,
      $$ProductAliasesTableCreateCompanionBuilder,
      $$ProductAliasesTableUpdateCompanionBuilder,
      (
        ProductAliasRecord,
        BaseReferences<_$AppDatabase, $ProductAliasesTable, ProductAliasRecord>,
      ),
      ProductAliasRecord,
      PrefetchHooks Function()
    >;
typedef $$ItemsTableCreateCompanionBuilder =
    ItemsCompanion Function({
      required String householdId,
      required String id,
      required String productId,
      required String placeId,
      required int itemCount,
      Value<String?> expiryDate,
      required bool expiryMonthOnly,
      Value<String?> openedOn,
      Value<int?> openedShelfLifeDays,
      required bool closed,
      required String createdAt,
      Value<bool> countsPieces,
      Value<int> rowid,
    });
typedef $$ItemsTableUpdateCompanionBuilder =
    ItemsCompanion Function({
      Value<String> householdId,
      Value<String> id,
      Value<String> productId,
      Value<String> placeId,
      Value<int> itemCount,
      Value<String?> expiryDate,
      Value<bool> expiryMonthOnly,
      Value<String?> openedOn,
      Value<int?> openedShelfLifeDays,
      Value<bool> closed,
      Value<String> createdAt,
      Value<bool> countsPieces,
      Value<int> rowid,
    });

class $$ItemsTableFilterComposer extends Composer<_$AppDatabase, $ItemsTable> {
  $$ItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get householdId => $composableBuilder(
    column: $table.householdId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get placeId => $composableBuilder(
    column: $table.placeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get itemCount => $composableBuilder(
    column: $table.itemCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get expiryDate => $composableBuilder(
    column: $table.expiryDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get expiryMonthOnly => $composableBuilder(
    column: $table.expiryMonthOnly,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get openedOn => $composableBuilder(
    column: $table.openedOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get openedShelfLifeDays => $composableBuilder(
    column: $table.openedShelfLifeDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get closed => $composableBuilder(
    column: $table.closed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get countsPieces => $composableBuilder(
    column: $table.countsPieces,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $ItemsTable> {
  $$ItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get householdId => $composableBuilder(
    column: $table.householdId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get placeId => $composableBuilder(
    column: $table.placeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get itemCount => $composableBuilder(
    column: $table.itemCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get expiryDate => $composableBuilder(
    column: $table.expiryDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get expiryMonthOnly => $composableBuilder(
    column: $table.expiryMonthOnly,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get openedOn => $composableBuilder(
    column: $table.openedOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get openedShelfLifeDays => $composableBuilder(
    column: $table.openedShelfLifeDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get closed => $composableBuilder(
    column: $table.closed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get countsPieces => $composableBuilder(
    column: $table.countsPieces,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ItemsTable> {
  $$ItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get householdId => $composableBuilder(
    column: $table.householdId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get productId =>
      $composableBuilder(column: $table.productId, builder: (column) => column);

  GeneratedColumn<String> get placeId =>
      $composableBuilder(column: $table.placeId, builder: (column) => column);

  GeneratedColumn<int> get itemCount =>
      $composableBuilder(column: $table.itemCount, builder: (column) => column);

  GeneratedColumn<String> get expiryDate => $composableBuilder(
    column: $table.expiryDate,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get expiryMonthOnly => $composableBuilder(
    column: $table.expiryMonthOnly,
    builder: (column) => column,
  );

  GeneratedColumn<String> get openedOn =>
      $composableBuilder(column: $table.openedOn, builder: (column) => column);

  GeneratedColumn<int> get openedShelfLifeDays => $composableBuilder(
    column: $table.openedShelfLifeDays,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get closed =>
      $composableBuilder(column: $table.closed, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<bool> get countsPieces => $composableBuilder(
    column: $table.countsPieces,
    builder: (column) => column,
  );
}

class $$ItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ItemsTable,
          ItemRecord,
          $$ItemsTableFilterComposer,
          $$ItemsTableOrderingComposer,
          $$ItemsTableAnnotationComposer,
          $$ItemsTableCreateCompanionBuilder,
          $$ItemsTableUpdateCompanionBuilder,
          (ItemRecord, BaseReferences<_$AppDatabase, $ItemsTable, ItemRecord>),
          ItemRecord,
          PrefetchHooks Function()
        > {
  $$ItemsTableTableManager(_$AppDatabase db, $ItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> householdId = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> productId = const Value.absent(),
                Value<String> placeId = const Value.absent(),
                Value<int> itemCount = const Value.absent(),
                Value<String?> expiryDate = const Value.absent(),
                Value<bool> expiryMonthOnly = const Value.absent(),
                Value<String?> openedOn = const Value.absent(),
                Value<int?> openedShelfLifeDays = const Value.absent(),
                Value<bool> closed = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<bool> countsPieces = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ItemsCompanion(
                householdId: householdId,
                id: id,
                productId: productId,
                placeId: placeId,
                itemCount: itemCount,
                expiryDate: expiryDate,
                expiryMonthOnly: expiryMonthOnly,
                openedOn: openedOn,
                openedShelfLifeDays: openedShelfLifeDays,
                closed: closed,
                createdAt: createdAt,
                countsPieces: countsPieces,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String householdId,
                required String id,
                required String productId,
                required String placeId,
                required int itemCount,
                Value<String?> expiryDate = const Value.absent(),
                required bool expiryMonthOnly,
                Value<String?> openedOn = const Value.absent(),
                Value<int?> openedShelfLifeDays = const Value.absent(),
                required bool closed,
                required String createdAt,
                Value<bool> countsPieces = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ItemsCompanion.insert(
                householdId: householdId,
                id: id,
                productId: productId,
                placeId: placeId,
                itemCount: itemCount,
                expiryDate: expiryDate,
                expiryMonthOnly: expiryMonthOnly,
                openedOn: openedOn,
                openedShelfLifeDays: openedShelfLifeDays,
                closed: closed,
                createdAt: createdAt,
                countsPieces: countsPieces,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ItemsTable,
      ItemRecord,
      $$ItemsTableFilterComposer,
      $$ItemsTableOrderingComposer,
      $$ItemsTableAnnotationComposer,
      $$ItemsTableCreateCompanionBuilder,
      $$ItemsTableUpdateCompanionBuilder,
      (ItemRecord, BaseReferences<_$AppDatabase, $ItemsTable, ItemRecord>),
      ItemRecord,
      PrefetchHooks Function()
    >;
typedef $$PendingOperationsTableCreateCompanionBuilder =
    PendingOperationsCompanion Function({
      Value<int> seq,
      required String id,
      required String householdId,
      required String type,
      required String occurredAt,
      required String dataJson,
    });
typedef $$PendingOperationsTableUpdateCompanionBuilder =
    PendingOperationsCompanion Function({
      Value<int> seq,
      Value<String> id,
      Value<String> householdId,
      Value<String> type,
      Value<String> occurredAt,
      Value<String> dataJson,
    });

class $$PendingOperationsTableFilterComposer
    extends Composer<_$AppDatabase, $PendingOperationsTable> {
  $$PendingOperationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get householdId => $composableBuilder(
    column: $table.householdId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dataJson => $composableBuilder(
    column: $table.dataJson,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PendingOperationsTableOrderingComposer
    extends Composer<_$AppDatabase, $PendingOperationsTable> {
  $$PendingOperationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get householdId => $composableBuilder(
    column: $table.householdId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dataJson => $composableBuilder(
    column: $table.dataJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PendingOperationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PendingOperationsTable> {
  $$PendingOperationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get seq =>
      $composableBuilder(column: $table.seq, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get householdId => $composableBuilder(
    column: $table.householdId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get dataJson =>
      $composableBuilder(column: $table.dataJson, builder: (column) => column);
}

class $$PendingOperationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PendingOperationsTable,
          PendingOperationRecord,
          $$PendingOperationsTableFilterComposer,
          $$PendingOperationsTableOrderingComposer,
          $$PendingOperationsTableAnnotationComposer,
          $$PendingOperationsTableCreateCompanionBuilder,
          $$PendingOperationsTableUpdateCompanionBuilder,
          (
            PendingOperationRecord,
            BaseReferences<
              _$AppDatabase,
              $PendingOperationsTable,
              PendingOperationRecord
            >,
          ),
          PendingOperationRecord,
          PrefetchHooks Function()
        > {
  $$PendingOperationsTableTableManager(
    _$AppDatabase db,
    $PendingOperationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PendingOperationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PendingOperationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PendingOperationsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> seq = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> householdId = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> occurredAt = const Value.absent(),
                Value<String> dataJson = const Value.absent(),
              }) => PendingOperationsCompanion(
                seq: seq,
                id: id,
                householdId: householdId,
                type: type,
                occurredAt: occurredAt,
                dataJson: dataJson,
              ),
          createCompanionCallback:
              ({
                Value<int> seq = const Value.absent(),
                required String id,
                required String householdId,
                required String type,
                required String occurredAt,
                required String dataJson,
              }) => PendingOperationsCompanion.insert(
                seq: seq,
                id: id,
                householdId: householdId,
                type: type,
                occurredAt: occurredAt,
                dataJson: dataJson,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PendingOperationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PendingOperationsTable,
      PendingOperationRecord,
      $$PendingOperationsTableFilterComposer,
      $$PendingOperationsTableOrderingComposer,
      $$PendingOperationsTableAnnotationComposer,
      $$PendingOperationsTableCreateCompanionBuilder,
      $$PendingOperationsTableUpdateCompanionBuilder,
      (
        PendingOperationRecord,
        BaseReferences<
          _$AppDatabase,
          $PendingOperationsTable,
          PendingOperationRecord
        >,
      ),
      PendingOperationRecord,
      PrefetchHooks Function()
    >;
typedef $$PreferencesTableCreateCompanionBuilder =
    PreferencesCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$PreferencesTableUpdateCompanionBuilder =
    PreferencesCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$PreferencesTableFilterComposer
    extends Composer<_$AppDatabase, $PreferencesTable> {
  $$PreferencesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PreferencesTableOrderingComposer
    extends Composer<_$AppDatabase, $PreferencesTable> {
  $$PreferencesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PreferencesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PreferencesTable> {
  $$PreferencesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$PreferencesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PreferencesTable,
          PreferenceRecord,
          $$PreferencesTableFilterComposer,
          $$PreferencesTableOrderingComposer,
          $$PreferencesTableAnnotationComposer,
          $$PreferencesTableCreateCompanionBuilder,
          $$PreferencesTableUpdateCompanionBuilder,
          (
            PreferenceRecord,
            BaseReferences<_$AppDatabase, $PreferencesTable, PreferenceRecord>,
          ),
          PreferenceRecord,
          PrefetchHooks Function()
        > {
  $$PreferencesTableTableManager(_$AppDatabase db, $PreferencesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PreferencesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PreferencesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PreferencesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PreferencesCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => PreferencesCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PreferencesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PreferencesTable,
      PreferenceRecord,
      $$PreferencesTableFilterComposer,
      $$PreferencesTableOrderingComposer,
      $$PreferencesTableAnnotationComposer,
      $$PreferencesTableCreateCompanionBuilder,
      $$PreferencesTableUpdateCompanionBuilder,
      (
        PreferenceRecord,
        BaseReferences<_$AppDatabase, $PreferencesTable, PreferenceRecord>,
      ),
      PreferenceRecord,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$AccountTableTableManager get account =>
      $$AccountTableTableManager(_db, _db.account);
  $$HouseholdsTableTableManager get households =>
      $$HouseholdsTableTableManager(_db, _db.households);
  $$PlacesTableTableManager get places =>
      $$PlacesTableTableManager(_db, _db.places);
  $$ProductsTableTableManager get products =>
      $$ProductsTableTableManager(_db, _db.products);
  $$ProductAliasesTableTableManager get productAliases =>
      $$ProductAliasesTableTableManager(_db, _db.productAliases);
  $$ItemsTableTableManager get items =>
      $$ItemsTableTableManager(_db, _db.items);
  $$PendingOperationsTableTableManager get pendingOperations =>
      $$PendingOperationsTableTableManager(_db, _db.pendingOperations);
  $$PreferencesTableTableManager get preferences =>
      $$PreferencesTableTableManager(_db, _db.preferences);
}
