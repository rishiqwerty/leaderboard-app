// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $GamesTable extends Games with TableInfo<$GamesTable, GameRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GamesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _subtitleMeta = const VerificationMeta(
    'subtitle',
  );
  @override
  late final GeneratedColumn<String> subtitle = GeneratedColumn<String>(
    'subtitle',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _iconKeyMeta = const VerificationMeta(
    'iconKey',
  );
  @override
  late final GeneratedColumn<String> iconKey = GeneratedColumn<String>(
    'icon_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    check: () => status.isIn(['active', 'coming_soon', 'disabled']),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    subtitle,
    iconKey,
    status,
    sortOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'games';
  @override
  VerificationContext validateIntegrity(
    Insertable<GameRow> instance, {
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
    if (data.containsKey('subtitle')) {
      context.handle(
        _subtitleMeta,
        subtitle.isAcceptableOrUnknown(data['subtitle']!, _subtitleMeta),
      );
    } else if (isInserting) {
      context.missing(_subtitleMeta);
    }
    if (data.containsKey('icon_key')) {
      context.handle(
        _iconKeyMeta,
        iconKey.isAcceptableOrUnknown(data['icon_key']!, _iconKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_iconKeyMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  GameRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GameRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      subtitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subtitle'],
      )!,
      iconKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon_key'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $GamesTable createAlias(String alias) {
    return $GamesTable(attachedDatabase, alias);
  }
}

class GameRow extends DataClass implements Insertable<GameRow> {
  final String id;
  final String name;
  final String subtitle;
  final String iconKey;
  final String status;
  final int sortOrder;
  const GameRow({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.iconKey,
    required this.status,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['subtitle'] = Variable<String>(subtitle);
    map['icon_key'] = Variable<String>(iconKey);
    map['status'] = Variable<String>(status);
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  GamesCompanion toCompanion(bool nullToAbsent) {
    return GamesCompanion(
      id: Value(id),
      name: Value(name),
      subtitle: Value(subtitle),
      iconKey: Value(iconKey),
      status: Value(status),
      sortOrder: Value(sortOrder),
    );
  }

  factory GameRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GameRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      subtitle: serializer.fromJson<String>(json['subtitle']),
      iconKey: serializer.fromJson<String>(json['iconKey']),
      status: serializer.fromJson<String>(json['status']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'subtitle': serializer.toJson<String>(subtitle),
      'iconKey': serializer.toJson<String>(iconKey),
      'status': serializer.toJson<String>(status),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  GameRow copyWith({
    String? id,
    String? name,
    String? subtitle,
    String? iconKey,
    String? status,
    int? sortOrder,
  }) => GameRow(
    id: id ?? this.id,
    name: name ?? this.name,
    subtitle: subtitle ?? this.subtitle,
    iconKey: iconKey ?? this.iconKey,
    status: status ?? this.status,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  GameRow copyWithCompanion(GamesCompanion data) {
    return GameRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      subtitle: data.subtitle.present ? data.subtitle.value : this.subtitle,
      iconKey: data.iconKey.present ? data.iconKey.value : this.iconKey,
      status: data.status.present ? data.status.value : this.status,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GameRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('subtitle: $subtitle, ')
          ..write('iconKey: $iconKey, ')
          ..write('status: $status, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, subtitle, iconKey, status, sortOrder);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GameRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.subtitle == this.subtitle &&
          other.iconKey == this.iconKey &&
          other.status == this.status &&
          other.sortOrder == this.sortOrder);
}

class GamesCompanion extends UpdateCompanion<GameRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> subtitle;
  final Value<String> iconKey;
  final Value<String> status;
  final Value<int> sortOrder;
  final Value<int> rowid;
  const GamesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.subtitle = const Value.absent(),
    this.iconKey = const Value.absent(),
    this.status = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GamesCompanion.insert({
    required String id,
    required String name,
    required String subtitle,
    required String iconKey,
    required String status,
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       subtitle = Value(subtitle),
       iconKey = Value(iconKey),
       status = Value(status);
  static Insertable<GameRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? subtitle,
    Expression<String>? iconKey,
    Expression<String>? status,
    Expression<int>? sortOrder,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (subtitle != null) 'subtitle': subtitle,
      if (iconKey != null) 'icon_key': iconKey,
      if (status != null) 'status': status,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GamesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? subtitle,
    Value<String>? iconKey,
    Value<String>? status,
    Value<int>? sortOrder,
    Value<int>? rowid,
  }) {
    return GamesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      subtitle: subtitle ?? this.subtitle,
      iconKey: iconKey ?? this.iconKey,
      status: status ?? this.status,
      sortOrder: sortOrder ?? this.sortOrder,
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
    if (subtitle.present) {
      map['subtitle'] = Variable<String>(subtitle.value);
    }
    if (iconKey.present) {
      map['icon_key'] = Variable<String>(iconKey.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GamesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('subtitle: $subtitle, ')
          ..write('iconKey: $iconKey, ')
          ..write('status: $status, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PlayersTable extends Players with TableInfo<$PlayersTable, PlayerRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlayersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _shortCodeMeta = const VerificationMeta(
    'shortCode',
  );
  @override
  late final GeneratedColumn<String> shortCode = GeneratedColumn<String>(
    'short_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _badgeColorKeyMeta = const VerificationMeta(
    'badgeColorKey',
  );
  @override
  late final GeneratedColumn<String> badgeColorKey = GeneratedColumn<String>(
    'badge_color_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _avatarKeyMeta = const VerificationMeta(
    'avatarKey',
  );
  @override
  late final GeneratedColumn<String> avatarKey = GeneratedColumn<String>(
    'avatar_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isArchivedMeta = const VerificationMeta(
    'isArchived',
  );
  @override
  late final GeneratedColumn<bool> isArchived = GeneratedColumn<bool>(
    'is_archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    displayName,
    shortCode,
    badgeColorKey,
    avatarKey,
    isArchived,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'players';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlayerRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayNameMeta);
    }
    if (data.containsKey('short_code')) {
      context.handle(
        _shortCodeMeta,
        shortCode.isAcceptableOrUnknown(data['short_code']!, _shortCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_shortCodeMeta);
    }
    if (data.containsKey('badge_color_key')) {
      context.handle(
        _badgeColorKeyMeta,
        badgeColorKey.isAcceptableOrUnknown(
          data['badge_color_key']!,
          _badgeColorKeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_badgeColorKeyMeta);
    }
    if (data.containsKey('avatar_key')) {
      context.handle(
        _avatarKeyMeta,
        avatarKey.isAcceptableOrUnknown(data['avatar_key']!, _avatarKeyMeta),
      );
    }
    if (data.containsKey('is_archived')) {
      context.handle(
        _isArchivedMeta,
        isArchived.isAcceptableOrUnknown(data['is_archived']!, _isArchivedMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PlayerRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlayerRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      )!,
      shortCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}short_code'],
      )!,
      badgeColorKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}badge_color_key'],
      )!,
      avatarKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}avatar_key'],
      ),
      isArchived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_archived'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $PlayersTable createAlias(String alias) {
    return $PlayersTable(attachedDatabase, alias);
  }
}

class PlayerRow extends DataClass implements Insertable<PlayerRow> {
  final String id;
  final String displayName;
  final String shortCode;
  final String badgeColorKey;
  final String? avatarKey;
  final bool isArchived;
  final int createdAt;
  final int updatedAt;
  const PlayerRow({
    required this.id,
    required this.displayName,
    required this.shortCode,
    required this.badgeColorKey,
    this.avatarKey,
    required this.isArchived,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['display_name'] = Variable<String>(displayName);
    map['short_code'] = Variable<String>(shortCode);
    map['badge_color_key'] = Variable<String>(badgeColorKey);
    if (!nullToAbsent || avatarKey != null) {
      map['avatar_key'] = Variable<String>(avatarKey);
    }
    map['is_archived'] = Variable<bool>(isArchived);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  PlayersCompanion toCompanion(bool nullToAbsent) {
    return PlayersCompanion(
      id: Value(id),
      displayName: Value(displayName),
      shortCode: Value(shortCode),
      badgeColorKey: Value(badgeColorKey),
      avatarKey: avatarKey == null && nullToAbsent
          ? const Value.absent()
          : Value(avatarKey),
      isArchived: Value(isArchived),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory PlayerRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlayerRow(
      id: serializer.fromJson<String>(json['id']),
      displayName: serializer.fromJson<String>(json['displayName']),
      shortCode: serializer.fromJson<String>(json['shortCode']),
      badgeColorKey: serializer.fromJson<String>(json['badgeColorKey']),
      avatarKey: serializer.fromJson<String?>(json['avatarKey']),
      isArchived: serializer.fromJson<bool>(json['isArchived']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'displayName': serializer.toJson<String>(displayName),
      'shortCode': serializer.toJson<String>(shortCode),
      'badgeColorKey': serializer.toJson<String>(badgeColorKey),
      'avatarKey': serializer.toJson<String?>(avatarKey),
      'isArchived': serializer.toJson<bool>(isArchived),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  PlayerRow copyWith({
    String? id,
    String? displayName,
    String? shortCode,
    String? badgeColorKey,
    Value<String?> avatarKey = const Value.absent(),
    bool? isArchived,
    int? createdAt,
    int? updatedAt,
  }) => PlayerRow(
    id: id ?? this.id,
    displayName: displayName ?? this.displayName,
    shortCode: shortCode ?? this.shortCode,
    badgeColorKey: badgeColorKey ?? this.badgeColorKey,
    avatarKey: avatarKey.present ? avatarKey.value : this.avatarKey,
    isArchived: isArchived ?? this.isArchived,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  PlayerRow copyWithCompanion(PlayersCompanion data) {
    return PlayerRow(
      id: data.id.present ? data.id.value : this.id,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      shortCode: data.shortCode.present ? data.shortCode.value : this.shortCode,
      badgeColorKey: data.badgeColorKey.present
          ? data.badgeColorKey.value
          : this.badgeColorKey,
      avatarKey: data.avatarKey.present ? data.avatarKey.value : this.avatarKey,
      isArchived: data.isArchived.present
          ? data.isArchived.value
          : this.isArchived,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlayerRow(')
          ..write('id: $id, ')
          ..write('displayName: $displayName, ')
          ..write('shortCode: $shortCode, ')
          ..write('badgeColorKey: $badgeColorKey, ')
          ..write('avatarKey: $avatarKey, ')
          ..write('isArchived: $isArchived, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    displayName,
    shortCode,
    badgeColorKey,
    avatarKey,
    isArchived,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlayerRow &&
          other.id == this.id &&
          other.displayName == this.displayName &&
          other.shortCode == this.shortCode &&
          other.badgeColorKey == this.badgeColorKey &&
          other.avatarKey == this.avatarKey &&
          other.isArchived == this.isArchived &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class PlayersCompanion extends UpdateCompanion<PlayerRow> {
  final Value<String> id;
  final Value<String> displayName;
  final Value<String> shortCode;
  final Value<String> badgeColorKey;
  final Value<String?> avatarKey;
  final Value<bool> isArchived;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const PlayersCompanion({
    this.id = const Value.absent(),
    this.displayName = const Value.absent(),
    this.shortCode = const Value.absent(),
    this.badgeColorKey = const Value.absent(),
    this.avatarKey = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlayersCompanion.insert({
    required String id,
    required String displayName,
    required String shortCode,
    required String badgeColorKey,
    this.avatarKey = const Value.absent(),
    this.isArchived = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       displayName = Value(displayName),
       shortCode = Value(shortCode),
       badgeColorKey = Value(badgeColorKey),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<PlayerRow> custom({
    Expression<String>? id,
    Expression<String>? displayName,
    Expression<String>? shortCode,
    Expression<String>? badgeColorKey,
    Expression<String>? avatarKey,
    Expression<bool>? isArchived,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (displayName != null) 'display_name': displayName,
      if (shortCode != null) 'short_code': shortCode,
      if (badgeColorKey != null) 'badge_color_key': badgeColorKey,
      if (avatarKey != null) 'avatar_key': avatarKey,
      if (isArchived != null) 'is_archived': isArchived,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlayersCompanion copyWith({
    Value<String>? id,
    Value<String>? displayName,
    Value<String>? shortCode,
    Value<String>? badgeColorKey,
    Value<String?>? avatarKey,
    Value<bool>? isArchived,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return PlayersCompanion(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      shortCode: shortCode ?? this.shortCode,
      badgeColorKey: badgeColorKey ?? this.badgeColorKey,
      avatarKey: avatarKey ?? this.avatarKey,
      isArchived: isArchived ?? this.isArchived,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (shortCode.present) {
      map['short_code'] = Variable<String>(shortCode.value);
    }
    if (badgeColorKey.present) {
      map['badge_color_key'] = Variable<String>(badgeColorKey.value);
    }
    if (avatarKey.present) {
      map['avatar_key'] = Variable<String>(avatarKey.value);
    }
    if (isArchived.present) {
      map['is_archived'] = Variable<bool>(isArchived.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlayersCompanion(')
          ..write('id: $id, ')
          ..write('displayName: $displayName, ')
          ..write('shortCode: $shortCode, ')
          ..write('badgeColorKey: $badgeColorKey, ')
          ..write('avatarKey: $avatarKey, ')
          ..write('isArchived: $isArchived, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CompetitionsTable extends Competitions
    with TableInfo<$CompetitionsTable, CompetitionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CompetitionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _gameIdMeta = const VerificationMeta('gameId');
  @override
  late final GeneratedColumn<String> gameId = GeneratedColumn<String>(
    'game_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES games (id) ON DELETE RESTRICT',
    ),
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
  static const VerificationMeta _formatMeta = const VerificationMeta('format');
  @override
  late final GeneratedColumn<String> format = GeneratedColumn<String>(
    'format',
    aliasedName,
    false,
    check: () => format.isIn(['league', 'groups_knockout', 'knockout']),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    check: () => status.isIn(['draft', 'active', 'completed', 'archived']),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _qualificationCutoffMeta =
      const VerificationMeta('qualificationCutoff');
  @override
  late final GeneratedColumn<int> qualificationCutoff = GeneratedColumn<int>(
    'qualification_cutoff',
    aliasedName,
    true,
    check: () =>
        qualificationCutoff.isNull() |
        ComparableExpr(qualificationCutoff).isBiggerOrEqualValue(1),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _scoringConfigJsonMeta = const VerificationMeta(
    'scoringConfigJson',
  );
  @override
  late final GeneratedColumn<String> scoringConfigJson =
      GeneratedColumn<String>(
        'scoring_config_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<int> completedAt = GeneratedColumn<int>(
    'completed_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    gameId,
    name,
    format,
    status,
    qualificationCutoff,
    scoringConfigJson,
    completedAt,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'competitions';
  @override
  VerificationContext validateIntegrity(
    Insertable<CompetitionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('game_id')) {
      context.handle(
        _gameIdMeta,
        gameId.isAcceptableOrUnknown(data['game_id']!, _gameIdMeta),
      );
    } else if (isInserting) {
      context.missing(_gameIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('format')) {
      context.handle(
        _formatMeta,
        format.isAcceptableOrUnknown(data['format']!, _formatMeta),
      );
    } else if (isInserting) {
      context.missing(_formatMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('qualification_cutoff')) {
      context.handle(
        _qualificationCutoffMeta,
        qualificationCutoff.isAcceptableOrUnknown(
          data['qualification_cutoff']!,
          _qualificationCutoffMeta,
        ),
      );
    }
    if (data.containsKey('scoring_config_json')) {
      context.handle(
        _scoringConfigJsonMeta,
        scoringConfigJson.isAcceptableOrUnknown(
          data['scoring_config_json']!,
          _scoringConfigJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_scoringConfigJsonMeta);
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CompetitionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CompetitionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      gameId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}game_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      format: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}format'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      qualificationCutoff: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}qualification_cutoff'],
      ),
      scoringConfigJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scoring_config_json'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}completed_at'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $CompetitionsTable createAlias(String alias) {
    return $CompetitionsTable(attachedDatabase, alias);
  }
}

class CompetitionRow extends DataClass implements Insertable<CompetitionRow> {
  final String id;
  final String gameId;
  final String name;
  final String format;
  final String status;
  final int? qualificationCutoff;
  final String scoringConfigJson;
  final int? completedAt;
  final int createdAt;
  final int updatedAt;
  const CompetitionRow({
    required this.id,
    required this.gameId,
    required this.name,
    required this.format,
    required this.status,
    this.qualificationCutoff,
    required this.scoringConfigJson,
    this.completedAt,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['game_id'] = Variable<String>(gameId);
    map['name'] = Variable<String>(name);
    map['format'] = Variable<String>(format);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || qualificationCutoff != null) {
      map['qualification_cutoff'] = Variable<int>(qualificationCutoff);
    }
    map['scoring_config_json'] = Variable<String>(scoringConfigJson);
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<int>(completedAt);
    }
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  CompetitionsCompanion toCompanion(bool nullToAbsent) {
    return CompetitionsCompanion(
      id: Value(id),
      gameId: Value(gameId),
      name: Value(name),
      format: Value(format),
      status: Value(status),
      qualificationCutoff: qualificationCutoff == null && nullToAbsent
          ? const Value.absent()
          : Value(qualificationCutoff),
      scoringConfigJson: Value(scoringConfigJson),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory CompetitionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CompetitionRow(
      id: serializer.fromJson<String>(json['id']),
      gameId: serializer.fromJson<String>(json['gameId']),
      name: serializer.fromJson<String>(json['name']),
      format: serializer.fromJson<String>(json['format']),
      status: serializer.fromJson<String>(json['status']),
      qualificationCutoff: serializer.fromJson<int?>(
        json['qualificationCutoff'],
      ),
      scoringConfigJson: serializer.fromJson<String>(json['scoringConfigJson']),
      completedAt: serializer.fromJson<int?>(json['completedAt']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'gameId': serializer.toJson<String>(gameId),
      'name': serializer.toJson<String>(name),
      'format': serializer.toJson<String>(format),
      'status': serializer.toJson<String>(status),
      'qualificationCutoff': serializer.toJson<int?>(qualificationCutoff),
      'scoringConfigJson': serializer.toJson<String>(scoringConfigJson),
      'completedAt': serializer.toJson<int?>(completedAt),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  CompetitionRow copyWith({
    String? id,
    String? gameId,
    String? name,
    String? format,
    String? status,
    Value<int?> qualificationCutoff = const Value.absent(),
    String? scoringConfigJson,
    Value<int?> completedAt = const Value.absent(),
    int? createdAt,
    int? updatedAt,
  }) => CompetitionRow(
    id: id ?? this.id,
    gameId: gameId ?? this.gameId,
    name: name ?? this.name,
    format: format ?? this.format,
    status: status ?? this.status,
    qualificationCutoff: qualificationCutoff.present
        ? qualificationCutoff.value
        : this.qualificationCutoff,
    scoringConfigJson: scoringConfigJson ?? this.scoringConfigJson,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  CompetitionRow copyWithCompanion(CompetitionsCompanion data) {
    return CompetitionRow(
      id: data.id.present ? data.id.value : this.id,
      gameId: data.gameId.present ? data.gameId.value : this.gameId,
      name: data.name.present ? data.name.value : this.name,
      format: data.format.present ? data.format.value : this.format,
      status: data.status.present ? data.status.value : this.status,
      qualificationCutoff: data.qualificationCutoff.present
          ? data.qualificationCutoff.value
          : this.qualificationCutoff,
      scoringConfigJson: data.scoringConfigJson.present
          ? data.scoringConfigJson.value
          : this.scoringConfigJson,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CompetitionRow(')
          ..write('id: $id, ')
          ..write('gameId: $gameId, ')
          ..write('name: $name, ')
          ..write('format: $format, ')
          ..write('status: $status, ')
          ..write('qualificationCutoff: $qualificationCutoff, ')
          ..write('scoringConfigJson: $scoringConfigJson, ')
          ..write('completedAt: $completedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    gameId,
    name,
    format,
    status,
    qualificationCutoff,
    scoringConfigJson,
    completedAt,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CompetitionRow &&
          other.id == this.id &&
          other.gameId == this.gameId &&
          other.name == this.name &&
          other.format == this.format &&
          other.status == this.status &&
          other.qualificationCutoff == this.qualificationCutoff &&
          other.scoringConfigJson == this.scoringConfigJson &&
          other.completedAt == this.completedAt &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class CompetitionsCompanion extends UpdateCompanion<CompetitionRow> {
  final Value<String> id;
  final Value<String> gameId;
  final Value<String> name;
  final Value<String> format;
  final Value<String> status;
  final Value<int?> qualificationCutoff;
  final Value<String> scoringConfigJson;
  final Value<int?> completedAt;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const CompetitionsCompanion({
    this.id = const Value.absent(),
    this.gameId = const Value.absent(),
    this.name = const Value.absent(),
    this.format = const Value.absent(),
    this.status = const Value.absent(),
    this.qualificationCutoff = const Value.absent(),
    this.scoringConfigJson = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CompetitionsCompanion.insert({
    required String id,
    required String gameId,
    required String name,
    required String format,
    required String status,
    this.qualificationCutoff = const Value.absent(),
    required String scoringConfigJson,
    this.completedAt = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       gameId = Value(gameId),
       name = Value(name),
       format = Value(format),
       status = Value(status),
       scoringConfigJson = Value(scoringConfigJson),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<CompetitionRow> custom({
    Expression<String>? id,
    Expression<String>? gameId,
    Expression<String>? name,
    Expression<String>? format,
    Expression<String>? status,
    Expression<int>? qualificationCutoff,
    Expression<String>? scoringConfigJson,
    Expression<int>? completedAt,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (gameId != null) 'game_id': gameId,
      if (name != null) 'name': name,
      if (format != null) 'format': format,
      if (status != null) 'status': status,
      if (qualificationCutoff != null)
        'qualification_cutoff': qualificationCutoff,
      if (scoringConfigJson != null) 'scoring_config_json': scoringConfigJson,
      if (completedAt != null) 'completed_at': completedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CompetitionsCompanion copyWith({
    Value<String>? id,
    Value<String>? gameId,
    Value<String>? name,
    Value<String>? format,
    Value<String>? status,
    Value<int?>? qualificationCutoff,
    Value<String>? scoringConfigJson,
    Value<int?>? completedAt,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return CompetitionsCompanion(
      id: id ?? this.id,
      gameId: gameId ?? this.gameId,
      name: name ?? this.name,
      format: format ?? this.format,
      status: status ?? this.status,
      qualificationCutoff: qualificationCutoff ?? this.qualificationCutoff,
      scoringConfigJson: scoringConfigJson ?? this.scoringConfigJson,
      completedAt: completedAt ?? this.completedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (gameId.present) {
      map['game_id'] = Variable<String>(gameId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (format.present) {
      map['format'] = Variable<String>(format.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (qualificationCutoff.present) {
      map['qualification_cutoff'] = Variable<int>(qualificationCutoff.value);
    }
    if (scoringConfigJson.present) {
      map['scoring_config_json'] = Variable<String>(scoringConfigJson.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<int>(completedAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CompetitionsCompanion(')
          ..write('id: $id, ')
          ..write('gameId: $gameId, ')
          ..write('name: $name, ')
          ..write('format: $format, ')
          ..write('status: $status, ')
          ..write('qualificationCutoff: $qualificationCutoff, ')
          ..write('scoringConfigJson: $scoringConfigJson, ')
          ..write('completedAt: $completedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CompetitionParticipantsTable extends CompetitionParticipants
    with TableInfo<$CompetitionParticipantsTable, CompetitionParticipantRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CompetitionParticipantsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _competitionIdMeta = const VerificationMeta(
    'competitionId',
  );
  @override
  late final GeneratedColumn<String> competitionId = GeneratedColumn<String>(
    'competition_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES competitions (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _playerIdMeta = const VerificationMeta(
    'playerId',
  );
  @override
  late final GeneratedColumn<String> playerId = GeneratedColumn<String>(
    'player_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES players (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _displayAliasMeta = const VerificationMeta(
    'displayAlias',
  );
  @override
  late final GeneratedColumn<String> displayAlias = GeneratedColumn<String>(
    'display_alias',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _groupLabelMeta = const VerificationMeta(
    'groupLabel',
  );
  @override
  late final GeneratedColumn<String> groupLabel = GeneratedColumn<String>(
    'group_label',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _seedMeta = const VerificationMeta('seed');
  @override
  late final GeneratedColumn<int> seed = GeneratedColumn<int>(
    'seed',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    check: () => status.isIn(['active', 'withdrawn']),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _joinedAtMeta = const VerificationMeta(
    'joinedAt',
  );
  @override
  late final GeneratedColumn<int> joinedAt = GeneratedColumn<int>(
    'joined_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    competitionId,
    playerId,
    displayAlias,
    groupLabel,
    seed,
    status,
    joinedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'competition_participants';
  @override
  VerificationContext validateIntegrity(
    Insertable<CompetitionParticipantRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('competition_id')) {
      context.handle(
        _competitionIdMeta,
        competitionId.isAcceptableOrUnknown(
          data['competition_id']!,
          _competitionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_competitionIdMeta);
    }
    if (data.containsKey('player_id')) {
      context.handle(
        _playerIdMeta,
        playerId.isAcceptableOrUnknown(data['player_id']!, _playerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_playerIdMeta);
    }
    if (data.containsKey('display_alias')) {
      context.handle(
        _displayAliasMeta,
        displayAlias.isAcceptableOrUnknown(
          data['display_alias']!,
          _displayAliasMeta,
        ),
      );
    }
    if (data.containsKey('group_label')) {
      context.handle(
        _groupLabelMeta,
        groupLabel.isAcceptableOrUnknown(data['group_label']!, _groupLabelMeta),
      );
    }
    if (data.containsKey('seed')) {
      context.handle(
        _seedMeta,
        seed.isAcceptableOrUnknown(data['seed']!, _seedMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('joined_at')) {
      context.handle(
        _joinedAtMeta,
        joinedAt.isAcceptableOrUnknown(data['joined_at']!, _joinedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_joinedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {competitionId, playerId},
  ];
  @override
  CompetitionParticipantRow map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CompetitionParticipantRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      competitionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}competition_id'],
      )!,
      playerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}player_id'],
      )!,
      displayAlias: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_alias'],
      ),
      groupLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_label'],
      ),
      seed: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seed'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      joinedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}joined_at'],
      )!,
    );
  }

  @override
  $CompetitionParticipantsTable createAlias(String alias) {
    return $CompetitionParticipantsTable(attachedDatabase, alias);
  }
}

class CompetitionParticipantRow extends DataClass
    implements Insertable<CompetitionParticipantRow> {
  final String id;
  final String competitionId;
  final String playerId;
  final String? displayAlias;
  final String? groupLabel;
  final int? seed;
  final String status;
  final int joinedAt;
  const CompetitionParticipantRow({
    required this.id,
    required this.competitionId,
    required this.playerId,
    this.displayAlias,
    this.groupLabel,
    this.seed,
    required this.status,
    required this.joinedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['competition_id'] = Variable<String>(competitionId);
    map['player_id'] = Variable<String>(playerId);
    if (!nullToAbsent || displayAlias != null) {
      map['display_alias'] = Variable<String>(displayAlias);
    }
    if (!nullToAbsent || groupLabel != null) {
      map['group_label'] = Variable<String>(groupLabel);
    }
    if (!nullToAbsent || seed != null) {
      map['seed'] = Variable<int>(seed);
    }
    map['status'] = Variable<String>(status);
    map['joined_at'] = Variable<int>(joinedAt);
    return map;
  }

  CompetitionParticipantsCompanion toCompanion(bool nullToAbsent) {
    return CompetitionParticipantsCompanion(
      id: Value(id),
      competitionId: Value(competitionId),
      playerId: Value(playerId),
      displayAlias: displayAlias == null && nullToAbsent
          ? const Value.absent()
          : Value(displayAlias),
      groupLabel: groupLabel == null && nullToAbsent
          ? const Value.absent()
          : Value(groupLabel),
      seed: seed == null && nullToAbsent ? const Value.absent() : Value(seed),
      status: Value(status),
      joinedAt: Value(joinedAt),
    );
  }

  factory CompetitionParticipantRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CompetitionParticipantRow(
      id: serializer.fromJson<String>(json['id']),
      competitionId: serializer.fromJson<String>(json['competitionId']),
      playerId: serializer.fromJson<String>(json['playerId']),
      displayAlias: serializer.fromJson<String?>(json['displayAlias']),
      groupLabel: serializer.fromJson<String?>(json['groupLabel']),
      seed: serializer.fromJson<int?>(json['seed']),
      status: serializer.fromJson<String>(json['status']),
      joinedAt: serializer.fromJson<int>(json['joinedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'competitionId': serializer.toJson<String>(competitionId),
      'playerId': serializer.toJson<String>(playerId),
      'displayAlias': serializer.toJson<String?>(displayAlias),
      'groupLabel': serializer.toJson<String?>(groupLabel),
      'seed': serializer.toJson<int?>(seed),
      'status': serializer.toJson<String>(status),
      'joinedAt': serializer.toJson<int>(joinedAt),
    };
  }

  CompetitionParticipantRow copyWith({
    String? id,
    String? competitionId,
    String? playerId,
    Value<String?> displayAlias = const Value.absent(),
    Value<String?> groupLabel = const Value.absent(),
    Value<int?> seed = const Value.absent(),
    String? status,
    int? joinedAt,
  }) => CompetitionParticipantRow(
    id: id ?? this.id,
    competitionId: competitionId ?? this.competitionId,
    playerId: playerId ?? this.playerId,
    displayAlias: displayAlias.present ? displayAlias.value : this.displayAlias,
    groupLabel: groupLabel.present ? groupLabel.value : this.groupLabel,
    seed: seed.present ? seed.value : this.seed,
    status: status ?? this.status,
    joinedAt: joinedAt ?? this.joinedAt,
  );
  CompetitionParticipantRow copyWithCompanion(
    CompetitionParticipantsCompanion data,
  ) {
    return CompetitionParticipantRow(
      id: data.id.present ? data.id.value : this.id,
      competitionId: data.competitionId.present
          ? data.competitionId.value
          : this.competitionId,
      playerId: data.playerId.present ? data.playerId.value : this.playerId,
      displayAlias: data.displayAlias.present
          ? data.displayAlias.value
          : this.displayAlias,
      groupLabel: data.groupLabel.present
          ? data.groupLabel.value
          : this.groupLabel,
      seed: data.seed.present ? data.seed.value : this.seed,
      status: data.status.present ? data.status.value : this.status,
      joinedAt: data.joinedAt.present ? data.joinedAt.value : this.joinedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CompetitionParticipantRow(')
          ..write('id: $id, ')
          ..write('competitionId: $competitionId, ')
          ..write('playerId: $playerId, ')
          ..write('displayAlias: $displayAlias, ')
          ..write('groupLabel: $groupLabel, ')
          ..write('seed: $seed, ')
          ..write('status: $status, ')
          ..write('joinedAt: $joinedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    competitionId,
    playerId,
    displayAlias,
    groupLabel,
    seed,
    status,
    joinedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CompetitionParticipantRow &&
          other.id == this.id &&
          other.competitionId == this.competitionId &&
          other.playerId == this.playerId &&
          other.displayAlias == this.displayAlias &&
          other.groupLabel == this.groupLabel &&
          other.seed == this.seed &&
          other.status == this.status &&
          other.joinedAt == this.joinedAt);
}

class CompetitionParticipantsCompanion
    extends UpdateCompanion<CompetitionParticipantRow> {
  final Value<String> id;
  final Value<String> competitionId;
  final Value<String> playerId;
  final Value<String?> displayAlias;
  final Value<String?> groupLabel;
  final Value<int?> seed;
  final Value<String> status;
  final Value<int> joinedAt;
  final Value<int> rowid;
  const CompetitionParticipantsCompanion({
    this.id = const Value.absent(),
    this.competitionId = const Value.absent(),
    this.playerId = const Value.absent(),
    this.displayAlias = const Value.absent(),
    this.groupLabel = const Value.absent(),
    this.seed = const Value.absent(),
    this.status = const Value.absent(),
    this.joinedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CompetitionParticipantsCompanion.insert({
    required String id,
    required String competitionId,
    required String playerId,
    this.displayAlias = const Value.absent(),
    this.groupLabel = const Value.absent(),
    this.seed = const Value.absent(),
    required String status,
    required int joinedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       competitionId = Value(competitionId),
       playerId = Value(playerId),
       status = Value(status),
       joinedAt = Value(joinedAt);
  static Insertable<CompetitionParticipantRow> custom({
    Expression<String>? id,
    Expression<String>? competitionId,
    Expression<String>? playerId,
    Expression<String>? displayAlias,
    Expression<String>? groupLabel,
    Expression<int>? seed,
    Expression<String>? status,
    Expression<int>? joinedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (competitionId != null) 'competition_id': competitionId,
      if (playerId != null) 'player_id': playerId,
      if (displayAlias != null) 'display_alias': displayAlias,
      if (groupLabel != null) 'group_label': groupLabel,
      if (seed != null) 'seed': seed,
      if (status != null) 'status': status,
      if (joinedAt != null) 'joined_at': joinedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CompetitionParticipantsCompanion copyWith({
    Value<String>? id,
    Value<String>? competitionId,
    Value<String>? playerId,
    Value<String?>? displayAlias,
    Value<String?>? groupLabel,
    Value<int?>? seed,
    Value<String>? status,
    Value<int>? joinedAt,
    Value<int>? rowid,
  }) {
    return CompetitionParticipantsCompanion(
      id: id ?? this.id,
      competitionId: competitionId ?? this.competitionId,
      playerId: playerId ?? this.playerId,
      displayAlias: displayAlias ?? this.displayAlias,
      groupLabel: groupLabel ?? this.groupLabel,
      seed: seed ?? this.seed,
      status: status ?? this.status,
      joinedAt: joinedAt ?? this.joinedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (competitionId.present) {
      map['competition_id'] = Variable<String>(competitionId.value);
    }
    if (playerId.present) {
      map['player_id'] = Variable<String>(playerId.value);
    }
    if (displayAlias.present) {
      map['display_alias'] = Variable<String>(displayAlias.value);
    }
    if (groupLabel.present) {
      map['group_label'] = Variable<String>(groupLabel.value);
    }
    if (seed.present) {
      map['seed'] = Variable<int>(seed.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (joinedAt.present) {
      map['joined_at'] = Variable<int>(joinedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CompetitionParticipantsCompanion(')
          ..write('id: $id, ')
          ..write('competitionId: $competitionId, ')
          ..write('playerId: $playerId, ')
          ..write('displayAlias: $displayAlias, ')
          ..write('groupLabel: $groupLabel, ')
          ..write('seed: $seed, ')
          ..write('status: $status, ')
          ..write('joinedAt: $joinedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CompetitionSquadMembersTable extends CompetitionSquadMembers
    with TableInfo<$CompetitionSquadMembersTable, CompetitionSquadMemberRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CompetitionSquadMembersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _competitionIdMeta = const VerificationMeta(
    'competitionId',
  );
  @override
  late final GeneratedColumn<String> competitionId = GeneratedColumn<String>(
    'competition_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES competitions (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _competitionParticipantIdMeta =
      const VerificationMeta('competitionParticipantId');
  @override
  late final GeneratedColumn<String> competitionParticipantId =
      GeneratedColumn<String>(
        'competition_participant_id',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES competition_participants (id) ON DELETE CASCADE',
        ),
      );
  static const VerificationMeta _playerIdMeta = const VerificationMeta(
    'playerId',
  );
  @override
  late final GeneratedColumn<String> playerId = GeneratedColumn<String>(
    'player_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES players (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _roleLabelMeta = const VerificationMeta(
    'roleLabel',
  );
  @override
  late final GeneratedColumn<String> roleLabel = GeneratedColumn<String>(
    'role_label',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _joinedAtMeta = const VerificationMeta(
    'joinedAt',
  );
  @override
  late final GeneratedColumn<int> joinedAt = GeneratedColumn<int>(
    'joined_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    competitionId,
    competitionParticipantId,
    playerId,
    roleLabel,
    joinedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'competition_squad_members';
  @override
  VerificationContext validateIntegrity(
    Insertable<CompetitionSquadMemberRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('competition_id')) {
      context.handle(
        _competitionIdMeta,
        competitionId.isAcceptableOrUnknown(
          data['competition_id']!,
          _competitionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_competitionIdMeta);
    }
    if (data.containsKey('competition_participant_id')) {
      context.handle(
        _competitionParticipantIdMeta,
        competitionParticipantId.isAcceptableOrUnknown(
          data['competition_participant_id']!,
          _competitionParticipantIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_competitionParticipantIdMeta);
    }
    if (data.containsKey('player_id')) {
      context.handle(
        _playerIdMeta,
        playerId.isAcceptableOrUnknown(data['player_id']!, _playerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_playerIdMeta);
    }
    if (data.containsKey('role_label')) {
      context.handle(
        _roleLabelMeta,
        roleLabel.isAcceptableOrUnknown(data['role_label']!, _roleLabelMeta),
      );
    }
    if (data.containsKey('joined_at')) {
      context.handle(
        _joinedAtMeta,
        joinedAt.isAcceptableOrUnknown(data['joined_at']!, _joinedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_joinedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {competitionId, playerId},
  ];
  @override
  CompetitionSquadMemberRow map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CompetitionSquadMemberRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      competitionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}competition_id'],
      )!,
      competitionParticipantId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}competition_participant_id'],
      )!,
      playerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}player_id'],
      )!,
      roleLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role_label'],
      ),
      joinedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}joined_at'],
      )!,
    );
  }

  @override
  $CompetitionSquadMembersTable createAlias(String alias) {
    return $CompetitionSquadMembersTable(attachedDatabase, alias);
  }
}

class CompetitionSquadMemberRow extends DataClass
    implements Insertable<CompetitionSquadMemberRow> {
  final String id;
  final String competitionId;
  final String competitionParticipantId;
  final String playerId;
  final String? roleLabel;
  final int joinedAt;
  const CompetitionSquadMemberRow({
    required this.id,
    required this.competitionId,
    required this.competitionParticipantId,
    required this.playerId,
    this.roleLabel,
    required this.joinedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['competition_id'] = Variable<String>(competitionId);
    map['competition_participant_id'] = Variable<String>(
      competitionParticipantId,
    );
    map['player_id'] = Variable<String>(playerId);
    if (!nullToAbsent || roleLabel != null) {
      map['role_label'] = Variable<String>(roleLabel);
    }
    map['joined_at'] = Variable<int>(joinedAt);
    return map;
  }

  CompetitionSquadMembersCompanion toCompanion(bool nullToAbsent) {
    return CompetitionSquadMembersCompanion(
      id: Value(id),
      competitionId: Value(competitionId),
      competitionParticipantId: Value(competitionParticipantId),
      playerId: Value(playerId),
      roleLabel: roleLabel == null && nullToAbsent
          ? const Value.absent()
          : Value(roleLabel),
      joinedAt: Value(joinedAt),
    );
  }

  factory CompetitionSquadMemberRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CompetitionSquadMemberRow(
      id: serializer.fromJson<String>(json['id']),
      competitionId: serializer.fromJson<String>(json['competitionId']),
      competitionParticipantId: serializer.fromJson<String>(
        json['competitionParticipantId'],
      ),
      playerId: serializer.fromJson<String>(json['playerId']),
      roleLabel: serializer.fromJson<String?>(json['roleLabel']),
      joinedAt: serializer.fromJson<int>(json['joinedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'competitionId': serializer.toJson<String>(competitionId),
      'competitionParticipantId': serializer.toJson<String>(
        competitionParticipantId,
      ),
      'playerId': serializer.toJson<String>(playerId),
      'roleLabel': serializer.toJson<String?>(roleLabel),
      'joinedAt': serializer.toJson<int>(joinedAt),
    };
  }

  CompetitionSquadMemberRow copyWith({
    String? id,
    String? competitionId,
    String? competitionParticipantId,
    String? playerId,
    Value<String?> roleLabel = const Value.absent(),
    int? joinedAt,
  }) => CompetitionSquadMemberRow(
    id: id ?? this.id,
    competitionId: competitionId ?? this.competitionId,
    competitionParticipantId:
        competitionParticipantId ?? this.competitionParticipantId,
    playerId: playerId ?? this.playerId,
    roleLabel: roleLabel.present ? roleLabel.value : this.roleLabel,
    joinedAt: joinedAt ?? this.joinedAt,
  );
  CompetitionSquadMemberRow copyWithCompanion(
    CompetitionSquadMembersCompanion data,
  ) {
    return CompetitionSquadMemberRow(
      id: data.id.present ? data.id.value : this.id,
      competitionId: data.competitionId.present
          ? data.competitionId.value
          : this.competitionId,
      competitionParticipantId: data.competitionParticipantId.present
          ? data.competitionParticipantId.value
          : this.competitionParticipantId,
      playerId: data.playerId.present ? data.playerId.value : this.playerId,
      roleLabel: data.roleLabel.present ? data.roleLabel.value : this.roleLabel,
      joinedAt: data.joinedAt.present ? data.joinedAt.value : this.joinedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CompetitionSquadMemberRow(')
          ..write('id: $id, ')
          ..write('competitionId: $competitionId, ')
          ..write('competitionParticipantId: $competitionParticipantId, ')
          ..write('playerId: $playerId, ')
          ..write('roleLabel: $roleLabel, ')
          ..write('joinedAt: $joinedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    competitionId,
    competitionParticipantId,
    playerId,
    roleLabel,
    joinedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CompetitionSquadMemberRow &&
          other.id == this.id &&
          other.competitionId == this.competitionId &&
          other.competitionParticipantId == this.competitionParticipantId &&
          other.playerId == this.playerId &&
          other.roleLabel == this.roleLabel &&
          other.joinedAt == this.joinedAt);
}

class CompetitionSquadMembersCompanion
    extends UpdateCompanion<CompetitionSquadMemberRow> {
  final Value<String> id;
  final Value<String> competitionId;
  final Value<String> competitionParticipantId;
  final Value<String> playerId;
  final Value<String?> roleLabel;
  final Value<int> joinedAt;
  final Value<int> rowid;
  const CompetitionSquadMembersCompanion({
    this.id = const Value.absent(),
    this.competitionId = const Value.absent(),
    this.competitionParticipantId = const Value.absent(),
    this.playerId = const Value.absent(),
    this.roleLabel = const Value.absent(),
    this.joinedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CompetitionSquadMembersCompanion.insert({
    required String id,
    required String competitionId,
    required String competitionParticipantId,
    required String playerId,
    this.roleLabel = const Value.absent(),
    required int joinedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       competitionId = Value(competitionId),
       competitionParticipantId = Value(competitionParticipantId),
       playerId = Value(playerId),
       joinedAt = Value(joinedAt);
  static Insertable<CompetitionSquadMemberRow> custom({
    Expression<String>? id,
    Expression<String>? competitionId,
    Expression<String>? competitionParticipantId,
    Expression<String>? playerId,
    Expression<String>? roleLabel,
    Expression<int>? joinedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (competitionId != null) 'competition_id': competitionId,
      if (competitionParticipantId != null)
        'competition_participant_id': competitionParticipantId,
      if (playerId != null) 'player_id': playerId,
      if (roleLabel != null) 'role_label': roleLabel,
      if (joinedAt != null) 'joined_at': joinedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CompetitionSquadMembersCompanion copyWith({
    Value<String>? id,
    Value<String>? competitionId,
    Value<String>? competitionParticipantId,
    Value<String>? playerId,
    Value<String?>? roleLabel,
    Value<int>? joinedAt,
    Value<int>? rowid,
  }) {
    return CompetitionSquadMembersCompanion(
      id: id ?? this.id,
      competitionId: competitionId ?? this.competitionId,
      competitionParticipantId:
          competitionParticipantId ?? this.competitionParticipantId,
      playerId: playerId ?? this.playerId,
      roleLabel: roleLabel ?? this.roleLabel,
      joinedAt: joinedAt ?? this.joinedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (competitionId.present) {
      map['competition_id'] = Variable<String>(competitionId.value);
    }
    if (competitionParticipantId.present) {
      map['competition_participant_id'] = Variable<String>(
        competitionParticipantId.value,
      );
    }
    if (playerId.present) {
      map['player_id'] = Variable<String>(playerId.value);
    }
    if (roleLabel.present) {
      map['role_label'] = Variable<String>(roleLabel.value);
    }
    if (joinedAt.present) {
      map['joined_at'] = Variable<int>(joinedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CompetitionSquadMembersCompanion(')
          ..write('id: $id, ')
          ..write('competitionId: $competitionId, ')
          ..write('competitionParticipantId: $competitionParticipantId, ')
          ..write('playerId: $playerId, ')
          ..write('roleLabel: $roleLabel, ')
          ..write('joinedAt: $joinedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MatchesTable extends Matches with TableInfo<$MatchesTable, MatchRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MatchesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _competitionIdMeta = const VerificationMeta(
    'competitionId',
  );
  @override
  late final GeneratedColumn<String> competitionId = GeneratedColumn<String>(
    'competition_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES competitions (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _stageMeta = const VerificationMeta('stage');
  @override
  late final GeneratedColumn<String> stage = GeneratedColumn<String>(
    'stage',
    aliasedName,
    false,
    check: () => stage.isIn([
      'league',
      'group',
      'play_in',
      'round_of_16',
      'quarter_final',
      'semi_final',
      'final',
    ]),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _roundNumberMeta = const VerificationMeta(
    'roundNumber',
  );
  @override
  late final GeneratedColumn<int> roundNumber = GeneratedColumn<int>(
    'round_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _matchLabelMeta = const VerificationMeta(
    'matchLabel',
  );
  @override
  late final GeneratedColumn<String> matchLabel = GeneratedColumn<String>(
    'match_label',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _venueLabelMeta = const VerificationMeta(
    'venueLabel',
  );
  @override
  late final GeneratedColumn<String> venueLabel = GeneratedColumn<String>(
    'venue_label',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bracketSlotMeta = const VerificationMeta(
    'bracketSlot',
  );
  @override
  late final GeneratedColumn<int> bracketSlot = GeneratedColumn<int>(
    'bracket_slot',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _feederMatch1IdMeta = const VerificationMeta(
    'feederMatch1Id',
  );
  @override
  late final GeneratedColumn<String> feederMatch1Id = GeneratedColumn<String>(
    'feeder_match1_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _feederMatch2IdMeta = const VerificationMeta(
    'feederMatch2Id',
  );
  @override
  late final GeneratedColumn<String> feederMatch2Id = GeneratedColumn<String>(
    'feeder_match2_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    check: () => status.isIn([
      'scheduled',
      'in_progress',
      'completed',
      'cancelled',
      'voided',
    ]),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _scheduledAtMeta = const VerificationMeta(
    'scheduledAt',
  );
  @override
  late final GeneratedColumn<int> scheduledAt = GeneratedColumn<int>(
    'scheduled_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _playedAtMeta = const VerificationMeta(
    'playedAt',
  );
  @override
  late final GeneratedColumn<int> playedAt = GeneratedColumn<int>(
    'played_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    competitionId,
    stage,
    roundNumber,
    matchLabel,
    venueLabel,
    bracketSlot,
    feederMatch1Id,
    feederMatch2Id,
    status,
    scheduledAt,
    playedAt,
    notes,
    version,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'matches';
  @override
  VerificationContext validateIntegrity(
    Insertable<MatchRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('competition_id')) {
      context.handle(
        _competitionIdMeta,
        competitionId.isAcceptableOrUnknown(
          data['competition_id']!,
          _competitionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_competitionIdMeta);
    }
    if (data.containsKey('stage')) {
      context.handle(
        _stageMeta,
        stage.isAcceptableOrUnknown(data['stage']!, _stageMeta),
      );
    } else if (isInserting) {
      context.missing(_stageMeta);
    }
    if (data.containsKey('round_number')) {
      context.handle(
        _roundNumberMeta,
        roundNumber.isAcceptableOrUnknown(
          data['round_number']!,
          _roundNumberMeta,
        ),
      );
    }
    if (data.containsKey('match_label')) {
      context.handle(
        _matchLabelMeta,
        matchLabel.isAcceptableOrUnknown(data['match_label']!, _matchLabelMeta),
      );
    }
    if (data.containsKey('venue_label')) {
      context.handle(
        _venueLabelMeta,
        venueLabel.isAcceptableOrUnknown(data['venue_label']!, _venueLabelMeta),
      );
    }
    if (data.containsKey('bracket_slot')) {
      context.handle(
        _bracketSlotMeta,
        bracketSlot.isAcceptableOrUnknown(
          data['bracket_slot']!,
          _bracketSlotMeta,
        ),
      );
    }
    if (data.containsKey('feeder_match1_id')) {
      context.handle(
        _feederMatch1IdMeta,
        feederMatch1Id.isAcceptableOrUnknown(
          data['feeder_match1_id']!,
          _feederMatch1IdMeta,
        ),
      );
    }
    if (data.containsKey('feeder_match2_id')) {
      context.handle(
        _feederMatch2IdMeta,
        feederMatch2Id.isAcceptableOrUnknown(
          data['feeder_match2_id']!,
          _feederMatch2IdMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('scheduled_at')) {
      context.handle(
        _scheduledAtMeta,
        scheduledAt.isAcceptableOrUnknown(
          data['scheduled_at']!,
          _scheduledAtMeta,
        ),
      );
    }
    if (data.containsKey('played_at')) {
      context.handle(
        _playedAtMeta,
        playedAt.isAcceptableOrUnknown(data['played_at']!, _playedAtMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MatchRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MatchRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      competitionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}competition_id'],
      )!,
      stage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}stage'],
      )!,
      roundNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}round_number'],
      )!,
      matchLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}match_label'],
      ),
      venueLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}venue_label'],
      ),
      bracketSlot: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bracket_slot'],
      ),
      feederMatch1Id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}feeder_match1_id'],
      ),
      feederMatch2Id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}feeder_match2_id'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      scheduledAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}scheduled_at'],
      ),
      playedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}played_at'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $MatchesTable createAlias(String alias) {
    return $MatchesTable(attachedDatabase, alias);
  }
}

class MatchRow extends DataClass implements Insertable<MatchRow> {
  final String id;
  final String competitionId;
  final String stage;
  final int roundNumber;
  final String? matchLabel;
  final String? venueLabel;
  final int? bracketSlot;
  final String? feederMatch1Id;
  final String? feederMatch2Id;
  final String status;
  final int? scheduledAt;
  final int? playedAt;
  final String? notes;
  final int version;
  final int createdAt;
  final int updatedAt;
  const MatchRow({
    required this.id,
    required this.competitionId,
    required this.stage,
    required this.roundNumber,
    this.matchLabel,
    this.venueLabel,
    this.bracketSlot,
    this.feederMatch1Id,
    this.feederMatch2Id,
    required this.status,
    this.scheduledAt,
    this.playedAt,
    this.notes,
    required this.version,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['competition_id'] = Variable<String>(competitionId);
    map['stage'] = Variable<String>(stage);
    map['round_number'] = Variable<int>(roundNumber);
    if (!nullToAbsent || matchLabel != null) {
      map['match_label'] = Variable<String>(matchLabel);
    }
    if (!nullToAbsent || venueLabel != null) {
      map['venue_label'] = Variable<String>(venueLabel);
    }
    if (!nullToAbsent || bracketSlot != null) {
      map['bracket_slot'] = Variable<int>(bracketSlot);
    }
    if (!nullToAbsent || feederMatch1Id != null) {
      map['feeder_match1_id'] = Variable<String>(feederMatch1Id);
    }
    if (!nullToAbsent || feederMatch2Id != null) {
      map['feeder_match2_id'] = Variable<String>(feederMatch2Id);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || scheduledAt != null) {
      map['scheduled_at'] = Variable<int>(scheduledAt);
    }
    if (!nullToAbsent || playedAt != null) {
      map['played_at'] = Variable<int>(playedAt);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['version'] = Variable<int>(version);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  MatchesCompanion toCompanion(bool nullToAbsent) {
    return MatchesCompanion(
      id: Value(id),
      competitionId: Value(competitionId),
      stage: Value(stage),
      roundNumber: Value(roundNumber),
      matchLabel: matchLabel == null && nullToAbsent
          ? const Value.absent()
          : Value(matchLabel),
      venueLabel: venueLabel == null && nullToAbsent
          ? const Value.absent()
          : Value(venueLabel),
      bracketSlot: bracketSlot == null && nullToAbsent
          ? const Value.absent()
          : Value(bracketSlot),
      feederMatch1Id: feederMatch1Id == null && nullToAbsent
          ? const Value.absent()
          : Value(feederMatch1Id),
      feederMatch2Id: feederMatch2Id == null && nullToAbsent
          ? const Value.absent()
          : Value(feederMatch2Id),
      status: Value(status),
      scheduledAt: scheduledAt == null && nullToAbsent
          ? const Value.absent()
          : Value(scheduledAt),
      playedAt: playedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(playedAt),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      version: Value(version),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory MatchRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MatchRow(
      id: serializer.fromJson<String>(json['id']),
      competitionId: serializer.fromJson<String>(json['competitionId']),
      stage: serializer.fromJson<String>(json['stage']),
      roundNumber: serializer.fromJson<int>(json['roundNumber']),
      matchLabel: serializer.fromJson<String?>(json['matchLabel']),
      venueLabel: serializer.fromJson<String?>(json['venueLabel']),
      bracketSlot: serializer.fromJson<int?>(json['bracketSlot']),
      feederMatch1Id: serializer.fromJson<String?>(json['feederMatch1Id']),
      feederMatch2Id: serializer.fromJson<String?>(json['feederMatch2Id']),
      status: serializer.fromJson<String>(json['status']),
      scheduledAt: serializer.fromJson<int?>(json['scheduledAt']),
      playedAt: serializer.fromJson<int?>(json['playedAt']),
      notes: serializer.fromJson<String?>(json['notes']),
      version: serializer.fromJson<int>(json['version']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'competitionId': serializer.toJson<String>(competitionId),
      'stage': serializer.toJson<String>(stage),
      'roundNumber': serializer.toJson<int>(roundNumber),
      'matchLabel': serializer.toJson<String?>(matchLabel),
      'venueLabel': serializer.toJson<String?>(venueLabel),
      'bracketSlot': serializer.toJson<int?>(bracketSlot),
      'feederMatch1Id': serializer.toJson<String?>(feederMatch1Id),
      'feederMatch2Id': serializer.toJson<String?>(feederMatch2Id),
      'status': serializer.toJson<String>(status),
      'scheduledAt': serializer.toJson<int?>(scheduledAt),
      'playedAt': serializer.toJson<int?>(playedAt),
      'notes': serializer.toJson<String?>(notes),
      'version': serializer.toJson<int>(version),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  MatchRow copyWith({
    String? id,
    String? competitionId,
    String? stage,
    int? roundNumber,
    Value<String?> matchLabel = const Value.absent(),
    Value<String?> venueLabel = const Value.absent(),
    Value<int?> bracketSlot = const Value.absent(),
    Value<String?> feederMatch1Id = const Value.absent(),
    Value<String?> feederMatch2Id = const Value.absent(),
    String? status,
    Value<int?> scheduledAt = const Value.absent(),
    Value<int?> playedAt = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    int? version,
    int? createdAt,
    int? updatedAt,
  }) => MatchRow(
    id: id ?? this.id,
    competitionId: competitionId ?? this.competitionId,
    stage: stage ?? this.stage,
    roundNumber: roundNumber ?? this.roundNumber,
    matchLabel: matchLabel.present ? matchLabel.value : this.matchLabel,
    venueLabel: venueLabel.present ? venueLabel.value : this.venueLabel,
    bracketSlot: bracketSlot.present ? bracketSlot.value : this.bracketSlot,
    feederMatch1Id: feederMatch1Id.present
        ? feederMatch1Id.value
        : this.feederMatch1Id,
    feederMatch2Id: feederMatch2Id.present
        ? feederMatch2Id.value
        : this.feederMatch2Id,
    status: status ?? this.status,
    scheduledAt: scheduledAt.present ? scheduledAt.value : this.scheduledAt,
    playedAt: playedAt.present ? playedAt.value : this.playedAt,
    notes: notes.present ? notes.value : this.notes,
    version: version ?? this.version,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  MatchRow copyWithCompanion(MatchesCompanion data) {
    return MatchRow(
      id: data.id.present ? data.id.value : this.id,
      competitionId: data.competitionId.present
          ? data.competitionId.value
          : this.competitionId,
      stage: data.stage.present ? data.stage.value : this.stage,
      roundNumber: data.roundNumber.present
          ? data.roundNumber.value
          : this.roundNumber,
      matchLabel: data.matchLabel.present
          ? data.matchLabel.value
          : this.matchLabel,
      venueLabel: data.venueLabel.present
          ? data.venueLabel.value
          : this.venueLabel,
      bracketSlot: data.bracketSlot.present
          ? data.bracketSlot.value
          : this.bracketSlot,
      feederMatch1Id: data.feederMatch1Id.present
          ? data.feederMatch1Id.value
          : this.feederMatch1Id,
      feederMatch2Id: data.feederMatch2Id.present
          ? data.feederMatch2Id.value
          : this.feederMatch2Id,
      status: data.status.present ? data.status.value : this.status,
      scheduledAt: data.scheduledAt.present
          ? data.scheduledAt.value
          : this.scheduledAt,
      playedAt: data.playedAt.present ? data.playedAt.value : this.playedAt,
      notes: data.notes.present ? data.notes.value : this.notes,
      version: data.version.present ? data.version.value : this.version,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MatchRow(')
          ..write('id: $id, ')
          ..write('competitionId: $competitionId, ')
          ..write('stage: $stage, ')
          ..write('roundNumber: $roundNumber, ')
          ..write('matchLabel: $matchLabel, ')
          ..write('venueLabel: $venueLabel, ')
          ..write('bracketSlot: $bracketSlot, ')
          ..write('feederMatch1Id: $feederMatch1Id, ')
          ..write('feederMatch2Id: $feederMatch2Id, ')
          ..write('status: $status, ')
          ..write('scheduledAt: $scheduledAt, ')
          ..write('playedAt: $playedAt, ')
          ..write('notes: $notes, ')
          ..write('version: $version, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    competitionId,
    stage,
    roundNumber,
    matchLabel,
    venueLabel,
    bracketSlot,
    feederMatch1Id,
    feederMatch2Id,
    status,
    scheduledAt,
    playedAt,
    notes,
    version,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MatchRow &&
          other.id == this.id &&
          other.competitionId == this.competitionId &&
          other.stage == this.stage &&
          other.roundNumber == this.roundNumber &&
          other.matchLabel == this.matchLabel &&
          other.venueLabel == this.venueLabel &&
          other.bracketSlot == this.bracketSlot &&
          other.feederMatch1Id == this.feederMatch1Id &&
          other.feederMatch2Id == this.feederMatch2Id &&
          other.status == this.status &&
          other.scheduledAt == this.scheduledAt &&
          other.playedAt == this.playedAt &&
          other.notes == this.notes &&
          other.version == this.version &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class MatchesCompanion extends UpdateCompanion<MatchRow> {
  final Value<String> id;
  final Value<String> competitionId;
  final Value<String> stage;
  final Value<int> roundNumber;
  final Value<String?> matchLabel;
  final Value<String?> venueLabel;
  final Value<int?> bracketSlot;
  final Value<String?> feederMatch1Id;
  final Value<String?> feederMatch2Id;
  final Value<String> status;
  final Value<int?> scheduledAt;
  final Value<int?> playedAt;
  final Value<String?> notes;
  final Value<int> version;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const MatchesCompanion({
    this.id = const Value.absent(),
    this.competitionId = const Value.absent(),
    this.stage = const Value.absent(),
    this.roundNumber = const Value.absent(),
    this.matchLabel = const Value.absent(),
    this.venueLabel = const Value.absent(),
    this.bracketSlot = const Value.absent(),
    this.feederMatch1Id = const Value.absent(),
    this.feederMatch2Id = const Value.absent(),
    this.status = const Value.absent(),
    this.scheduledAt = const Value.absent(),
    this.playedAt = const Value.absent(),
    this.notes = const Value.absent(),
    this.version = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MatchesCompanion.insert({
    required String id,
    required String competitionId,
    required String stage,
    this.roundNumber = const Value.absent(),
    this.matchLabel = const Value.absent(),
    this.venueLabel = const Value.absent(),
    this.bracketSlot = const Value.absent(),
    this.feederMatch1Id = const Value.absent(),
    this.feederMatch2Id = const Value.absent(),
    required String status,
    this.scheduledAt = const Value.absent(),
    this.playedAt = const Value.absent(),
    this.notes = const Value.absent(),
    this.version = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       competitionId = Value(competitionId),
       stage = Value(stage),
       status = Value(status),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<MatchRow> custom({
    Expression<String>? id,
    Expression<String>? competitionId,
    Expression<String>? stage,
    Expression<int>? roundNumber,
    Expression<String>? matchLabel,
    Expression<String>? venueLabel,
    Expression<int>? bracketSlot,
    Expression<String>? feederMatch1Id,
    Expression<String>? feederMatch2Id,
    Expression<String>? status,
    Expression<int>? scheduledAt,
    Expression<int>? playedAt,
    Expression<String>? notes,
    Expression<int>? version,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (competitionId != null) 'competition_id': competitionId,
      if (stage != null) 'stage': stage,
      if (roundNumber != null) 'round_number': roundNumber,
      if (matchLabel != null) 'match_label': matchLabel,
      if (venueLabel != null) 'venue_label': venueLabel,
      if (bracketSlot != null) 'bracket_slot': bracketSlot,
      if (feederMatch1Id != null) 'feeder_match1_id': feederMatch1Id,
      if (feederMatch2Id != null) 'feeder_match2_id': feederMatch2Id,
      if (status != null) 'status': status,
      if (scheduledAt != null) 'scheduled_at': scheduledAt,
      if (playedAt != null) 'played_at': playedAt,
      if (notes != null) 'notes': notes,
      if (version != null) 'version': version,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MatchesCompanion copyWith({
    Value<String>? id,
    Value<String>? competitionId,
    Value<String>? stage,
    Value<int>? roundNumber,
    Value<String?>? matchLabel,
    Value<String?>? venueLabel,
    Value<int?>? bracketSlot,
    Value<String?>? feederMatch1Id,
    Value<String?>? feederMatch2Id,
    Value<String>? status,
    Value<int?>? scheduledAt,
    Value<int?>? playedAt,
    Value<String?>? notes,
    Value<int>? version,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return MatchesCompanion(
      id: id ?? this.id,
      competitionId: competitionId ?? this.competitionId,
      stage: stage ?? this.stage,
      roundNumber: roundNumber ?? this.roundNumber,
      matchLabel: matchLabel ?? this.matchLabel,
      venueLabel: venueLabel ?? this.venueLabel,
      bracketSlot: bracketSlot ?? this.bracketSlot,
      feederMatch1Id: feederMatch1Id ?? this.feederMatch1Id,
      feederMatch2Id: feederMatch2Id ?? this.feederMatch2Id,
      status: status ?? this.status,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      playedAt: playedAt ?? this.playedAt,
      notes: notes ?? this.notes,
      version: version ?? this.version,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (competitionId.present) {
      map['competition_id'] = Variable<String>(competitionId.value);
    }
    if (stage.present) {
      map['stage'] = Variable<String>(stage.value);
    }
    if (roundNumber.present) {
      map['round_number'] = Variable<int>(roundNumber.value);
    }
    if (matchLabel.present) {
      map['match_label'] = Variable<String>(matchLabel.value);
    }
    if (venueLabel.present) {
      map['venue_label'] = Variable<String>(venueLabel.value);
    }
    if (bracketSlot.present) {
      map['bracket_slot'] = Variable<int>(bracketSlot.value);
    }
    if (feederMatch1Id.present) {
      map['feeder_match1_id'] = Variable<String>(feederMatch1Id.value);
    }
    if (feederMatch2Id.present) {
      map['feeder_match2_id'] = Variable<String>(feederMatch2Id.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (scheduledAt.present) {
      map['scheduled_at'] = Variable<int>(scheduledAt.value);
    }
    if (playedAt.present) {
      map['played_at'] = Variable<int>(playedAt.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MatchesCompanion(')
          ..write('id: $id, ')
          ..write('competitionId: $competitionId, ')
          ..write('stage: $stage, ')
          ..write('roundNumber: $roundNumber, ')
          ..write('matchLabel: $matchLabel, ')
          ..write('venueLabel: $venueLabel, ')
          ..write('bracketSlot: $bracketSlot, ')
          ..write('feederMatch1Id: $feederMatch1Id, ')
          ..write('feederMatch2Id: $feederMatch2Id, ')
          ..write('status: $status, ')
          ..write('scheduledAt: $scheduledAt, ')
          ..write('playedAt: $playedAt, ')
          ..write('notes: $notes, ')
          ..write('version: $version, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MatchParticipantsTable extends MatchParticipants
    with TableInfo<$MatchParticipantsTable, MatchParticipantRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MatchParticipantsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _matchIdMeta = const VerificationMeta(
    'matchId',
  );
  @override
  late final GeneratedColumn<String> matchId = GeneratedColumn<String>(
    'match_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES matches (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _competitionParticipantIdMeta =
      const VerificationMeta('competitionParticipantId');
  @override
  late final GeneratedColumn<String> competitionParticipantId =
      GeneratedColumn<String>(
        'competition_participant_id',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES competition_participants (id) ON DELETE RESTRICT',
        ),
      );
  static const VerificationMeta _slotMeta = const VerificationMeta('slot');
  @override
  late final GeneratedColumn<int> slot = GeneratedColumn<int>(
    'slot',
    aliasedName,
    false,
    check: () => ComparableExpr(slot).isBiggerOrEqualValue(1),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _outcomeMeta = const VerificationMeta(
    'outcome',
  );
  @override
  late final GeneratedColumn<String> outcome = GeneratedColumn<String>(
    'outcome',
    aliasedName,
    true,
    check: () => outcome.isNull() | outcome.isIn(['win', 'draw', 'loss']),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pointsAwardedMeta = const VerificationMeta(
    'pointsAwarded',
  );
  @override
  late final GeneratedColumn<double> pointsAwarded = GeneratedColumn<double>(
    'points_awarded',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    matchId,
    competitionParticipantId,
    slot,
    outcome,
    pointsAwarded,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'match_participants';
  @override
  VerificationContext validateIntegrity(
    Insertable<MatchParticipantRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('match_id')) {
      context.handle(
        _matchIdMeta,
        matchId.isAcceptableOrUnknown(data['match_id']!, _matchIdMeta),
      );
    } else if (isInserting) {
      context.missing(_matchIdMeta);
    }
    if (data.containsKey('competition_participant_id')) {
      context.handle(
        _competitionParticipantIdMeta,
        competitionParticipantId.isAcceptableOrUnknown(
          data['competition_participant_id']!,
          _competitionParticipantIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_competitionParticipantIdMeta);
    }
    if (data.containsKey('slot')) {
      context.handle(
        _slotMeta,
        slot.isAcceptableOrUnknown(data['slot']!, _slotMeta),
      );
    } else if (isInserting) {
      context.missing(_slotMeta);
    }
    if (data.containsKey('outcome')) {
      context.handle(
        _outcomeMeta,
        outcome.isAcceptableOrUnknown(data['outcome']!, _outcomeMeta),
      );
    }
    if (data.containsKey('points_awarded')) {
      context.handle(
        _pointsAwardedMeta,
        pointsAwarded.isAcceptableOrUnknown(
          data['points_awarded']!,
          _pointsAwardedMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {matchId, competitionParticipantId},
    {matchId, slot},
  ];
  @override
  MatchParticipantRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MatchParticipantRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      matchId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}match_id'],
      )!,
      competitionParticipantId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}competition_participant_id'],
      )!,
      slot: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}slot'],
      )!,
      outcome: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}outcome'],
      ),
      pointsAwarded: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}points_awarded'],
      ),
    );
  }

  @override
  $MatchParticipantsTable createAlias(String alias) {
    return $MatchParticipantsTable(attachedDatabase, alias);
  }
}

class MatchParticipantRow extends DataClass
    implements Insertable<MatchParticipantRow> {
  final String id;
  final String matchId;
  final String competitionParticipantId;
  final int slot;
  final String? outcome;
  final double? pointsAwarded;
  const MatchParticipantRow({
    required this.id,
    required this.matchId,
    required this.competitionParticipantId,
    required this.slot,
    this.outcome,
    this.pointsAwarded,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['match_id'] = Variable<String>(matchId);
    map['competition_participant_id'] = Variable<String>(
      competitionParticipantId,
    );
    map['slot'] = Variable<int>(slot);
    if (!nullToAbsent || outcome != null) {
      map['outcome'] = Variable<String>(outcome);
    }
    if (!nullToAbsent || pointsAwarded != null) {
      map['points_awarded'] = Variable<double>(pointsAwarded);
    }
    return map;
  }

  MatchParticipantsCompanion toCompanion(bool nullToAbsent) {
    return MatchParticipantsCompanion(
      id: Value(id),
      matchId: Value(matchId),
      competitionParticipantId: Value(competitionParticipantId),
      slot: Value(slot),
      outcome: outcome == null && nullToAbsent
          ? const Value.absent()
          : Value(outcome),
      pointsAwarded: pointsAwarded == null && nullToAbsent
          ? const Value.absent()
          : Value(pointsAwarded),
    );
  }

  factory MatchParticipantRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MatchParticipantRow(
      id: serializer.fromJson<String>(json['id']),
      matchId: serializer.fromJson<String>(json['matchId']),
      competitionParticipantId: serializer.fromJson<String>(
        json['competitionParticipantId'],
      ),
      slot: serializer.fromJson<int>(json['slot']),
      outcome: serializer.fromJson<String?>(json['outcome']),
      pointsAwarded: serializer.fromJson<double?>(json['pointsAwarded']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'matchId': serializer.toJson<String>(matchId),
      'competitionParticipantId': serializer.toJson<String>(
        competitionParticipantId,
      ),
      'slot': serializer.toJson<int>(slot),
      'outcome': serializer.toJson<String?>(outcome),
      'pointsAwarded': serializer.toJson<double?>(pointsAwarded),
    };
  }

  MatchParticipantRow copyWith({
    String? id,
    String? matchId,
    String? competitionParticipantId,
    int? slot,
    Value<String?> outcome = const Value.absent(),
    Value<double?> pointsAwarded = const Value.absent(),
  }) => MatchParticipantRow(
    id: id ?? this.id,
    matchId: matchId ?? this.matchId,
    competitionParticipantId:
        competitionParticipantId ?? this.competitionParticipantId,
    slot: slot ?? this.slot,
    outcome: outcome.present ? outcome.value : this.outcome,
    pointsAwarded: pointsAwarded.present
        ? pointsAwarded.value
        : this.pointsAwarded,
  );
  MatchParticipantRow copyWithCompanion(MatchParticipantsCompanion data) {
    return MatchParticipantRow(
      id: data.id.present ? data.id.value : this.id,
      matchId: data.matchId.present ? data.matchId.value : this.matchId,
      competitionParticipantId: data.competitionParticipantId.present
          ? data.competitionParticipantId.value
          : this.competitionParticipantId,
      slot: data.slot.present ? data.slot.value : this.slot,
      outcome: data.outcome.present ? data.outcome.value : this.outcome,
      pointsAwarded: data.pointsAwarded.present
          ? data.pointsAwarded.value
          : this.pointsAwarded,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MatchParticipantRow(')
          ..write('id: $id, ')
          ..write('matchId: $matchId, ')
          ..write('competitionParticipantId: $competitionParticipantId, ')
          ..write('slot: $slot, ')
          ..write('outcome: $outcome, ')
          ..write('pointsAwarded: $pointsAwarded')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    matchId,
    competitionParticipantId,
    slot,
    outcome,
    pointsAwarded,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MatchParticipantRow &&
          other.id == this.id &&
          other.matchId == this.matchId &&
          other.competitionParticipantId == this.competitionParticipantId &&
          other.slot == this.slot &&
          other.outcome == this.outcome &&
          other.pointsAwarded == this.pointsAwarded);
}

class MatchParticipantsCompanion extends UpdateCompanion<MatchParticipantRow> {
  final Value<String> id;
  final Value<String> matchId;
  final Value<String> competitionParticipantId;
  final Value<int> slot;
  final Value<String?> outcome;
  final Value<double?> pointsAwarded;
  final Value<int> rowid;
  const MatchParticipantsCompanion({
    this.id = const Value.absent(),
    this.matchId = const Value.absent(),
    this.competitionParticipantId = const Value.absent(),
    this.slot = const Value.absent(),
    this.outcome = const Value.absent(),
    this.pointsAwarded = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MatchParticipantsCompanion.insert({
    required String id,
    required String matchId,
    required String competitionParticipantId,
    required int slot,
    this.outcome = const Value.absent(),
    this.pointsAwarded = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       matchId = Value(matchId),
       competitionParticipantId = Value(competitionParticipantId),
       slot = Value(slot);
  static Insertable<MatchParticipantRow> custom({
    Expression<String>? id,
    Expression<String>? matchId,
    Expression<String>? competitionParticipantId,
    Expression<int>? slot,
    Expression<String>? outcome,
    Expression<double>? pointsAwarded,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (matchId != null) 'match_id': matchId,
      if (competitionParticipantId != null)
        'competition_participant_id': competitionParticipantId,
      if (slot != null) 'slot': slot,
      if (outcome != null) 'outcome': outcome,
      if (pointsAwarded != null) 'points_awarded': pointsAwarded,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MatchParticipantsCompanion copyWith({
    Value<String>? id,
    Value<String>? matchId,
    Value<String>? competitionParticipantId,
    Value<int>? slot,
    Value<String?>? outcome,
    Value<double?>? pointsAwarded,
    Value<int>? rowid,
  }) {
    return MatchParticipantsCompanion(
      id: id ?? this.id,
      matchId: matchId ?? this.matchId,
      competitionParticipantId:
          competitionParticipantId ?? this.competitionParticipantId,
      slot: slot ?? this.slot,
      outcome: outcome ?? this.outcome,
      pointsAwarded: pointsAwarded ?? this.pointsAwarded,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (matchId.present) {
      map['match_id'] = Variable<String>(matchId.value);
    }
    if (competitionParticipantId.present) {
      map['competition_participant_id'] = Variable<String>(
        competitionParticipantId.value,
      );
    }
    if (slot.present) {
      map['slot'] = Variable<int>(slot.value);
    }
    if (outcome.present) {
      map['outcome'] = Variable<String>(outcome.value);
    }
    if (pointsAwarded.present) {
      map['points_awarded'] = Variable<double>(pointsAwarded.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MatchParticipantsCompanion(')
          ..write('id: $id, ')
          ..write('matchId: $matchId, ')
          ..write('competitionParticipantId: $competitionParticipantId, ')
          ..write('slot: $slot, ')
          ..write('outcome: $outcome, ')
          ..write('pointsAwarded: $pointsAwarded, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MatchGoalEventsTable extends MatchGoalEvents
    with TableInfo<$MatchGoalEventsTable, MatchGoalEventRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MatchGoalEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _matchIdMeta = const VerificationMeta(
    'matchId',
  );
  @override
  late final GeneratedColumn<String> matchId = GeneratedColumn<String>(
    'match_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES matches (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _competitionIdMeta = const VerificationMeta(
    'competitionId',
  );
  @override
  late final GeneratedColumn<String> competitionId = GeneratedColumn<String>(
    'competition_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES competitions (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _competitionParticipantIdMeta =
      const VerificationMeta('competitionParticipantId');
  @override
  late final GeneratedColumn<String> competitionParticipantId =
      GeneratedColumn<String>(
        'competition_participant_id',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES competition_participants (id) ON DELETE CASCADE',
        ),
      );
  static const VerificationMeta _scorerPlayerIdMeta = const VerificationMeta(
    'scorerPlayerId',
  );
  @override
  late final GeneratedColumn<String> scorerPlayerId = GeneratedColumn<String>(
    'scorer_player_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES players (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _goalsMeta = const VerificationMeta('goals');
  @override
  late final GeneratedColumn<int> goals = GeneratedColumn<int>(
    'goals',
    aliasedName,
    false,
    check: () => ComparableExpr(goals).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _assistsMeta = const VerificationMeta(
    'assists',
  );
  @override
  late final GeneratedColumn<int> assists = GeneratedColumn<int>(
    'assists',
    aliasedName,
    false,
    check: () => ComparableExpr(assists).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    matchId,
    competitionId,
    competitionParticipantId,
    scorerPlayerId,
    goals,
    assists,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'match_goal_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<MatchGoalEventRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('match_id')) {
      context.handle(
        _matchIdMeta,
        matchId.isAcceptableOrUnknown(data['match_id']!, _matchIdMeta),
      );
    } else if (isInserting) {
      context.missing(_matchIdMeta);
    }
    if (data.containsKey('competition_id')) {
      context.handle(
        _competitionIdMeta,
        competitionId.isAcceptableOrUnknown(
          data['competition_id']!,
          _competitionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_competitionIdMeta);
    }
    if (data.containsKey('competition_participant_id')) {
      context.handle(
        _competitionParticipantIdMeta,
        competitionParticipantId.isAcceptableOrUnknown(
          data['competition_participant_id']!,
          _competitionParticipantIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_competitionParticipantIdMeta);
    }
    if (data.containsKey('scorer_player_id')) {
      context.handle(
        _scorerPlayerIdMeta,
        scorerPlayerId.isAcceptableOrUnknown(
          data['scorer_player_id']!,
          _scorerPlayerIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_scorerPlayerIdMeta);
    }
    if (data.containsKey('goals')) {
      context.handle(
        _goalsMeta,
        goals.isAcceptableOrUnknown(data['goals']!, _goalsMeta),
      );
    }
    if (data.containsKey('assists')) {
      context.handle(
        _assistsMeta,
        assists.isAcceptableOrUnknown(data['assists']!, _assistsMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {matchId, scorerPlayerId},
  ];
  @override
  MatchGoalEventRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MatchGoalEventRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      matchId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}match_id'],
      )!,
      competitionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}competition_id'],
      )!,
      competitionParticipantId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}competition_participant_id'],
      )!,
      scorerPlayerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scorer_player_id'],
      )!,
      goals: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}goals'],
      )!,
      assists: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}assists'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $MatchGoalEventsTable createAlias(String alias) {
    return $MatchGoalEventsTable(attachedDatabase, alias);
  }
}

class MatchGoalEventRow extends DataClass
    implements Insertable<MatchGoalEventRow> {
  final String id;
  final String matchId;
  final String competitionId;
  final String competitionParticipantId;
  final String scorerPlayerId;
  final int goals;
  final int assists;
  final int updatedAt;
  const MatchGoalEventRow({
    required this.id,
    required this.matchId,
    required this.competitionId,
    required this.competitionParticipantId,
    required this.scorerPlayerId,
    required this.goals,
    required this.assists,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['match_id'] = Variable<String>(matchId);
    map['competition_id'] = Variable<String>(competitionId);
    map['competition_participant_id'] = Variable<String>(
      competitionParticipantId,
    );
    map['scorer_player_id'] = Variable<String>(scorerPlayerId);
    map['goals'] = Variable<int>(goals);
    map['assists'] = Variable<int>(assists);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  MatchGoalEventsCompanion toCompanion(bool nullToAbsent) {
    return MatchGoalEventsCompanion(
      id: Value(id),
      matchId: Value(matchId),
      competitionId: Value(competitionId),
      competitionParticipantId: Value(competitionParticipantId),
      scorerPlayerId: Value(scorerPlayerId),
      goals: Value(goals),
      assists: Value(assists),
      updatedAt: Value(updatedAt),
    );
  }

  factory MatchGoalEventRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MatchGoalEventRow(
      id: serializer.fromJson<String>(json['id']),
      matchId: serializer.fromJson<String>(json['matchId']),
      competitionId: serializer.fromJson<String>(json['competitionId']),
      competitionParticipantId: serializer.fromJson<String>(
        json['competitionParticipantId'],
      ),
      scorerPlayerId: serializer.fromJson<String>(json['scorerPlayerId']),
      goals: serializer.fromJson<int>(json['goals']),
      assists: serializer.fromJson<int>(json['assists']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'matchId': serializer.toJson<String>(matchId),
      'competitionId': serializer.toJson<String>(competitionId),
      'competitionParticipantId': serializer.toJson<String>(
        competitionParticipantId,
      ),
      'scorerPlayerId': serializer.toJson<String>(scorerPlayerId),
      'goals': serializer.toJson<int>(goals),
      'assists': serializer.toJson<int>(assists),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  MatchGoalEventRow copyWith({
    String? id,
    String? matchId,
    String? competitionId,
    String? competitionParticipantId,
    String? scorerPlayerId,
    int? goals,
    int? assists,
    int? updatedAt,
  }) => MatchGoalEventRow(
    id: id ?? this.id,
    matchId: matchId ?? this.matchId,
    competitionId: competitionId ?? this.competitionId,
    competitionParticipantId:
        competitionParticipantId ?? this.competitionParticipantId,
    scorerPlayerId: scorerPlayerId ?? this.scorerPlayerId,
    goals: goals ?? this.goals,
    assists: assists ?? this.assists,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  MatchGoalEventRow copyWithCompanion(MatchGoalEventsCompanion data) {
    return MatchGoalEventRow(
      id: data.id.present ? data.id.value : this.id,
      matchId: data.matchId.present ? data.matchId.value : this.matchId,
      competitionId: data.competitionId.present
          ? data.competitionId.value
          : this.competitionId,
      competitionParticipantId: data.competitionParticipantId.present
          ? data.competitionParticipantId.value
          : this.competitionParticipantId,
      scorerPlayerId: data.scorerPlayerId.present
          ? data.scorerPlayerId.value
          : this.scorerPlayerId,
      goals: data.goals.present ? data.goals.value : this.goals,
      assists: data.assists.present ? data.assists.value : this.assists,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MatchGoalEventRow(')
          ..write('id: $id, ')
          ..write('matchId: $matchId, ')
          ..write('competitionId: $competitionId, ')
          ..write('competitionParticipantId: $competitionParticipantId, ')
          ..write('scorerPlayerId: $scorerPlayerId, ')
          ..write('goals: $goals, ')
          ..write('assists: $assists, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    matchId,
    competitionId,
    competitionParticipantId,
    scorerPlayerId,
    goals,
    assists,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MatchGoalEventRow &&
          other.id == this.id &&
          other.matchId == this.matchId &&
          other.competitionId == this.competitionId &&
          other.competitionParticipantId == this.competitionParticipantId &&
          other.scorerPlayerId == this.scorerPlayerId &&
          other.goals == this.goals &&
          other.assists == this.assists &&
          other.updatedAt == this.updatedAt);
}

class MatchGoalEventsCompanion extends UpdateCompanion<MatchGoalEventRow> {
  final Value<String> id;
  final Value<String> matchId;
  final Value<String> competitionId;
  final Value<String> competitionParticipantId;
  final Value<String> scorerPlayerId;
  final Value<int> goals;
  final Value<int> assists;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const MatchGoalEventsCompanion({
    this.id = const Value.absent(),
    this.matchId = const Value.absent(),
    this.competitionId = const Value.absent(),
    this.competitionParticipantId = const Value.absent(),
    this.scorerPlayerId = const Value.absent(),
    this.goals = const Value.absent(),
    this.assists = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MatchGoalEventsCompanion.insert({
    required String id,
    required String matchId,
    required String competitionId,
    required String competitionParticipantId,
    required String scorerPlayerId,
    this.goals = const Value.absent(),
    this.assists = const Value.absent(),
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       matchId = Value(matchId),
       competitionId = Value(competitionId),
       competitionParticipantId = Value(competitionParticipantId),
       scorerPlayerId = Value(scorerPlayerId),
       updatedAt = Value(updatedAt);
  static Insertable<MatchGoalEventRow> custom({
    Expression<String>? id,
    Expression<String>? matchId,
    Expression<String>? competitionId,
    Expression<String>? competitionParticipantId,
    Expression<String>? scorerPlayerId,
    Expression<int>? goals,
    Expression<int>? assists,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (matchId != null) 'match_id': matchId,
      if (competitionId != null) 'competition_id': competitionId,
      if (competitionParticipantId != null)
        'competition_participant_id': competitionParticipantId,
      if (scorerPlayerId != null) 'scorer_player_id': scorerPlayerId,
      if (goals != null) 'goals': goals,
      if (assists != null) 'assists': assists,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MatchGoalEventsCompanion copyWith({
    Value<String>? id,
    Value<String>? matchId,
    Value<String>? competitionId,
    Value<String>? competitionParticipantId,
    Value<String>? scorerPlayerId,
    Value<int>? goals,
    Value<int>? assists,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return MatchGoalEventsCompanion(
      id: id ?? this.id,
      matchId: matchId ?? this.matchId,
      competitionId: competitionId ?? this.competitionId,
      competitionParticipantId:
          competitionParticipantId ?? this.competitionParticipantId,
      scorerPlayerId: scorerPlayerId ?? this.scorerPlayerId,
      goals: goals ?? this.goals,
      assists: assists ?? this.assists,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (matchId.present) {
      map['match_id'] = Variable<String>(matchId.value);
    }
    if (competitionId.present) {
      map['competition_id'] = Variable<String>(competitionId.value);
    }
    if (competitionParticipantId.present) {
      map['competition_participant_id'] = Variable<String>(
        competitionParticipantId.value,
      );
    }
    if (scorerPlayerId.present) {
      map['scorer_player_id'] = Variable<String>(scorerPlayerId.value);
    }
    if (goals.present) {
      map['goals'] = Variable<int>(goals.value);
    }
    if (assists.present) {
      map['assists'] = Variable<int>(assists.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MatchGoalEventsCompanion(')
          ..write('id: $id, ')
          ..write('matchId: $matchId, ')
          ..write('competitionId: $competitionId, ')
          ..write('competitionParticipantId: $competitionParticipantId, ')
          ..write('scorerPlayerId: $scorerPlayerId, ')
          ..write('goals: $goals, ')
          ..write('assists: $assists, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FootballMatchDetailsTableTable extends FootballMatchDetailsTable
    with TableInfo<$FootballMatchDetailsTableTable, FootballMatchDetailRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FootballMatchDetailsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _matchIdMeta = const VerificationMeta(
    'matchId',
  );
  @override
  late final GeneratedColumn<String> matchId = GeneratedColumn<String>(
    'match_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES matches (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _side1GoalsMeta = const VerificationMeta(
    'side1Goals',
  );
  @override
  late final GeneratedColumn<int> side1Goals = GeneratedColumn<int>(
    'side1_goals',
    aliasedName,
    false,
    check: () => ComparableExpr(side1Goals).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _side2GoalsMeta = const VerificationMeta(
    'side2Goals',
  );
  @override
  late final GeneratedColumn<int> side2Goals = GeneratedColumn<int>(
    'side2_goals',
    aliasedName,
    false,
    check: () => ComparableExpr(side2Goals).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _periodLabelMeta = const VerificationMeta(
    'periodLabel',
  );
  @override
  late final GeneratedColumn<String> periodLabel = GeneratedColumn<String>(
    'period_label',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _minuteMarkMeta = const VerificationMeta(
    'minuteMark',
  );
  @override
  late final GeneratedColumn<int> minuteMark = GeneratedColumn<int>(
    'minute_mark',
    aliasedName,
    true,
    check: () =>
        minuteMark.isNull() |
        ComparableExpr(minuteMark).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _penaltiesSide1Meta = const VerificationMeta(
    'penaltiesSide1',
  );
  @override
  late final GeneratedColumn<int> penaltiesSide1 = GeneratedColumn<int>(
    'penalties_side1',
    aliasedName,
    true,
    check: () =>
        penaltiesSide1.isNull() |
        ComparableExpr(penaltiesSide1).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _penaltiesSide2Meta = const VerificationMeta(
    'penaltiesSide2',
  );
  @override
  late final GeneratedColumn<int> penaltiesSide2 = GeneratedColumn<int>(
    'penalties_side2',
    aliasedName,
    true,
    check: () =>
        penaltiesSide2.isNull() |
        ComparableExpr(penaltiesSide2).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    matchId,
    side1Goals,
    side2Goals,
    periodLabel,
    minuteMark,
    penaltiesSide1,
    penaltiesSide2,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'football_match_details';
  @override
  VerificationContext validateIntegrity(
    Insertable<FootballMatchDetailRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('match_id')) {
      context.handle(
        _matchIdMeta,
        matchId.isAcceptableOrUnknown(data['match_id']!, _matchIdMeta),
      );
    } else if (isInserting) {
      context.missing(_matchIdMeta);
    }
    if (data.containsKey('side1_goals')) {
      context.handle(
        _side1GoalsMeta,
        side1Goals.isAcceptableOrUnknown(data['side1_goals']!, _side1GoalsMeta),
      );
    }
    if (data.containsKey('side2_goals')) {
      context.handle(
        _side2GoalsMeta,
        side2Goals.isAcceptableOrUnknown(data['side2_goals']!, _side2GoalsMeta),
      );
    }
    if (data.containsKey('period_label')) {
      context.handle(
        _periodLabelMeta,
        periodLabel.isAcceptableOrUnknown(
          data['period_label']!,
          _periodLabelMeta,
        ),
      );
    }
    if (data.containsKey('minute_mark')) {
      context.handle(
        _minuteMarkMeta,
        minuteMark.isAcceptableOrUnknown(data['minute_mark']!, _minuteMarkMeta),
      );
    }
    if (data.containsKey('penalties_side1')) {
      context.handle(
        _penaltiesSide1Meta,
        penaltiesSide1.isAcceptableOrUnknown(
          data['penalties_side1']!,
          _penaltiesSide1Meta,
        ),
      );
    }
    if (data.containsKey('penalties_side2')) {
      context.handle(
        _penaltiesSide2Meta,
        penaltiesSide2.isAcceptableOrUnknown(
          data['penalties_side2']!,
          _penaltiesSide2Meta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {matchId};
  @override
  FootballMatchDetailRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FootballMatchDetailRow(
      matchId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}match_id'],
      )!,
      side1Goals: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}side1_goals'],
      )!,
      side2Goals: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}side2_goals'],
      )!,
      periodLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}period_label'],
      ),
      minuteMark: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}minute_mark'],
      ),
      penaltiesSide1: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}penalties_side1'],
      ),
      penaltiesSide2: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}penalties_side2'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $FootballMatchDetailsTableTable createAlias(String alias) {
    return $FootballMatchDetailsTableTable(attachedDatabase, alias);
  }
}

class FootballMatchDetailRow extends DataClass
    implements Insertable<FootballMatchDetailRow> {
  final String matchId;
  final int side1Goals;
  final int side2Goals;
  final String? periodLabel;
  final int? minuteMark;
  final int? penaltiesSide1;
  final int? penaltiesSide2;
  final int updatedAt;
  const FootballMatchDetailRow({
    required this.matchId,
    required this.side1Goals,
    required this.side2Goals,
    this.periodLabel,
    this.minuteMark,
    this.penaltiesSide1,
    this.penaltiesSide2,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['match_id'] = Variable<String>(matchId);
    map['side1_goals'] = Variable<int>(side1Goals);
    map['side2_goals'] = Variable<int>(side2Goals);
    if (!nullToAbsent || periodLabel != null) {
      map['period_label'] = Variable<String>(periodLabel);
    }
    if (!nullToAbsent || minuteMark != null) {
      map['minute_mark'] = Variable<int>(minuteMark);
    }
    if (!nullToAbsent || penaltiesSide1 != null) {
      map['penalties_side1'] = Variable<int>(penaltiesSide1);
    }
    if (!nullToAbsent || penaltiesSide2 != null) {
      map['penalties_side2'] = Variable<int>(penaltiesSide2);
    }
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  FootballMatchDetailsTableCompanion toCompanion(bool nullToAbsent) {
    return FootballMatchDetailsTableCompanion(
      matchId: Value(matchId),
      side1Goals: Value(side1Goals),
      side2Goals: Value(side2Goals),
      periodLabel: periodLabel == null && nullToAbsent
          ? const Value.absent()
          : Value(periodLabel),
      minuteMark: minuteMark == null && nullToAbsent
          ? const Value.absent()
          : Value(minuteMark),
      penaltiesSide1: penaltiesSide1 == null && nullToAbsent
          ? const Value.absent()
          : Value(penaltiesSide1),
      penaltiesSide2: penaltiesSide2 == null && nullToAbsent
          ? const Value.absent()
          : Value(penaltiesSide2),
      updatedAt: Value(updatedAt),
    );
  }

  factory FootballMatchDetailRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FootballMatchDetailRow(
      matchId: serializer.fromJson<String>(json['matchId']),
      side1Goals: serializer.fromJson<int>(json['side1Goals']),
      side2Goals: serializer.fromJson<int>(json['side2Goals']),
      periodLabel: serializer.fromJson<String?>(json['periodLabel']),
      minuteMark: serializer.fromJson<int?>(json['minuteMark']),
      penaltiesSide1: serializer.fromJson<int?>(json['penaltiesSide1']),
      penaltiesSide2: serializer.fromJson<int?>(json['penaltiesSide2']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'matchId': serializer.toJson<String>(matchId),
      'side1Goals': serializer.toJson<int>(side1Goals),
      'side2Goals': serializer.toJson<int>(side2Goals),
      'periodLabel': serializer.toJson<String?>(periodLabel),
      'minuteMark': serializer.toJson<int?>(minuteMark),
      'penaltiesSide1': serializer.toJson<int?>(penaltiesSide1),
      'penaltiesSide2': serializer.toJson<int?>(penaltiesSide2),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  FootballMatchDetailRow copyWith({
    String? matchId,
    int? side1Goals,
    int? side2Goals,
    Value<String?> periodLabel = const Value.absent(),
    Value<int?> minuteMark = const Value.absent(),
    Value<int?> penaltiesSide1 = const Value.absent(),
    Value<int?> penaltiesSide2 = const Value.absent(),
    int? updatedAt,
  }) => FootballMatchDetailRow(
    matchId: matchId ?? this.matchId,
    side1Goals: side1Goals ?? this.side1Goals,
    side2Goals: side2Goals ?? this.side2Goals,
    periodLabel: periodLabel.present ? periodLabel.value : this.periodLabel,
    minuteMark: minuteMark.present ? minuteMark.value : this.minuteMark,
    penaltiesSide1: penaltiesSide1.present
        ? penaltiesSide1.value
        : this.penaltiesSide1,
    penaltiesSide2: penaltiesSide2.present
        ? penaltiesSide2.value
        : this.penaltiesSide2,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  FootballMatchDetailRow copyWithCompanion(
    FootballMatchDetailsTableCompanion data,
  ) {
    return FootballMatchDetailRow(
      matchId: data.matchId.present ? data.matchId.value : this.matchId,
      side1Goals: data.side1Goals.present
          ? data.side1Goals.value
          : this.side1Goals,
      side2Goals: data.side2Goals.present
          ? data.side2Goals.value
          : this.side2Goals,
      periodLabel: data.periodLabel.present
          ? data.periodLabel.value
          : this.periodLabel,
      minuteMark: data.minuteMark.present
          ? data.minuteMark.value
          : this.minuteMark,
      penaltiesSide1: data.penaltiesSide1.present
          ? data.penaltiesSide1.value
          : this.penaltiesSide1,
      penaltiesSide2: data.penaltiesSide2.present
          ? data.penaltiesSide2.value
          : this.penaltiesSide2,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FootballMatchDetailRow(')
          ..write('matchId: $matchId, ')
          ..write('side1Goals: $side1Goals, ')
          ..write('side2Goals: $side2Goals, ')
          ..write('periodLabel: $periodLabel, ')
          ..write('minuteMark: $minuteMark, ')
          ..write('penaltiesSide1: $penaltiesSide1, ')
          ..write('penaltiesSide2: $penaltiesSide2, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    matchId,
    side1Goals,
    side2Goals,
    periodLabel,
    minuteMark,
    penaltiesSide1,
    penaltiesSide2,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FootballMatchDetailRow &&
          other.matchId == this.matchId &&
          other.side1Goals == this.side1Goals &&
          other.side2Goals == this.side2Goals &&
          other.periodLabel == this.periodLabel &&
          other.minuteMark == this.minuteMark &&
          other.penaltiesSide1 == this.penaltiesSide1 &&
          other.penaltiesSide2 == this.penaltiesSide2 &&
          other.updatedAt == this.updatedAt);
}

class FootballMatchDetailsTableCompanion
    extends UpdateCompanion<FootballMatchDetailRow> {
  final Value<String> matchId;
  final Value<int> side1Goals;
  final Value<int> side2Goals;
  final Value<String?> periodLabel;
  final Value<int?> minuteMark;
  final Value<int?> penaltiesSide1;
  final Value<int?> penaltiesSide2;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const FootballMatchDetailsTableCompanion({
    this.matchId = const Value.absent(),
    this.side1Goals = const Value.absent(),
    this.side2Goals = const Value.absent(),
    this.periodLabel = const Value.absent(),
    this.minuteMark = const Value.absent(),
    this.penaltiesSide1 = const Value.absent(),
    this.penaltiesSide2 = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FootballMatchDetailsTableCompanion.insert({
    required String matchId,
    this.side1Goals = const Value.absent(),
    this.side2Goals = const Value.absent(),
    this.periodLabel = const Value.absent(),
    this.minuteMark = const Value.absent(),
    this.penaltiesSide1 = const Value.absent(),
    this.penaltiesSide2 = const Value.absent(),
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : matchId = Value(matchId),
       updatedAt = Value(updatedAt);
  static Insertable<FootballMatchDetailRow> custom({
    Expression<String>? matchId,
    Expression<int>? side1Goals,
    Expression<int>? side2Goals,
    Expression<String>? periodLabel,
    Expression<int>? minuteMark,
    Expression<int>? penaltiesSide1,
    Expression<int>? penaltiesSide2,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (matchId != null) 'match_id': matchId,
      if (side1Goals != null) 'side1_goals': side1Goals,
      if (side2Goals != null) 'side2_goals': side2Goals,
      if (periodLabel != null) 'period_label': periodLabel,
      if (minuteMark != null) 'minute_mark': minuteMark,
      if (penaltiesSide1 != null) 'penalties_side1': penaltiesSide1,
      if (penaltiesSide2 != null) 'penalties_side2': penaltiesSide2,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FootballMatchDetailsTableCompanion copyWith({
    Value<String>? matchId,
    Value<int>? side1Goals,
    Value<int>? side2Goals,
    Value<String?>? periodLabel,
    Value<int?>? minuteMark,
    Value<int?>? penaltiesSide1,
    Value<int?>? penaltiesSide2,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return FootballMatchDetailsTableCompanion(
      matchId: matchId ?? this.matchId,
      side1Goals: side1Goals ?? this.side1Goals,
      side2Goals: side2Goals ?? this.side2Goals,
      periodLabel: periodLabel ?? this.periodLabel,
      minuteMark: minuteMark ?? this.minuteMark,
      penaltiesSide1: penaltiesSide1 ?? this.penaltiesSide1,
      penaltiesSide2: penaltiesSide2 ?? this.penaltiesSide2,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (matchId.present) {
      map['match_id'] = Variable<String>(matchId.value);
    }
    if (side1Goals.present) {
      map['side1_goals'] = Variable<int>(side1Goals.value);
    }
    if (side2Goals.present) {
      map['side2_goals'] = Variable<int>(side2Goals.value);
    }
    if (periodLabel.present) {
      map['period_label'] = Variable<String>(periodLabel.value);
    }
    if (minuteMark.present) {
      map['minute_mark'] = Variable<int>(minuteMark.value);
    }
    if (penaltiesSide1.present) {
      map['penalties_side1'] = Variable<int>(penaltiesSide1.value);
    }
    if (penaltiesSide2.present) {
      map['penalties_side2'] = Variable<int>(penaltiesSide2.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FootballMatchDetailsTableCompanion(')
          ..write('matchId: $matchId, ')
          ..write('side1Goals: $side1Goals, ')
          ..write('side2Goals: $side2Goals, ')
          ..write('periodLabel: $periodLabel, ')
          ..write('minuteMark: $minuteMark, ')
          ..write('penaltiesSide1: $penaltiesSide1, ')
          ..write('penaltiesSide2: $penaltiesSide2, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CricketMatchDetailsTableTable extends CricketMatchDetailsTable
    with TableInfo<$CricketMatchDetailsTableTable, CricketMatchDetailRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CricketMatchDetailsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _matchIdMeta = const VerificationMeta(
    'matchId',
  );
  @override
  late final GeneratedColumn<String> matchId = GeneratedColumn<String>(
    'match_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES matches (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _payloadJsonMeta = const VerificationMeta(
    'payloadJson',
  );
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
    'payload_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [matchId, payloadJson, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cricket_match_details';
  @override
  VerificationContext validateIntegrity(
    Insertable<CricketMatchDetailRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('match_id')) {
      context.handle(
        _matchIdMeta,
        matchId.isAcceptableOrUnknown(data['match_id']!, _matchIdMeta),
      );
    } else if (isInserting) {
      context.missing(_matchIdMeta);
    }
    if (data.containsKey('payload_json')) {
      context.handle(
        _payloadJsonMeta,
        payloadJson.isAcceptableOrUnknown(
          data['payload_json']!,
          _payloadJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {matchId};
  @override
  CricketMatchDetailRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CricketMatchDetailRow(
      matchId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}match_id'],
      )!,
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $CricketMatchDetailsTableTable createAlias(String alias) {
    return $CricketMatchDetailsTableTable(attachedDatabase, alias);
  }
}

class CricketMatchDetailRow extends DataClass
    implements Insertable<CricketMatchDetailRow> {
  final String matchId;
  final String payloadJson;
  final int updatedAt;
  const CricketMatchDetailRow({
    required this.matchId,
    required this.payloadJson,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['match_id'] = Variable<String>(matchId);
    map['payload_json'] = Variable<String>(payloadJson);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  CricketMatchDetailsTableCompanion toCompanion(bool nullToAbsent) {
    return CricketMatchDetailsTableCompanion(
      matchId: Value(matchId),
      payloadJson: Value(payloadJson),
      updatedAt: Value(updatedAt),
    );
  }

  factory CricketMatchDetailRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CricketMatchDetailRow(
      matchId: serializer.fromJson<String>(json['matchId']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'matchId': serializer.toJson<String>(matchId),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  CricketMatchDetailRow copyWith({
    String? matchId,
    String? payloadJson,
    int? updatedAt,
  }) => CricketMatchDetailRow(
    matchId: matchId ?? this.matchId,
    payloadJson: payloadJson ?? this.payloadJson,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  CricketMatchDetailRow copyWithCompanion(
    CricketMatchDetailsTableCompanion data,
  ) {
    return CricketMatchDetailRow(
      matchId: data.matchId.present ? data.matchId.value : this.matchId,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CricketMatchDetailRow(')
          ..write('matchId: $matchId, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(matchId, payloadJson, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CricketMatchDetailRow &&
          other.matchId == this.matchId &&
          other.payloadJson == this.payloadJson &&
          other.updatedAt == this.updatedAt);
}

class CricketMatchDetailsTableCompanion
    extends UpdateCompanion<CricketMatchDetailRow> {
  final Value<String> matchId;
  final Value<String> payloadJson;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const CricketMatchDetailsTableCompanion({
    this.matchId = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CricketMatchDetailsTableCompanion.insert({
    required String matchId,
    required String payloadJson,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : matchId = Value(matchId),
       payloadJson = Value(payloadJson),
       updatedAt = Value(updatedAt);
  static Insertable<CricketMatchDetailRow> custom({
    Expression<String>? matchId,
    Expression<String>? payloadJson,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (matchId != null) 'match_id': matchId,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CricketMatchDetailsTableCompanion copyWith({
    Value<String>? matchId,
    Value<String>? payloadJson,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return CricketMatchDetailsTableCompanion(
      matchId: matchId ?? this.matchId,
      payloadJson: payloadJson ?? this.payloadJson,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (matchId.present) {
      map['match_id'] = Variable<String>(matchId.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CricketMatchDetailsTableCompanion(')
          ..write('matchId: $matchId, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PointAdjustmentsTable extends PointAdjustments
    with TableInfo<$PointAdjustmentsTable, PointAdjustmentRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PointAdjustmentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _competitionIdMeta = const VerificationMeta(
    'competitionId',
  );
  @override
  late final GeneratedColumn<String> competitionId = GeneratedColumn<String>(
    'competition_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES competitions (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _competitionParticipantIdMeta =
      const VerificationMeta('competitionParticipantId');
  @override
  late final GeneratedColumn<String> competitionParticipantId =
      GeneratedColumn<String>(
        'competition_participant_id',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES competition_participants (id) ON DELETE RESTRICT',
        ),
      );
  static const VerificationMeta _pointsDeltaMeta = const VerificationMeta(
    'pointsDelta',
  );
  @override
  late final GeneratedColumn<double> pointsDelta = GeneratedColumn<double>(
    'points_delta',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    competitionId,
    competitionParticipantId,
    pointsDelta,
    reason,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'point_adjustments';
  @override
  VerificationContext validateIntegrity(
    Insertable<PointAdjustmentRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('competition_id')) {
      context.handle(
        _competitionIdMeta,
        competitionId.isAcceptableOrUnknown(
          data['competition_id']!,
          _competitionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_competitionIdMeta);
    }
    if (data.containsKey('competition_participant_id')) {
      context.handle(
        _competitionParticipantIdMeta,
        competitionParticipantId.isAcceptableOrUnknown(
          data['competition_participant_id']!,
          _competitionParticipantIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_competitionParticipantIdMeta);
    }
    if (data.containsKey('points_delta')) {
      context.handle(
        _pointsDeltaMeta,
        pointsDelta.isAcceptableOrUnknown(
          data['points_delta']!,
          _pointsDeltaMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_pointsDeltaMeta);
    }
    if (data.containsKey('reason')) {
      context.handle(
        _reasonMeta,
        reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta),
      );
    } else if (isInserting) {
      context.missing(_reasonMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PointAdjustmentRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PointAdjustmentRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      competitionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}competition_id'],
      )!,
      competitionParticipantId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}competition_participant_id'],
      )!,
      pointsDelta: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}points_delta'],
      )!,
      reason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $PointAdjustmentsTable createAlias(String alias) {
    return $PointAdjustmentsTable(attachedDatabase, alias);
  }
}

class PointAdjustmentRow extends DataClass
    implements Insertable<PointAdjustmentRow> {
  final String id;
  final String competitionId;
  final String competitionParticipantId;
  final double pointsDelta;
  final String reason;
  final int createdAt;
  const PointAdjustmentRow({
    required this.id,
    required this.competitionId,
    required this.competitionParticipantId,
    required this.pointsDelta,
    required this.reason,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['competition_id'] = Variable<String>(competitionId);
    map['competition_participant_id'] = Variable<String>(
      competitionParticipantId,
    );
    map['points_delta'] = Variable<double>(pointsDelta);
    map['reason'] = Variable<String>(reason);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  PointAdjustmentsCompanion toCompanion(bool nullToAbsent) {
    return PointAdjustmentsCompanion(
      id: Value(id),
      competitionId: Value(competitionId),
      competitionParticipantId: Value(competitionParticipantId),
      pointsDelta: Value(pointsDelta),
      reason: Value(reason),
      createdAt: Value(createdAt),
    );
  }

  factory PointAdjustmentRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PointAdjustmentRow(
      id: serializer.fromJson<String>(json['id']),
      competitionId: serializer.fromJson<String>(json['competitionId']),
      competitionParticipantId: serializer.fromJson<String>(
        json['competitionParticipantId'],
      ),
      pointsDelta: serializer.fromJson<double>(json['pointsDelta']),
      reason: serializer.fromJson<String>(json['reason']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'competitionId': serializer.toJson<String>(competitionId),
      'competitionParticipantId': serializer.toJson<String>(
        competitionParticipantId,
      ),
      'pointsDelta': serializer.toJson<double>(pointsDelta),
      'reason': serializer.toJson<String>(reason),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  PointAdjustmentRow copyWith({
    String? id,
    String? competitionId,
    String? competitionParticipantId,
    double? pointsDelta,
    String? reason,
    int? createdAt,
  }) => PointAdjustmentRow(
    id: id ?? this.id,
    competitionId: competitionId ?? this.competitionId,
    competitionParticipantId:
        competitionParticipantId ?? this.competitionParticipantId,
    pointsDelta: pointsDelta ?? this.pointsDelta,
    reason: reason ?? this.reason,
    createdAt: createdAt ?? this.createdAt,
  );
  PointAdjustmentRow copyWithCompanion(PointAdjustmentsCompanion data) {
    return PointAdjustmentRow(
      id: data.id.present ? data.id.value : this.id,
      competitionId: data.competitionId.present
          ? data.competitionId.value
          : this.competitionId,
      competitionParticipantId: data.competitionParticipantId.present
          ? data.competitionParticipantId.value
          : this.competitionParticipantId,
      pointsDelta: data.pointsDelta.present
          ? data.pointsDelta.value
          : this.pointsDelta,
      reason: data.reason.present ? data.reason.value : this.reason,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PointAdjustmentRow(')
          ..write('id: $id, ')
          ..write('competitionId: $competitionId, ')
          ..write('competitionParticipantId: $competitionParticipantId, ')
          ..write('pointsDelta: $pointsDelta, ')
          ..write('reason: $reason, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    competitionId,
    competitionParticipantId,
    pointsDelta,
    reason,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PointAdjustmentRow &&
          other.id == this.id &&
          other.competitionId == this.competitionId &&
          other.competitionParticipantId == this.competitionParticipantId &&
          other.pointsDelta == this.pointsDelta &&
          other.reason == this.reason &&
          other.createdAt == this.createdAt);
}

class PointAdjustmentsCompanion extends UpdateCompanion<PointAdjustmentRow> {
  final Value<String> id;
  final Value<String> competitionId;
  final Value<String> competitionParticipantId;
  final Value<double> pointsDelta;
  final Value<String> reason;
  final Value<int> createdAt;
  final Value<int> rowid;
  const PointAdjustmentsCompanion({
    this.id = const Value.absent(),
    this.competitionId = const Value.absent(),
    this.competitionParticipantId = const Value.absent(),
    this.pointsDelta = const Value.absent(),
    this.reason = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PointAdjustmentsCompanion.insert({
    required String id,
    required String competitionId,
    required String competitionParticipantId,
    required double pointsDelta,
    required String reason,
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       competitionId = Value(competitionId),
       competitionParticipantId = Value(competitionParticipantId),
       pointsDelta = Value(pointsDelta),
       reason = Value(reason),
       createdAt = Value(createdAt);
  static Insertable<PointAdjustmentRow> custom({
    Expression<String>? id,
    Expression<String>? competitionId,
    Expression<String>? competitionParticipantId,
    Expression<double>? pointsDelta,
    Expression<String>? reason,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (competitionId != null) 'competition_id': competitionId,
      if (competitionParticipantId != null)
        'competition_participant_id': competitionParticipantId,
      if (pointsDelta != null) 'points_delta': pointsDelta,
      if (reason != null) 'reason': reason,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PointAdjustmentsCompanion copyWith({
    Value<String>? id,
    Value<String>? competitionId,
    Value<String>? competitionParticipantId,
    Value<double>? pointsDelta,
    Value<String>? reason,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return PointAdjustmentsCompanion(
      id: id ?? this.id,
      competitionId: competitionId ?? this.competitionId,
      competitionParticipantId:
          competitionParticipantId ?? this.competitionParticipantId,
      pointsDelta: pointsDelta ?? this.pointsDelta,
      reason: reason ?? this.reason,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (competitionId.present) {
      map['competition_id'] = Variable<String>(competitionId.value);
    }
    if (competitionParticipantId.present) {
      map['competition_participant_id'] = Variable<String>(
        competitionParticipantId.value,
      );
    }
    if (pointsDelta.present) {
      map['points_delta'] = Variable<double>(pointsDelta.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PointAdjustmentsCompanion(')
          ..write('id: $id, ')
          ..write('competitionId: $competitionId, ')
          ..write('competitionParticipantId: $competitionParticipantId, ')
          ..write('pointsDelta: $pointsDelta, ')
          ..write('reason: $reason, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StandingsSnapshotsTable extends StandingsSnapshots
    with TableInfo<$StandingsSnapshotsTable, StandingsSnapshotRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StandingsSnapshotsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _competitionIdMeta = const VerificationMeta(
    'competitionId',
  );
  @override
  late final GeneratedColumn<String> competitionId = GeneratedColumn<String>(
    'competition_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES competitions (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _competitionParticipantIdMeta =
      const VerificationMeta('competitionParticipantId');
  @override
  late final GeneratedColumn<String> competitionParticipantId =
      GeneratedColumn<String>(
        'competition_participant_id',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES competition_participants (id) ON DELETE CASCADE',
        ),
      );
  static const VerificationMeta _rankMeta = const VerificationMeta('rank');
  @override
  late final GeneratedColumn<int> rank = GeneratedColumn<int>(
    'rank',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _playedMeta = const VerificationMeta('played');
  @override
  late final GeneratedColumn<int> played = GeneratedColumn<int>(
    'played',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _winsMeta = const VerificationMeta('wins');
  @override
  late final GeneratedColumn<int> wins = GeneratedColumn<int>(
    'wins',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _drawsMeta = const VerificationMeta('draws');
  @override
  late final GeneratedColumn<int> draws = GeneratedColumn<int>(
    'draws',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lossesMeta = const VerificationMeta('losses');
  @override
  late final GeneratedColumn<int> losses = GeneratedColumn<int>(
    'losses',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _pointsMeta = const VerificationMeta('points');
  @override
  late final GeneratedColumn<double> points = GeneratedColumn<double>(
    'points',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _recentFormJsonMeta = const VerificationMeta(
    'recentFormJson',
  );
  @override
  late final GeneratedColumn<String> recentFormJson = GeneratedColumn<String>(
    'recent_form_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _gameStatsJsonMeta = const VerificationMeta(
    'gameStatsJson',
  );
  @override
  late final GeneratedColumn<String> gameStatsJson = GeneratedColumn<String>(
    'game_stats_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _rebuiltAtMeta = const VerificationMeta(
    'rebuiltAt',
  );
  @override
  late final GeneratedColumn<int> rebuiltAt = GeneratedColumn<int>(
    'rebuilt_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    competitionId,
    competitionParticipantId,
    rank,
    played,
    wins,
    draws,
    losses,
    points,
    recentFormJson,
    gameStatsJson,
    rebuiltAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'standings_snapshots';
  @override
  VerificationContext validateIntegrity(
    Insertable<StandingsSnapshotRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('competition_id')) {
      context.handle(
        _competitionIdMeta,
        competitionId.isAcceptableOrUnknown(
          data['competition_id']!,
          _competitionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_competitionIdMeta);
    }
    if (data.containsKey('competition_participant_id')) {
      context.handle(
        _competitionParticipantIdMeta,
        competitionParticipantId.isAcceptableOrUnknown(
          data['competition_participant_id']!,
          _competitionParticipantIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_competitionParticipantIdMeta);
    }
    if (data.containsKey('rank')) {
      context.handle(
        _rankMeta,
        rank.isAcceptableOrUnknown(data['rank']!, _rankMeta),
      );
    } else if (isInserting) {
      context.missing(_rankMeta);
    }
    if (data.containsKey('played')) {
      context.handle(
        _playedMeta,
        played.isAcceptableOrUnknown(data['played']!, _playedMeta),
      );
    }
    if (data.containsKey('wins')) {
      context.handle(
        _winsMeta,
        wins.isAcceptableOrUnknown(data['wins']!, _winsMeta),
      );
    }
    if (data.containsKey('draws')) {
      context.handle(
        _drawsMeta,
        draws.isAcceptableOrUnknown(data['draws']!, _drawsMeta),
      );
    }
    if (data.containsKey('losses')) {
      context.handle(
        _lossesMeta,
        losses.isAcceptableOrUnknown(data['losses']!, _lossesMeta),
      );
    }
    if (data.containsKey('points')) {
      context.handle(
        _pointsMeta,
        points.isAcceptableOrUnknown(data['points']!, _pointsMeta),
      );
    }
    if (data.containsKey('recent_form_json')) {
      context.handle(
        _recentFormJsonMeta,
        recentFormJson.isAcceptableOrUnknown(
          data['recent_form_json']!,
          _recentFormJsonMeta,
        ),
      );
    }
    if (data.containsKey('game_stats_json')) {
      context.handle(
        _gameStatsJsonMeta,
        gameStatsJson.isAcceptableOrUnknown(
          data['game_stats_json']!,
          _gameStatsJsonMeta,
        ),
      );
    }
    if (data.containsKey('rebuilt_at')) {
      context.handle(
        _rebuiltAtMeta,
        rebuiltAt.isAcceptableOrUnknown(data['rebuilt_at']!, _rebuiltAtMeta),
      );
    } else if (isInserting) {
      context.missing(_rebuiltAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {
    competitionId,
    competitionParticipantId,
  };
  @override
  StandingsSnapshotRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StandingsSnapshotRow(
      competitionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}competition_id'],
      )!,
      competitionParticipantId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}competition_participant_id'],
      )!,
      rank: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rank'],
      )!,
      played: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}played'],
      )!,
      wins: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}wins'],
      )!,
      draws: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}draws'],
      )!,
      losses: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}losses'],
      )!,
      points: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}points'],
      )!,
      recentFormJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recent_form_json'],
      )!,
      gameStatsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}game_stats_json'],
      )!,
      rebuiltAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rebuilt_at'],
      )!,
    );
  }

  @override
  $StandingsSnapshotsTable createAlias(String alias) {
    return $StandingsSnapshotsTable(attachedDatabase, alias);
  }
}

class StandingsSnapshotRow extends DataClass
    implements Insertable<StandingsSnapshotRow> {
  final String competitionId;
  final String competitionParticipantId;
  final int rank;
  final int played;
  final int wins;
  final int draws;
  final int losses;
  final double points;
  final String recentFormJson;
  final String gameStatsJson;
  final int rebuiltAt;
  const StandingsSnapshotRow({
    required this.competitionId,
    required this.competitionParticipantId,
    required this.rank,
    required this.played,
    required this.wins,
    required this.draws,
    required this.losses,
    required this.points,
    required this.recentFormJson,
    required this.gameStatsJson,
    required this.rebuiltAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['competition_id'] = Variable<String>(competitionId);
    map['competition_participant_id'] = Variable<String>(
      competitionParticipantId,
    );
    map['rank'] = Variable<int>(rank);
    map['played'] = Variable<int>(played);
    map['wins'] = Variable<int>(wins);
    map['draws'] = Variable<int>(draws);
    map['losses'] = Variable<int>(losses);
    map['points'] = Variable<double>(points);
    map['recent_form_json'] = Variable<String>(recentFormJson);
    map['game_stats_json'] = Variable<String>(gameStatsJson);
    map['rebuilt_at'] = Variable<int>(rebuiltAt);
    return map;
  }

  StandingsSnapshotsCompanion toCompanion(bool nullToAbsent) {
    return StandingsSnapshotsCompanion(
      competitionId: Value(competitionId),
      competitionParticipantId: Value(competitionParticipantId),
      rank: Value(rank),
      played: Value(played),
      wins: Value(wins),
      draws: Value(draws),
      losses: Value(losses),
      points: Value(points),
      recentFormJson: Value(recentFormJson),
      gameStatsJson: Value(gameStatsJson),
      rebuiltAt: Value(rebuiltAt),
    );
  }

  factory StandingsSnapshotRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StandingsSnapshotRow(
      competitionId: serializer.fromJson<String>(json['competitionId']),
      competitionParticipantId: serializer.fromJson<String>(
        json['competitionParticipantId'],
      ),
      rank: serializer.fromJson<int>(json['rank']),
      played: serializer.fromJson<int>(json['played']),
      wins: serializer.fromJson<int>(json['wins']),
      draws: serializer.fromJson<int>(json['draws']),
      losses: serializer.fromJson<int>(json['losses']),
      points: serializer.fromJson<double>(json['points']),
      recentFormJson: serializer.fromJson<String>(json['recentFormJson']),
      gameStatsJson: serializer.fromJson<String>(json['gameStatsJson']),
      rebuiltAt: serializer.fromJson<int>(json['rebuiltAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'competitionId': serializer.toJson<String>(competitionId),
      'competitionParticipantId': serializer.toJson<String>(
        competitionParticipantId,
      ),
      'rank': serializer.toJson<int>(rank),
      'played': serializer.toJson<int>(played),
      'wins': serializer.toJson<int>(wins),
      'draws': serializer.toJson<int>(draws),
      'losses': serializer.toJson<int>(losses),
      'points': serializer.toJson<double>(points),
      'recentFormJson': serializer.toJson<String>(recentFormJson),
      'gameStatsJson': serializer.toJson<String>(gameStatsJson),
      'rebuiltAt': serializer.toJson<int>(rebuiltAt),
    };
  }

  StandingsSnapshotRow copyWith({
    String? competitionId,
    String? competitionParticipantId,
    int? rank,
    int? played,
    int? wins,
    int? draws,
    int? losses,
    double? points,
    String? recentFormJson,
    String? gameStatsJson,
    int? rebuiltAt,
  }) => StandingsSnapshotRow(
    competitionId: competitionId ?? this.competitionId,
    competitionParticipantId:
        competitionParticipantId ?? this.competitionParticipantId,
    rank: rank ?? this.rank,
    played: played ?? this.played,
    wins: wins ?? this.wins,
    draws: draws ?? this.draws,
    losses: losses ?? this.losses,
    points: points ?? this.points,
    recentFormJson: recentFormJson ?? this.recentFormJson,
    gameStatsJson: gameStatsJson ?? this.gameStatsJson,
    rebuiltAt: rebuiltAt ?? this.rebuiltAt,
  );
  StandingsSnapshotRow copyWithCompanion(StandingsSnapshotsCompanion data) {
    return StandingsSnapshotRow(
      competitionId: data.competitionId.present
          ? data.competitionId.value
          : this.competitionId,
      competitionParticipantId: data.competitionParticipantId.present
          ? data.competitionParticipantId.value
          : this.competitionParticipantId,
      rank: data.rank.present ? data.rank.value : this.rank,
      played: data.played.present ? data.played.value : this.played,
      wins: data.wins.present ? data.wins.value : this.wins,
      draws: data.draws.present ? data.draws.value : this.draws,
      losses: data.losses.present ? data.losses.value : this.losses,
      points: data.points.present ? data.points.value : this.points,
      recentFormJson: data.recentFormJson.present
          ? data.recentFormJson.value
          : this.recentFormJson,
      gameStatsJson: data.gameStatsJson.present
          ? data.gameStatsJson.value
          : this.gameStatsJson,
      rebuiltAt: data.rebuiltAt.present ? data.rebuiltAt.value : this.rebuiltAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StandingsSnapshotRow(')
          ..write('competitionId: $competitionId, ')
          ..write('competitionParticipantId: $competitionParticipantId, ')
          ..write('rank: $rank, ')
          ..write('played: $played, ')
          ..write('wins: $wins, ')
          ..write('draws: $draws, ')
          ..write('losses: $losses, ')
          ..write('points: $points, ')
          ..write('recentFormJson: $recentFormJson, ')
          ..write('gameStatsJson: $gameStatsJson, ')
          ..write('rebuiltAt: $rebuiltAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    competitionId,
    competitionParticipantId,
    rank,
    played,
    wins,
    draws,
    losses,
    points,
    recentFormJson,
    gameStatsJson,
    rebuiltAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StandingsSnapshotRow &&
          other.competitionId == this.competitionId &&
          other.competitionParticipantId == this.competitionParticipantId &&
          other.rank == this.rank &&
          other.played == this.played &&
          other.wins == this.wins &&
          other.draws == this.draws &&
          other.losses == this.losses &&
          other.points == this.points &&
          other.recentFormJson == this.recentFormJson &&
          other.gameStatsJson == this.gameStatsJson &&
          other.rebuiltAt == this.rebuiltAt);
}

class StandingsSnapshotsCompanion
    extends UpdateCompanion<StandingsSnapshotRow> {
  final Value<String> competitionId;
  final Value<String> competitionParticipantId;
  final Value<int> rank;
  final Value<int> played;
  final Value<int> wins;
  final Value<int> draws;
  final Value<int> losses;
  final Value<double> points;
  final Value<String> recentFormJson;
  final Value<String> gameStatsJson;
  final Value<int> rebuiltAt;
  final Value<int> rowid;
  const StandingsSnapshotsCompanion({
    this.competitionId = const Value.absent(),
    this.competitionParticipantId = const Value.absent(),
    this.rank = const Value.absent(),
    this.played = const Value.absent(),
    this.wins = const Value.absent(),
    this.draws = const Value.absent(),
    this.losses = const Value.absent(),
    this.points = const Value.absent(),
    this.recentFormJson = const Value.absent(),
    this.gameStatsJson = const Value.absent(),
    this.rebuiltAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StandingsSnapshotsCompanion.insert({
    required String competitionId,
    required String competitionParticipantId,
    required int rank,
    this.played = const Value.absent(),
    this.wins = const Value.absent(),
    this.draws = const Value.absent(),
    this.losses = const Value.absent(),
    this.points = const Value.absent(),
    this.recentFormJson = const Value.absent(),
    this.gameStatsJson = const Value.absent(),
    required int rebuiltAt,
    this.rowid = const Value.absent(),
  }) : competitionId = Value(competitionId),
       competitionParticipantId = Value(competitionParticipantId),
       rank = Value(rank),
       rebuiltAt = Value(rebuiltAt);
  static Insertable<StandingsSnapshotRow> custom({
    Expression<String>? competitionId,
    Expression<String>? competitionParticipantId,
    Expression<int>? rank,
    Expression<int>? played,
    Expression<int>? wins,
    Expression<int>? draws,
    Expression<int>? losses,
    Expression<double>? points,
    Expression<String>? recentFormJson,
    Expression<String>? gameStatsJson,
    Expression<int>? rebuiltAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (competitionId != null) 'competition_id': competitionId,
      if (competitionParticipantId != null)
        'competition_participant_id': competitionParticipantId,
      if (rank != null) 'rank': rank,
      if (played != null) 'played': played,
      if (wins != null) 'wins': wins,
      if (draws != null) 'draws': draws,
      if (losses != null) 'losses': losses,
      if (points != null) 'points': points,
      if (recentFormJson != null) 'recent_form_json': recentFormJson,
      if (gameStatsJson != null) 'game_stats_json': gameStatsJson,
      if (rebuiltAt != null) 'rebuilt_at': rebuiltAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StandingsSnapshotsCompanion copyWith({
    Value<String>? competitionId,
    Value<String>? competitionParticipantId,
    Value<int>? rank,
    Value<int>? played,
    Value<int>? wins,
    Value<int>? draws,
    Value<int>? losses,
    Value<double>? points,
    Value<String>? recentFormJson,
    Value<String>? gameStatsJson,
    Value<int>? rebuiltAt,
    Value<int>? rowid,
  }) {
    return StandingsSnapshotsCompanion(
      competitionId: competitionId ?? this.competitionId,
      competitionParticipantId:
          competitionParticipantId ?? this.competitionParticipantId,
      rank: rank ?? this.rank,
      played: played ?? this.played,
      wins: wins ?? this.wins,
      draws: draws ?? this.draws,
      losses: losses ?? this.losses,
      points: points ?? this.points,
      recentFormJson: recentFormJson ?? this.recentFormJson,
      gameStatsJson: gameStatsJson ?? this.gameStatsJson,
      rebuiltAt: rebuiltAt ?? this.rebuiltAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (competitionId.present) {
      map['competition_id'] = Variable<String>(competitionId.value);
    }
    if (competitionParticipantId.present) {
      map['competition_participant_id'] = Variable<String>(
        competitionParticipantId.value,
      );
    }
    if (rank.present) {
      map['rank'] = Variable<int>(rank.value);
    }
    if (played.present) {
      map['played'] = Variable<int>(played.value);
    }
    if (wins.present) {
      map['wins'] = Variable<int>(wins.value);
    }
    if (draws.present) {
      map['draws'] = Variable<int>(draws.value);
    }
    if (losses.present) {
      map['losses'] = Variable<int>(losses.value);
    }
    if (points.present) {
      map['points'] = Variable<double>(points.value);
    }
    if (recentFormJson.present) {
      map['recent_form_json'] = Variable<String>(recentFormJson.value);
    }
    if (gameStatsJson.present) {
      map['game_stats_json'] = Variable<String>(gameStatsJson.value);
    }
    if (rebuiltAt.present) {
      map['rebuilt_at'] = Variable<int>(rebuiltAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StandingsSnapshotsCompanion(')
          ..write('competitionId: $competitionId, ')
          ..write('competitionParticipantId: $competitionParticipantId, ')
          ..write('rank: $rank, ')
          ..write('played: $played, ')
          ..write('wins: $wins, ')
          ..write('draws: $draws, ')
          ..write('losses: $losses, ')
          ..write('points: $points, ')
          ..write('recentFormJson: $recentFormJson, ')
          ..write('gameStatsJson: $gameStatsJson, ')
          ..write('rebuiltAt: $rebuiltAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsTableTable extends AppSettingsTable
    with TableInfo<$AppSettingsTableTable, AppSettingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTableTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSettingRow> instance, {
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
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  AppSettingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSettingRow(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $AppSettingsTableTable createAlias(String alias) {
    return $AppSettingsTableTable(attachedDatabase, alias);
  }
}

class AppSettingRow extends DataClass implements Insertable<AppSettingRow> {
  final String key;
  final String value;
  final int updatedAt;
  const AppSettingRow({
    required this.key,
    required this.value,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  AppSettingsTableCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsTableCompanion(
      key: Value(key),
      value: Value(value),
      updatedAt: Value(updatedAt),
    );
  }

  factory AppSettingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSettingRow(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  AppSettingRow copyWith({String? key, String? value, int? updatedAt}) =>
      AppSettingRow(
        key: key ?? this.key,
        value: value ?? this.value,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  AppSettingRow copyWithCompanion(AppSettingsTableCompanion data) {
    return AppSettingRow(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingRow(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSettingRow &&
          other.key == this.key &&
          other.value == this.value &&
          other.updatedAt == this.updatedAt);
}

class AppSettingsTableCompanion extends UpdateCompanion<AppSettingRow> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const AppSettingsTableCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppSettingsTableCompanion.insert({
    required String key,
    required String value,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value),
       updatedAt = Value(updatedAt);
  static Insertable<AppSettingRow> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppSettingsTableCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return AppSettingsTableCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      updatedAt: updatedAt ?? this.updatedAt,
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
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsTableCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $GamesTable games = $GamesTable(this);
  late final $PlayersTable players = $PlayersTable(this);
  late final $CompetitionsTable competitions = $CompetitionsTable(this);
  late final $CompetitionParticipantsTable competitionParticipants =
      $CompetitionParticipantsTable(this);
  late final $CompetitionSquadMembersTable competitionSquadMembers =
      $CompetitionSquadMembersTable(this);
  late final $MatchesTable matches = $MatchesTable(this);
  late final $MatchParticipantsTable matchParticipants =
      $MatchParticipantsTable(this);
  late final $MatchGoalEventsTable matchGoalEvents = $MatchGoalEventsTable(
    this,
  );
  late final $FootballMatchDetailsTableTable footballMatchDetailsTable =
      $FootballMatchDetailsTableTable(this);
  late final $CricketMatchDetailsTableTable cricketMatchDetailsTable =
      $CricketMatchDetailsTableTable(this);
  late final $PointAdjustmentsTable pointAdjustments = $PointAdjustmentsTable(
    this,
  );
  late final $StandingsSnapshotsTable standingsSnapshots =
      $StandingsSnapshotsTable(this);
  late final $AppSettingsTableTable appSettingsTable = $AppSettingsTableTable(
    this,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    games,
    players,
    competitions,
    competitionParticipants,
    competitionSquadMembers,
    matches,
    matchParticipants,
    matchGoalEvents,
    footballMatchDetailsTable,
    cricketMatchDetailsTable,
    pointAdjustments,
    standingsSnapshots,
    appSettingsTable,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'competitions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [
        TableUpdate('competition_participants', kind: UpdateKind.delete),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'competitions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [
        TableUpdate('competition_squad_members', kind: UpdateKind.delete),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'competition_participants',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [
        TableUpdate('competition_squad_members', kind: UpdateKind.delete),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'competitions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('matches', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'matches',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('match_participants', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'matches',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('match_goal_events', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'competitions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('match_goal_events', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'competition_participants',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('match_goal_events', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'matches',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('football_match_details', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'matches',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('cricket_match_details', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'competitions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('point_adjustments', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'competitions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('standings_snapshots', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'competition_participants',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('standings_snapshots', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$GamesTableCreateCompanionBuilder = GamesCompanion Function({
  required String id,
  required String name,
  required String subtitle,
  required String iconKey,
  required String status,
  Value<int> sortOrder,
  Value<int> rowid,
});
typedef $$GamesTableUpdateCompanionBuilder = GamesCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String> subtitle,
  Value<String> iconKey,
  Value<String> status,
  Value<int> sortOrder,
  Value<int> rowid,
});

final class $$GamesTableReferences
    extends BaseReferences<_$AppDatabase, $GamesTable, GameRow> {
  $$GamesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$CompetitionsTable, List<CompetitionRow>>
  _competitionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.competitions,
    aliasName: 'games__id__competitions__game_id',
  );

  $$CompetitionsTableProcessedTableManager get competitionsRefs {
    final manager = $$CompetitionsTableTableManager(
      $_db,
      $_db.competitions,
    ).filter((f) => f.gameId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_competitionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$GamesTableFilterComposer extends Composer<_$AppDatabase, $GamesTable> {
  $$GamesTableFilterComposer({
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

  ColumnFilters<String> get subtitle => $composableBuilder(
    column: $table.subtitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get iconKey => $composableBuilder(
    column: $table.iconKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> competitionsRefs(
    Expression<bool> Function($$CompetitionsTableFilterComposer f) f,
  ) {
    final $$CompetitionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.competitions,
      getReferencedColumn: (t) => t.gameId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CompetitionsTableFilterComposer(
            $db: $db,
            $table: $db.competitions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$GamesTableOrderingComposer
    extends Composer<_$AppDatabase, $GamesTable> {
  $$GamesTableOrderingComposer({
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

  ColumnOrderings<String> get subtitle => $composableBuilder(
    column: $table.subtitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get iconKey => $composableBuilder(
    column: $table.iconKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GamesTableAnnotationComposer
    extends Composer<_$AppDatabase, $GamesTable> {
  $$GamesTableAnnotationComposer({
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

  GeneratedColumn<String> get subtitle =>
      $composableBuilder(column: $table.subtitle, builder: (column) => column);

  GeneratedColumn<String> get iconKey =>
      $composableBuilder(column: $table.iconKey, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  Expression<T> competitionsRefs<T extends Object>(
    Expression<T> Function($$CompetitionsTableAnnotationComposer a) f,
  ) {
    final $$CompetitionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.competitions,
      getReferencedColumn: (t) => t.gameId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CompetitionsTableAnnotationComposer(
            $db: $db,
            $table: $db.competitions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$GamesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GamesTable,
          GameRow,
          $$GamesTableFilterComposer,
          $$GamesTableOrderingComposer,
          $$GamesTableAnnotationComposer,
          $$GamesTableCreateCompanionBuilder,
          $$GamesTableUpdateCompanionBuilder,
          (GameRow, $$GamesTableReferences),
          GameRow,
          PrefetchHooks Function({bool competitionsRefs})
        > {
  $$GamesTableTableManager(_$AppDatabase db, $GamesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GamesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GamesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GamesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> subtitle = const Value.absent(),
                Value<String> iconKey = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GamesCompanion(
                id: id,
                name: name,
                subtitle: subtitle,
                iconKey: iconKey,
                status: status,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String subtitle,
                required String iconKey,
                required String status,
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GamesCompanion.insert(
                id: id,
                name: name,
                subtitle: subtitle,
                iconKey: iconKey,
                status: status,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GamesTable, GameRow>(table),
                  $$GamesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({competitionsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (competitionsRefs) db.competitions],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (competitionsRefs)
                    await $_getPrefetchedDataByColumns<
                      GameRow,
                      $GamesTable,
                      CompetitionRow,
                      $CompetitionsTable
                    >(
                      currentTable: table,
                      referencedTable: $$GamesTableReferences
                          ._competitionsRefsTable(db),
                      managerFromTypedResult: (p0) => $$GamesTableReferences(
                        db,
                        table,
                        p0,
                      ).competitionsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'game_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$GamesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GamesTable,
      GameRow,
      $$GamesTableFilterComposer,
      $$GamesTableOrderingComposer,
      $$GamesTableAnnotationComposer,
      $$GamesTableCreateCompanionBuilder,
      $$GamesTableUpdateCompanionBuilder,
      (GameRow, $$GamesTableReferences),
      GameRow,
      PrefetchHooks Function({bool competitionsRefs})
    >;
typedef $$PlayersTableCreateCompanionBuilder = PlayersCompanion Function({
  required String id,
  required String displayName,
  required String shortCode,
  required String badgeColorKey,
  Value<String?> avatarKey,
  Value<bool> isArchived,
  required int createdAt,
  required int updatedAt,
  Value<int> rowid,
});
typedef $$PlayersTableUpdateCompanionBuilder = PlayersCompanion Function({
  Value<String> id,
  Value<String> displayName,
  Value<String> shortCode,
  Value<String> badgeColorKey,
  Value<String?> avatarKey,
  Value<bool> isArchived,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int> rowid,
});

final class $$PlayersTableReferences
    extends BaseReferences<_$AppDatabase, $PlayersTable, PlayerRow> {
  $$PlayersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<
    $CompetitionParticipantsTable,
    List<CompetitionParticipantRow>
  >
  _competitionParticipantsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.competitionParticipants,
        aliasName: 'players__id__competition_participants__player_id',
      );

  $$CompetitionParticipantsTableProcessedTableManager
  get competitionParticipantsRefs {
    final manager = $$CompetitionParticipantsTableTableManager(
      $_db,
      $_db.competitionParticipants,
    ).filter((f) => f.playerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _competitionParticipantsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $CompetitionSquadMembersTable,
    List<CompetitionSquadMemberRow>
  >
  _competitionSquadMembersRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.competitionSquadMembers,
        aliasName: 'players__id__competition_squad_members__player_id',
      );

  $$CompetitionSquadMembersTableProcessedTableManager
  get competitionSquadMembersRefs {
    final manager = $$CompetitionSquadMembersTableTableManager(
      $_db,
      $_db.competitionSquadMembers,
    ).filter((f) => f.playerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _competitionSquadMembersRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MatchGoalEventsTable, List<MatchGoalEventRow>>
  _matchGoalEventsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.matchGoalEvents,
    aliasName: 'players__id__match_goal_events__scorer_player_id',
  );

  $$MatchGoalEventsTableProcessedTableManager get matchGoalEventsRefs {
    final manager = $$MatchGoalEventsTableTableManager(
      $_db,
      $_db.matchGoalEvents,
    ).filter((f) => f.scorerPlayerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _matchGoalEventsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PlayersTableFilterComposer
    extends Composer<_$AppDatabase, $PlayersTable> {
  $$PlayersTableFilterComposer({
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

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get shortCode => $composableBuilder(
    column: $table.shortCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get badgeColorKey => $composableBuilder(
    column: $table.badgeColorKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get avatarKey => $composableBuilder(
    column: $table.avatarKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> competitionParticipantsRefs(
    Expression<bool> Function($$CompetitionParticipantsTableFilterComposer f) f,
  ) {
    final $$CompetitionParticipantsTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.competitionParticipants,
          getReferencedColumn: (t) => t.playerId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$CompetitionParticipantsTableFilterComposer(
                $db: $db,
                $table: $db.competitionParticipants,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> competitionSquadMembersRefs(
    Expression<bool> Function($$CompetitionSquadMembersTableFilterComposer f) f,
  ) {
    final $$CompetitionSquadMembersTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.competitionSquadMembers,
          getReferencedColumn: (t) => t.playerId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$CompetitionSquadMembersTableFilterComposer(
                $db: $db,
                $table: $db.competitionSquadMembers,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> matchGoalEventsRefs(
    Expression<bool> Function($$MatchGoalEventsTableFilterComposer f) f,
  ) {
    final $$MatchGoalEventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.matchGoalEvents,
      getReferencedColumn: (t) => t.scorerPlayerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchGoalEventsTableFilterComposer(
            $db: $db,
            $table: $db.matchGoalEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PlayersTableOrderingComposer
    extends Composer<_$AppDatabase, $PlayersTable> {
  $$PlayersTableOrderingComposer({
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

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shortCode => $composableBuilder(
    column: $table.shortCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get badgeColorKey => $composableBuilder(
    column: $table.badgeColorKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get avatarKey => $composableBuilder(
    column: $table.avatarKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PlayersTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlayersTable> {
  $$PlayersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get shortCode =>
      $composableBuilder(column: $table.shortCode, builder: (column) => column);

  GeneratedColumn<String> get badgeColorKey => $composableBuilder(
    column: $table.badgeColorKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get avatarKey =>
      $composableBuilder(column: $table.avatarKey, builder: (column) => column);

  GeneratedColumn<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> competitionParticipantsRefs<T extends Object>(
    Expression<T> Function($$CompetitionParticipantsTableAnnotationComposer a)
    f,
  ) {
    final $$CompetitionParticipantsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.competitionParticipants,
          getReferencedColumn: (t) => t.playerId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$CompetitionParticipantsTableAnnotationComposer(
                $db: $db,
                $table: $db.competitionParticipants,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> competitionSquadMembersRefs<T extends Object>(
    Expression<T> Function($$CompetitionSquadMembersTableAnnotationComposer a)
    f,
  ) {
    final $$CompetitionSquadMembersTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.competitionSquadMembers,
          getReferencedColumn: (t) => t.playerId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$CompetitionSquadMembersTableAnnotationComposer(
                $db: $db,
                $table: $db.competitionSquadMembers,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> matchGoalEventsRefs<T extends Object>(
    Expression<T> Function($$MatchGoalEventsTableAnnotationComposer a) f,
  ) {
    final $$MatchGoalEventsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.matchGoalEvents,
      getReferencedColumn: (t) => t.scorerPlayerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchGoalEventsTableAnnotationComposer(
            $db: $db,
            $table: $db.matchGoalEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PlayersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlayersTable,
          PlayerRow,
          $$PlayersTableFilterComposer,
          $$PlayersTableOrderingComposer,
          $$PlayersTableAnnotationComposer,
          $$PlayersTableCreateCompanionBuilder,
          $$PlayersTableUpdateCompanionBuilder,
          (PlayerRow, $$PlayersTableReferences),
          PlayerRow,
          PrefetchHooks Function({
            bool competitionParticipantsRefs,
            bool competitionSquadMembersRefs,
            bool matchGoalEventsRefs,
          })
        > {
  $$PlayersTableTableManager(_$AppDatabase db, $PlayersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlayersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlayersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlayersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> displayName = const Value.absent(),
                Value<String> shortCode = const Value.absent(),
                Value<String> badgeColorKey = const Value.absent(),
                Value<String?> avatarKey = const Value.absent(),
                Value<bool> isArchived = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlayersCompanion(
                id: id,
                displayName: displayName,
                shortCode: shortCode,
                badgeColorKey: badgeColorKey,
                avatarKey: avatarKey,
                isArchived: isArchived,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String displayName,
                required String shortCode,
                required String badgeColorKey,
                Value<String?> avatarKey = const Value.absent(),
                Value<bool> isArchived = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => PlayersCompanion.insert(
                id: id,
                displayName: displayName,
                shortCode: shortCode,
                badgeColorKey: badgeColorKey,
                avatarKey: avatarKey,
                isArchived: isArchived,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlayersTable, PlayerRow>(table),
                  $$PlayersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                competitionParticipantsRefs = false,
                competitionSquadMembersRefs = false,
                matchGoalEventsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (competitionParticipantsRefs) db.competitionParticipants,
                    if (competitionSquadMembersRefs) db.competitionSquadMembers,
                    if (matchGoalEventsRefs) db.matchGoalEvents,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (competitionParticipantsRefs)
                        await $_getPrefetchedDataByColumns<
                          PlayerRow,
                          $PlayersTable,
                          CompetitionParticipantRow,
                          $CompetitionParticipantsTable
                        >(
                          currentTable: table,
                          referencedTable: $$PlayersTableReferences
                              ._competitionParticipantsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PlayersTableReferences(
                                db,
                                table,
                                p0,
                              ).competitionParticipantsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'player_id',
                          typedResults: items,
                        ),
                      if (competitionSquadMembersRefs)
                        await $_getPrefetchedDataByColumns<
                          PlayerRow,
                          $PlayersTable,
                          CompetitionSquadMemberRow,
                          $CompetitionSquadMembersTable
                        >(
                          currentTable: table,
                          referencedTable: $$PlayersTableReferences
                              ._competitionSquadMembersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PlayersTableReferences(
                                db,
                                table,
                                p0,
                              ).competitionSquadMembersRefs,
                          currentColumn: 'id',
                          referencedColumn: 'player_id',
                          typedResults: items,
                        ),
                      if (matchGoalEventsRefs)
                        await $_getPrefetchedDataByColumns<
                          PlayerRow,
                          $PlayersTable,
                          MatchGoalEventRow,
                          $MatchGoalEventsTable
                        >(
                          currentTable: table,
                          referencedTable: $$PlayersTableReferences
                              ._matchGoalEventsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PlayersTableReferences(
                                db,
                                table,
                                p0,
                              ).matchGoalEventsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'scorer_player_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$PlayersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlayersTable,
      PlayerRow,
      $$PlayersTableFilterComposer,
      $$PlayersTableOrderingComposer,
      $$PlayersTableAnnotationComposer,
      $$PlayersTableCreateCompanionBuilder,
      $$PlayersTableUpdateCompanionBuilder,
      (PlayerRow, $$PlayersTableReferences),
      PlayerRow,
      PrefetchHooks Function({
        bool competitionParticipantsRefs,
        bool competitionSquadMembersRefs,
        bool matchGoalEventsRefs,
      })
    >;
typedef $$CompetitionsTableCreateCompanionBuilder =
    CompetitionsCompanion Function({
      required String id,
      required String gameId,
      required String name,
      required String format,
      required String status,
      Value<int?> qualificationCutoff,
      required String scoringConfigJson,
      Value<int?> completedAt,
      required int createdAt,
      required int updatedAt,
      Value<int> rowid,
    });
typedef $$CompetitionsTableUpdateCompanionBuilder =
    CompetitionsCompanion Function({
      Value<String> id,
      Value<String> gameId,
      Value<String> name,
      Value<String> format,
      Value<String> status,
      Value<int?> qualificationCutoff,
      Value<String> scoringConfigJson,
      Value<int?> completedAt,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int> rowid,
    });

final class $$CompetitionsTableReferences
    extends BaseReferences<_$AppDatabase, $CompetitionsTable, CompetitionRow> {
  $$CompetitionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $GamesTable _gameIdTable(_$AppDatabase db) =>
      db.games.createAlias('competitions__game_id__games__id');

  $$GamesTableProcessedTableManager get gameId {
    final $_column = $_itemColumn<String>('game_id')!;

    final manager = $$GamesTableTableManager(
      $_db,
      $_db.games,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_gameIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<
    $CompetitionParticipantsTable,
    List<CompetitionParticipantRow>
  >
  _competitionParticipantsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.competitionParticipants,
        aliasName: 'competitions__id__competition_participants__competition_id',
      );

  $$CompetitionParticipantsTableProcessedTableManager
  get competitionParticipantsRefs {
    final manager = $$CompetitionParticipantsTableTableManager(
      $_db,
      $_db.competitionParticipants,
    ).filter((f) => f.competitionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _competitionParticipantsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $CompetitionSquadMembersTable,
    List<CompetitionSquadMemberRow>
  >
  _competitionSquadMembersRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.competitionSquadMembers,
        aliasName:
            'competitions__id__competition_squad_members__competition_id',
      );

  $$CompetitionSquadMembersTableProcessedTableManager
  get competitionSquadMembersRefs {
    final manager = $$CompetitionSquadMembersTableTableManager(
      $_db,
      $_db.competitionSquadMembers,
    ).filter((f) => f.competitionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _competitionSquadMembersRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MatchesTable, List<MatchRow>> _matchesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.matches,
    aliasName: 'competitions__id__matches__competition_id',
  );

  $$MatchesTableProcessedTableManager get matchesRefs {
    final manager = $$MatchesTableTableManager(
      $_db,
      $_db.matches,
    ).filter((f) => f.competitionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_matchesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MatchGoalEventsTable, List<MatchGoalEventRow>>
  _matchGoalEventsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.matchGoalEvents,
    aliasName: 'competitions__id__match_goal_events__competition_id',
  );

  $$MatchGoalEventsTableProcessedTableManager get matchGoalEventsRefs {
    final manager = $$MatchGoalEventsTableTableManager(
      $_db,
      $_db.matchGoalEvents,
    ).filter((f) => f.competitionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _matchGoalEventsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PointAdjustmentsTable, List<PointAdjustmentRow>>
  _pointAdjustmentsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.pointAdjustments,
    aliasName: 'competitions__id__point_adjustments__competition_id',
  );

  $$PointAdjustmentsTableProcessedTableManager get pointAdjustmentsRefs {
    final manager = $$PointAdjustmentsTableTableManager(
      $_db,
      $_db.pointAdjustments,
    ).filter((f) => f.competitionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _pointAdjustmentsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $StandingsSnapshotsTable,
    List<StandingsSnapshotRow>
  >
  _standingsSnapshotsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.standingsSnapshots,
        aliasName: 'competitions__id__standings_snapshots__competition_id',
      );

  $$StandingsSnapshotsTableProcessedTableManager get standingsSnapshotsRefs {
    final manager = $$StandingsSnapshotsTableTableManager(
      $_db,
      $_db.standingsSnapshots,
    ).filter((f) => f.competitionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _standingsSnapshotsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CompetitionsTableFilterComposer
    extends Composer<_$AppDatabase, $CompetitionsTable> {
  $$CompetitionsTableFilterComposer({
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

  ColumnFilters<String> get format => $composableBuilder(
    column: $table.format,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get qualificationCutoff => $composableBuilder(
    column: $table.qualificationCutoff,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get scoringConfigJson => $composableBuilder(
    column: $table.scoringConfigJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$GamesTableFilterComposer get gameId {
    final $$GamesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.gameId,
      referencedTable: $db.games,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GamesTableFilterComposer(
            $db: $db,
            $table: $db.games,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> competitionParticipantsRefs(
    Expression<bool> Function($$CompetitionParticipantsTableFilterComposer f) f,
  ) {
    final $$CompetitionParticipantsTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.competitionParticipants,
          getReferencedColumn: (t) => t.competitionId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$CompetitionParticipantsTableFilterComposer(
                $db: $db,
                $table: $db.competitionParticipants,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> competitionSquadMembersRefs(
    Expression<bool> Function($$CompetitionSquadMembersTableFilterComposer f) f,
  ) {
    final $$CompetitionSquadMembersTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.competitionSquadMembers,
          getReferencedColumn: (t) => t.competitionId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$CompetitionSquadMembersTableFilterComposer(
                $db: $db,
                $table: $db.competitionSquadMembers,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> matchesRefs(
    Expression<bool> Function($$MatchesTableFilterComposer f) f,
  ) {
    final $$MatchesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.matches,
      getReferencedColumn: (t) => t.competitionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchesTableFilterComposer(
            $db: $db,
            $table: $db.matches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> matchGoalEventsRefs(
    Expression<bool> Function($$MatchGoalEventsTableFilterComposer f) f,
  ) {
    final $$MatchGoalEventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.matchGoalEvents,
      getReferencedColumn: (t) => t.competitionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchGoalEventsTableFilterComposer(
            $db: $db,
            $table: $db.matchGoalEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> pointAdjustmentsRefs(
    Expression<bool> Function($$PointAdjustmentsTableFilterComposer f) f,
  ) {
    final $$PointAdjustmentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pointAdjustments,
      getReferencedColumn: (t) => t.competitionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PointAdjustmentsTableFilterComposer(
            $db: $db,
            $table: $db.pointAdjustments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> standingsSnapshotsRefs(
    Expression<bool> Function($$StandingsSnapshotsTableFilterComposer f) f,
  ) {
    final $$StandingsSnapshotsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.standingsSnapshots,
      getReferencedColumn: (t) => t.competitionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StandingsSnapshotsTableFilterComposer(
            $db: $db,
            $table: $db.standingsSnapshots,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CompetitionsTableOrderingComposer
    extends Composer<_$AppDatabase, $CompetitionsTable> {
  $$CompetitionsTableOrderingComposer({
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

  ColumnOrderings<String> get format => $composableBuilder(
    column: $table.format,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get qualificationCutoff => $composableBuilder(
    column: $table.qualificationCutoff,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get scoringConfigJson => $composableBuilder(
    column: $table.scoringConfigJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$GamesTableOrderingComposer get gameId {
    final $$GamesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.gameId,
      referencedTable: $db.games,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GamesTableOrderingComposer(
            $db: $db,
            $table: $db.games,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CompetitionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CompetitionsTable> {
  $$CompetitionsTableAnnotationComposer({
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

  GeneratedColumn<String> get format =>
      $composableBuilder(column: $table.format, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get qualificationCutoff => $composableBuilder(
    column: $table.qualificationCutoff,
    builder: (column) => column,
  );

  GeneratedColumn<String> get scoringConfigJson => $composableBuilder(
    column: $table.scoringConfigJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$GamesTableAnnotationComposer get gameId {
    final $$GamesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.gameId,
      referencedTable: $db.games,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GamesTableAnnotationComposer(
            $db: $db,
            $table: $db.games,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> competitionParticipantsRefs<T extends Object>(
    Expression<T> Function($$CompetitionParticipantsTableAnnotationComposer a)
    f,
  ) {
    final $$CompetitionParticipantsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.competitionParticipants,
          getReferencedColumn: (t) => t.competitionId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$CompetitionParticipantsTableAnnotationComposer(
                $db: $db,
                $table: $db.competitionParticipants,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> competitionSquadMembersRefs<T extends Object>(
    Expression<T> Function($$CompetitionSquadMembersTableAnnotationComposer a)
    f,
  ) {
    final $$CompetitionSquadMembersTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.competitionSquadMembers,
          getReferencedColumn: (t) => t.competitionId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$CompetitionSquadMembersTableAnnotationComposer(
                $db: $db,
                $table: $db.competitionSquadMembers,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> matchesRefs<T extends Object>(
    Expression<T> Function($$MatchesTableAnnotationComposer a) f,
  ) {
    final $$MatchesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.matches,
      getReferencedColumn: (t) => t.competitionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchesTableAnnotationComposer(
            $db: $db,
            $table: $db.matches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> matchGoalEventsRefs<T extends Object>(
    Expression<T> Function($$MatchGoalEventsTableAnnotationComposer a) f,
  ) {
    final $$MatchGoalEventsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.matchGoalEvents,
      getReferencedColumn: (t) => t.competitionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchGoalEventsTableAnnotationComposer(
            $db: $db,
            $table: $db.matchGoalEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> pointAdjustmentsRefs<T extends Object>(
    Expression<T> Function($$PointAdjustmentsTableAnnotationComposer a) f,
  ) {
    final $$PointAdjustmentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pointAdjustments,
      getReferencedColumn: (t) => t.competitionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PointAdjustmentsTableAnnotationComposer(
            $db: $db,
            $table: $db.pointAdjustments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> standingsSnapshotsRefs<T extends Object>(
    Expression<T> Function($$StandingsSnapshotsTableAnnotationComposer a) f,
  ) {
    final $$StandingsSnapshotsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.standingsSnapshots,
          getReferencedColumn: (t) => t.competitionId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$StandingsSnapshotsTableAnnotationComposer(
                $db: $db,
                $table: $db.standingsSnapshots,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$CompetitionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CompetitionsTable,
          CompetitionRow,
          $$CompetitionsTableFilterComposer,
          $$CompetitionsTableOrderingComposer,
          $$CompetitionsTableAnnotationComposer,
          $$CompetitionsTableCreateCompanionBuilder,
          $$CompetitionsTableUpdateCompanionBuilder,
          (CompetitionRow, $$CompetitionsTableReferences),
          CompetitionRow,
          PrefetchHooks Function({
            bool gameId,
            bool competitionParticipantsRefs,
            bool competitionSquadMembersRefs,
            bool matchesRefs,
            bool matchGoalEventsRefs,
            bool pointAdjustmentsRefs,
            bool standingsSnapshotsRefs,
          })
        > {
  $$CompetitionsTableTableManager(_$AppDatabase db, $CompetitionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CompetitionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CompetitionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CompetitionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> gameId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> format = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int?> qualificationCutoff = const Value.absent(),
                Value<String> scoringConfigJson = const Value.absent(),
                Value<int?> completedAt = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CompetitionsCompanion(
                id: id,
                gameId: gameId,
                name: name,
                format: format,
                status: status,
                qualificationCutoff: qualificationCutoff,
                scoringConfigJson: scoringConfigJson,
                completedAt: completedAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String gameId,
                required String name,
                required String format,
                required String status,
                Value<int?> qualificationCutoff = const Value.absent(),
                required String scoringConfigJson,
                Value<int?> completedAt = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => CompetitionsCompanion.insert(
                id: id,
                gameId: gameId,
                name: name,
                format: format,
                status: status,
                qualificationCutoff: qualificationCutoff,
                scoringConfigJson: scoringConfigJson,
                completedAt: completedAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CompetitionsTable, CompetitionRow>(table),
                  $$CompetitionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                gameId = false,
                competitionParticipantsRefs = false,
                competitionSquadMembersRefs = false,
                matchesRefs = false,
                matchGoalEventsRefs = false,
                pointAdjustmentsRefs = false,
                standingsSnapshotsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (competitionParticipantsRefs) db.competitionParticipants,
                    if (competitionSquadMembersRefs) db.competitionSquadMembers,
                    if (matchesRefs) db.matches,
                    if (matchGoalEventsRefs) db.matchGoalEvents,
                    if (pointAdjustmentsRefs) db.pointAdjustments,
                    if (standingsSnapshotsRefs) db.standingsSnapshots,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (gameId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.gameId,
                            referencedTable: $$CompetitionsTableReferences
                                ._gameIdTable(db),
                            referencedColumn: $$CompetitionsTableReferences
                                ._gameIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (competitionParticipantsRefs)
                        await $_getPrefetchedDataByColumns<
                          CompetitionRow,
                          $CompetitionsTable,
                          CompetitionParticipantRow,
                          $CompetitionParticipantsTable
                        >(
                          currentTable: table,
                          referencedTable: $$CompetitionsTableReferences
                              ._competitionParticipantsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CompetitionsTableReferences(
                                db,
                                table,
                                p0,
                              ).competitionParticipantsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'competition_id',
                          typedResults: items,
                        ),
                      if (competitionSquadMembersRefs)
                        await $_getPrefetchedDataByColumns<
                          CompetitionRow,
                          $CompetitionsTable,
                          CompetitionSquadMemberRow,
                          $CompetitionSquadMembersTable
                        >(
                          currentTable: table,
                          referencedTable: $$CompetitionsTableReferences
                              ._competitionSquadMembersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CompetitionsTableReferences(
                                db,
                                table,
                                p0,
                              ).competitionSquadMembersRefs,
                          currentColumn: 'id',
                          referencedColumn: 'competition_id',
                          typedResults: items,
                        ),
                      if (matchesRefs)
                        await $_getPrefetchedDataByColumns<
                          CompetitionRow,
                          $CompetitionsTable,
                          MatchRow,
                          $MatchesTable
                        >(
                          currentTable: table,
                          referencedTable: $$CompetitionsTableReferences
                              ._matchesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CompetitionsTableReferences(
                                db,
                                table,
                                p0,
                              ).matchesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'competition_id',
                          typedResults: items,
                        ),
                      if (matchGoalEventsRefs)
                        await $_getPrefetchedDataByColumns<
                          CompetitionRow,
                          $CompetitionsTable,
                          MatchGoalEventRow,
                          $MatchGoalEventsTable
                        >(
                          currentTable: table,
                          referencedTable: $$CompetitionsTableReferences
                              ._matchGoalEventsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CompetitionsTableReferences(
                                db,
                                table,
                                p0,
                              ).matchGoalEventsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'competition_id',
                          typedResults: items,
                        ),
                      if (pointAdjustmentsRefs)
                        await $_getPrefetchedDataByColumns<
                          CompetitionRow,
                          $CompetitionsTable,
                          PointAdjustmentRow,
                          $PointAdjustmentsTable
                        >(
                          currentTable: table,
                          referencedTable: $$CompetitionsTableReferences
                              ._pointAdjustmentsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CompetitionsTableReferences(
                                db,
                                table,
                                p0,
                              ).pointAdjustmentsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'competition_id',
                          typedResults: items,
                        ),
                      if (standingsSnapshotsRefs)
                        await $_getPrefetchedDataByColumns<
                          CompetitionRow,
                          $CompetitionsTable,
                          StandingsSnapshotRow,
                          $StandingsSnapshotsTable
                        >(
                          currentTable: table,
                          referencedTable: $$CompetitionsTableReferences
                              ._standingsSnapshotsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CompetitionsTableReferences(
                                db,
                                table,
                                p0,
                              ).standingsSnapshotsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'competition_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$CompetitionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CompetitionsTable,
      CompetitionRow,
      $$CompetitionsTableFilterComposer,
      $$CompetitionsTableOrderingComposer,
      $$CompetitionsTableAnnotationComposer,
      $$CompetitionsTableCreateCompanionBuilder,
      $$CompetitionsTableUpdateCompanionBuilder,
      (CompetitionRow, $$CompetitionsTableReferences),
      CompetitionRow,
      PrefetchHooks Function({
        bool gameId,
        bool competitionParticipantsRefs,
        bool competitionSquadMembersRefs,
        bool matchesRefs,
        bool matchGoalEventsRefs,
        bool pointAdjustmentsRefs,
        bool standingsSnapshotsRefs,
      })
    >;
typedef $$CompetitionParticipantsTableCreateCompanionBuilder =
    CompetitionParticipantsCompanion Function({
      required String id,
      required String competitionId,
      required String playerId,
      Value<String?> displayAlias,
      Value<String?> groupLabel,
      Value<int?> seed,
      required String status,
      required int joinedAt,
      Value<int> rowid,
    });
typedef $$CompetitionParticipantsTableUpdateCompanionBuilder =
    CompetitionParticipantsCompanion Function({
      Value<String> id,
      Value<String> competitionId,
      Value<String> playerId,
      Value<String?> displayAlias,
      Value<String?> groupLabel,
      Value<int?> seed,
      Value<String> status,
      Value<int> joinedAt,
      Value<int> rowid,
    });

final class $$CompetitionParticipantsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $CompetitionParticipantsTable,
          CompetitionParticipantRow
        > {
  $$CompetitionParticipantsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $CompetitionsTable _competitionIdTable(_$AppDatabase db) =>
      db.competitions.createAlias(
        'competition_participants__competition_id__competitions__id',
      );

  $$CompetitionsTableProcessedTableManager get competitionId {
    final $_column = $_itemColumn<String>('competition_id')!;

    final manager = $$CompetitionsTableTableManager(
      $_db,
      $_db.competitions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_competitionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $PlayersTable _playerIdTable(_$AppDatabase db) => db.players
      .createAlias('competition_participants__player_id__players__id');

  $$PlayersTableProcessedTableManager get playerId {
    final $_column = $_itemColumn<String>('player_id')!;

    final manager = $$PlayersTableTableManager(
      $_db,
      $_db.players,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_playerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<
    $CompetitionSquadMembersTable,
    List<CompetitionSquadMemberRow>
  >
  _competitionSquadMembersRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.competitionSquadMembers,
        aliasName: 'competition_participants__id__competition_squad_members__competition_participant_id',
      );

  $$CompetitionSquadMembersTableProcessedTableManager
  get competitionSquadMembersRefs {
    final manager =
        $$CompetitionSquadMembersTableTableManager(
          $_db,
          $_db.competitionSquadMembers,
        ).filter(
          (f) => f.competitionParticipantId.id.sqlEquals(
            $_itemColumn<String>('id')!,
          ),
        );

    final cache = $_typedResult.readTableOrNull(
      _competitionSquadMembersRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MatchParticipantsTable, List<MatchParticipantRow>>
  _matchParticipantsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.matchParticipants,
        aliasName: 'competition_participants__id__match_participants__competition_participant_id',
      );

  $$MatchParticipantsTableProcessedTableManager get matchParticipantsRefs {
    final manager =
        $$MatchParticipantsTableTableManager(
          $_db,
          $_db.matchParticipants,
        ).filter(
          (f) => f.competitionParticipantId.id.sqlEquals(
            $_itemColumn<String>('id')!,
          ),
        );

    final cache = $_typedResult.readTableOrNull(
      _matchParticipantsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MatchGoalEventsTable, List<MatchGoalEventRow>>
  _matchGoalEventsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.matchGoalEvents,
    aliasName: 'competition_participants__id__match_goal_events__competition_participant_id',
  );

  $$MatchGoalEventsTableProcessedTableManager get matchGoalEventsRefs {
    final manager =
        $$MatchGoalEventsTableTableManager($_db, $_db.matchGoalEvents).filter(
          (f) => f.competitionParticipantId.id.sqlEquals(
            $_itemColumn<String>('id')!,
          ),
        );

    final cache = $_typedResult.readTableOrNull(
      _matchGoalEventsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PointAdjustmentsTable, List<PointAdjustmentRow>>
  _pointAdjustmentsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.pointAdjustments,
    aliasName: 'competition_participants__id__point_adjustments__competition_participant_id',
  );

  $$PointAdjustmentsTableProcessedTableManager get pointAdjustmentsRefs {
    final manager =
        $$PointAdjustmentsTableTableManager($_db, $_db.pointAdjustments).filter(
          (f) => f.competitionParticipantId.id.sqlEquals(
            $_itemColumn<String>('id')!,
          ),
        );

    final cache = $_typedResult.readTableOrNull(
      _pointAdjustmentsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $StandingsSnapshotsTable,
    List<StandingsSnapshotRow>
  >
  _standingsSnapshotsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.standingsSnapshots,
        aliasName: 'competition_participants__id__standings_snapshots__competition_participant_id',
      );

  $$StandingsSnapshotsTableProcessedTableManager get standingsSnapshotsRefs {
    final manager =
        $$StandingsSnapshotsTableTableManager(
          $_db,
          $_db.standingsSnapshots,
        ).filter(
          (f) => f.competitionParticipantId.id.sqlEquals(
            $_itemColumn<String>('id')!,
          ),
        );

    final cache = $_typedResult.readTableOrNull(
      _standingsSnapshotsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CompetitionParticipantsTableFilterComposer
    extends Composer<_$AppDatabase, $CompetitionParticipantsTable> {
  $$CompetitionParticipantsTableFilterComposer({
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

  ColumnFilters<String> get displayAlias => $composableBuilder(
    column: $table.displayAlias,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get groupLabel => $composableBuilder(
    column: $table.groupLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seed => $composableBuilder(
    column: $table.seed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get joinedAt => $composableBuilder(
    column: $table.joinedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$CompetitionsTableFilterComposer get competitionId {
    final $$CompetitionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.competitionId,
      referencedTable: $db.competitions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CompetitionsTableFilterComposer(
            $db: $db,
            $table: $db.competitions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PlayersTableFilterComposer get playerId {
    final $$PlayersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playerId,
      referencedTable: $db.players,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayersTableFilterComposer(
            $db: $db,
            $table: $db.players,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> competitionSquadMembersRefs(
    Expression<bool> Function($$CompetitionSquadMembersTableFilterComposer f) f,
  ) {
    final $$CompetitionSquadMembersTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.competitionSquadMembers,
          getReferencedColumn: (t) => t.competitionParticipantId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$CompetitionSquadMembersTableFilterComposer(
                $db: $db,
                $table: $db.competitionSquadMembers,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> matchParticipantsRefs(
    Expression<bool> Function($$MatchParticipantsTableFilterComposer f) f,
  ) {
    final $$MatchParticipantsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.matchParticipants,
      getReferencedColumn: (t) => t.competitionParticipantId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchParticipantsTableFilterComposer(
            $db: $db,
            $table: $db.matchParticipants,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> matchGoalEventsRefs(
    Expression<bool> Function($$MatchGoalEventsTableFilterComposer f) f,
  ) {
    final $$MatchGoalEventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.matchGoalEvents,
      getReferencedColumn: (t) => t.competitionParticipantId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchGoalEventsTableFilterComposer(
            $db: $db,
            $table: $db.matchGoalEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> pointAdjustmentsRefs(
    Expression<bool> Function($$PointAdjustmentsTableFilterComposer f) f,
  ) {
    final $$PointAdjustmentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pointAdjustments,
      getReferencedColumn: (t) => t.competitionParticipantId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PointAdjustmentsTableFilterComposer(
            $db: $db,
            $table: $db.pointAdjustments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> standingsSnapshotsRefs(
    Expression<bool> Function($$StandingsSnapshotsTableFilterComposer f) f,
  ) {
    final $$StandingsSnapshotsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.standingsSnapshots,
      getReferencedColumn: (t) => t.competitionParticipantId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StandingsSnapshotsTableFilterComposer(
            $db: $db,
            $table: $db.standingsSnapshots,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CompetitionParticipantsTableOrderingComposer
    extends Composer<_$AppDatabase, $CompetitionParticipantsTable> {
  $$CompetitionParticipantsTableOrderingComposer({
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

  ColumnOrderings<String> get displayAlias => $composableBuilder(
    column: $table.displayAlias,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get groupLabel => $composableBuilder(
    column: $table.groupLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seed => $composableBuilder(
    column: $table.seed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get joinedAt => $composableBuilder(
    column: $table.joinedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$CompetitionsTableOrderingComposer get competitionId {
    final $$CompetitionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.competitionId,
      referencedTable: $db.competitions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CompetitionsTableOrderingComposer(
            $db: $db,
            $table: $db.competitions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PlayersTableOrderingComposer get playerId {
    final $$PlayersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playerId,
      referencedTable: $db.players,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayersTableOrderingComposer(
            $db: $db,
            $table: $db.players,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CompetitionParticipantsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CompetitionParticipantsTable> {
  $$CompetitionParticipantsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get displayAlias => $composableBuilder(
    column: $table.displayAlias,
    builder: (column) => column,
  );

  GeneratedColumn<String> get groupLabel => $composableBuilder(
    column: $table.groupLabel,
    builder: (column) => column,
  );

  GeneratedColumn<int> get seed =>
      $composableBuilder(column: $table.seed, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get joinedAt =>
      $composableBuilder(column: $table.joinedAt, builder: (column) => column);

  $$CompetitionsTableAnnotationComposer get competitionId {
    final $$CompetitionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.competitionId,
      referencedTable: $db.competitions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CompetitionsTableAnnotationComposer(
            $db: $db,
            $table: $db.competitions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PlayersTableAnnotationComposer get playerId {
    final $$PlayersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playerId,
      referencedTable: $db.players,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayersTableAnnotationComposer(
            $db: $db,
            $table: $db.players,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> competitionSquadMembersRefs<T extends Object>(
    Expression<T> Function($$CompetitionSquadMembersTableAnnotationComposer a)
    f,
  ) {
    final $$CompetitionSquadMembersTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.competitionSquadMembers,
          getReferencedColumn: (t) => t.competitionParticipantId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$CompetitionSquadMembersTableAnnotationComposer(
                $db: $db,
                $table: $db.competitionSquadMembers,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> matchParticipantsRefs<T extends Object>(
    Expression<T> Function($$MatchParticipantsTableAnnotationComposer a) f,
  ) {
    final $$MatchParticipantsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.matchParticipants,
          getReferencedColumn: (t) => t.competitionParticipantId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$MatchParticipantsTableAnnotationComposer(
                $db: $db,
                $table: $db.matchParticipants,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> matchGoalEventsRefs<T extends Object>(
    Expression<T> Function($$MatchGoalEventsTableAnnotationComposer a) f,
  ) {
    final $$MatchGoalEventsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.matchGoalEvents,
      getReferencedColumn: (t) => t.competitionParticipantId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchGoalEventsTableAnnotationComposer(
            $db: $db,
            $table: $db.matchGoalEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> pointAdjustmentsRefs<T extends Object>(
    Expression<T> Function($$PointAdjustmentsTableAnnotationComposer a) f,
  ) {
    final $$PointAdjustmentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pointAdjustments,
      getReferencedColumn: (t) => t.competitionParticipantId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PointAdjustmentsTableAnnotationComposer(
            $db: $db,
            $table: $db.pointAdjustments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> standingsSnapshotsRefs<T extends Object>(
    Expression<T> Function($$StandingsSnapshotsTableAnnotationComposer a) f,
  ) {
    final $$StandingsSnapshotsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.standingsSnapshots,
          getReferencedColumn: (t) => t.competitionParticipantId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$StandingsSnapshotsTableAnnotationComposer(
                $db: $db,
                $table: $db.standingsSnapshots,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$CompetitionParticipantsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CompetitionParticipantsTable,
          CompetitionParticipantRow,
          $$CompetitionParticipantsTableFilterComposer,
          $$CompetitionParticipantsTableOrderingComposer,
          $$CompetitionParticipantsTableAnnotationComposer,
          $$CompetitionParticipantsTableCreateCompanionBuilder,
          $$CompetitionParticipantsTableUpdateCompanionBuilder,
          (CompetitionParticipantRow, $$CompetitionParticipantsTableReferences),
          CompetitionParticipantRow,
          PrefetchHooks Function({
            bool competitionId,
            bool playerId,
            bool competitionSquadMembersRefs,
            bool matchParticipantsRefs,
            bool matchGoalEventsRefs,
            bool pointAdjustmentsRefs,
            bool standingsSnapshotsRefs,
          })
        > {
  $$CompetitionParticipantsTableTableManager(
    _$AppDatabase db,
    $CompetitionParticipantsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CompetitionParticipantsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$CompetitionParticipantsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$CompetitionParticipantsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> competitionId = const Value.absent(),
                Value<String> playerId = const Value.absent(),
                Value<String?> displayAlias = const Value.absent(),
                Value<String?> groupLabel = const Value.absent(),
                Value<int?> seed = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> joinedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CompetitionParticipantsCompanion(
                id: id,
                competitionId: competitionId,
                playerId: playerId,
                displayAlias: displayAlias,
                groupLabel: groupLabel,
                seed: seed,
                status: status,
                joinedAt: joinedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String competitionId,
                required String playerId,
                Value<String?> displayAlias = const Value.absent(),
                Value<String?> groupLabel = const Value.absent(),
                Value<int?> seed = const Value.absent(),
                required String status,
                required int joinedAt,
                Value<int> rowid = const Value.absent(),
              }) => CompetitionParticipantsCompanion.insert(
                id: id,
                competitionId: competitionId,
                playerId: playerId,
                displayAlias: displayAlias,
                groupLabel: groupLabel,
                seed: seed,
                status: status,
                joinedAt: joinedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $CompetitionParticipantsTable,
                    CompetitionParticipantRow
                  >(table),
                  $$CompetitionParticipantsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                competitionId = false,
                playerId = false,
                competitionSquadMembersRefs = false,
                matchParticipantsRefs = false,
                matchGoalEventsRefs = false,
                pointAdjustmentsRefs = false,
                standingsSnapshotsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (competitionSquadMembersRefs) db.competitionSquadMembers,
                    if (matchParticipantsRefs) db.matchParticipants,
                    if (matchGoalEventsRefs) db.matchGoalEvents,
                    if (pointAdjustmentsRefs) db.pointAdjustments,
                    if (standingsSnapshotsRefs) db.standingsSnapshots,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (competitionId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.competitionId,
                            referencedTable:
                                $$CompetitionParticipantsTableReferences
                                    ._competitionIdTable(db),
                            referencedColumn:
                                $$CompetitionParticipantsTableReferences
                                    ._competitionIdTable(db)
                                    .id,
                          ) as T;
                        }
                        if (playerId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.playerId,
                            referencedTable:
                                $$CompetitionParticipantsTableReferences
                                    ._playerIdTable(db),
                            referencedColumn:
                                $$CompetitionParticipantsTableReferences
                                    ._playerIdTable(db)
                                    .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (competitionSquadMembersRefs)
                        await $_getPrefetchedDataByColumns<
                          CompetitionParticipantRow,
                          $CompetitionParticipantsTable,
                          CompetitionSquadMemberRow,
                          $CompetitionSquadMembersTable
                        >(
                          currentTable: table,
                          referencedTable:
                              $$CompetitionParticipantsTableReferences
                                  ._competitionSquadMembersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CompetitionParticipantsTableReferences(
                                db,
                                table,
                                p0,
                              ).competitionSquadMembersRefs,
                          currentColumn: 'id',
                          referencedColumn: 'competition_participant_id',
                          typedResults: items,
                        ),
                      if (matchParticipantsRefs)
                        await $_getPrefetchedDataByColumns<
                          CompetitionParticipantRow,
                          $CompetitionParticipantsTable,
                          MatchParticipantRow,
                          $MatchParticipantsTable
                        >(
                          currentTable: table,
                          referencedTable:
                              $$CompetitionParticipantsTableReferences
                                  ._matchParticipantsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CompetitionParticipantsTableReferences(
                                db,
                                table,
                                p0,
                              ).matchParticipantsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'competition_participant_id',
                          typedResults: items,
                        ),
                      if (matchGoalEventsRefs)
                        await $_getPrefetchedDataByColumns<
                          CompetitionParticipantRow,
                          $CompetitionParticipantsTable,
                          MatchGoalEventRow,
                          $MatchGoalEventsTable
                        >(
                          currentTable: table,
                          referencedTable:
                              $$CompetitionParticipantsTableReferences
                                  ._matchGoalEventsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CompetitionParticipantsTableReferences(
                                db,
                                table,
                                p0,
                              ).matchGoalEventsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'competition_participant_id',
                          typedResults: items,
                        ),
                      if (pointAdjustmentsRefs)
                        await $_getPrefetchedDataByColumns<
                          CompetitionParticipantRow,
                          $CompetitionParticipantsTable,
                          PointAdjustmentRow,
                          $PointAdjustmentsTable
                        >(
                          currentTable: table,
                          referencedTable:
                              $$CompetitionParticipantsTableReferences
                                  ._pointAdjustmentsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CompetitionParticipantsTableReferences(
                                db,
                                table,
                                p0,
                              ).pointAdjustmentsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'competition_participant_id',
                          typedResults: items,
                        ),
                      if (standingsSnapshotsRefs)
                        await $_getPrefetchedDataByColumns<
                          CompetitionParticipantRow,
                          $CompetitionParticipantsTable,
                          StandingsSnapshotRow,
                          $StandingsSnapshotsTable
                        >(
                          currentTable: table,
                          referencedTable:
                              $$CompetitionParticipantsTableReferences
                                  ._standingsSnapshotsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CompetitionParticipantsTableReferences(
                                db,
                                table,
                                p0,
                              ).standingsSnapshotsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'competition_participant_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$CompetitionParticipantsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CompetitionParticipantsTable,
      CompetitionParticipantRow,
      $$CompetitionParticipantsTableFilterComposer,
      $$CompetitionParticipantsTableOrderingComposer,
      $$CompetitionParticipantsTableAnnotationComposer,
      $$CompetitionParticipantsTableCreateCompanionBuilder,
      $$CompetitionParticipantsTableUpdateCompanionBuilder,
      (CompetitionParticipantRow, $$CompetitionParticipantsTableReferences),
      CompetitionParticipantRow,
      PrefetchHooks Function({
        bool competitionId,
        bool playerId,
        bool competitionSquadMembersRefs,
        bool matchParticipantsRefs,
        bool matchGoalEventsRefs,
        bool pointAdjustmentsRefs,
        bool standingsSnapshotsRefs,
      })
    >;
typedef $$CompetitionSquadMembersTableCreateCompanionBuilder =
    CompetitionSquadMembersCompanion Function({
      required String id,
      required String competitionId,
      required String competitionParticipantId,
      required String playerId,
      Value<String?> roleLabel,
      required int joinedAt,
      Value<int> rowid,
    });
typedef $$CompetitionSquadMembersTableUpdateCompanionBuilder =
    CompetitionSquadMembersCompanion Function({
      Value<String> id,
      Value<String> competitionId,
      Value<String> competitionParticipantId,
      Value<String> playerId,
      Value<String?> roleLabel,
      Value<int> joinedAt,
      Value<int> rowid,
    });

final class $$CompetitionSquadMembersTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $CompetitionSquadMembersTable,
          CompetitionSquadMemberRow
        > {
  $$CompetitionSquadMembersTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $CompetitionsTable _competitionIdTable(_$AppDatabase db) =>
      db.competitions.createAlias(
        'competition_squad_members__competition_id__competitions__id',
      );

  $$CompetitionsTableProcessedTableManager get competitionId {
    final $_column = $_itemColumn<String>('competition_id')!;

    final manager = $$CompetitionsTableTableManager(
      $_db,
      $_db.competitions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_competitionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CompetitionParticipantsTable _competitionParticipantIdTable(
    _$AppDatabase db,
  ) => db.competitionParticipants.createAlias(
    'competition_squad_members__competition_participant_id__competition_participants__id',
  );

  $$CompetitionParticipantsTableProcessedTableManager
  get competitionParticipantId {
    final $_column = $_itemColumn<String>('competition_participant_id')!;

    final manager = $$CompetitionParticipantsTableTableManager(
      $_db,
      $_db.competitionParticipants,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(
      _competitionParticipantIdTable($_db),
    );
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $PlayersTable _playerIdTable(_$AppDatabase db) => db.players
      .createAlias('competition_squad_members__player_id__players__id');

  $$PlayersTableProcessedTableManager get playerId {
    final $_column = $_itemColumn<String>('player_id')!;

    final manager = $$PlayersTableTableManager(
      $_db,
      $_db.players,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_playerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$CompetitionSquadMembersTableFilterComposer
    extends Composer<_$AppDatabase, $CompetitionSquadMembersTable> {
  $$CompetitionSquadMembersTableFilterComposer({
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

  ColumnFilters<String> get roleLabel => $composableBuilder(
    column: $table.roleLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get joinedAt => $composableBuilder(
    column: $table.joinedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$CompetitionsTableFilterComposer get competitionId {
    final $$CompetitionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.competitionId,
      referencedTable: $db.competitions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CompetitionsTableFilterComposer(
            $db: $db,
            $table: $db.competitions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CompetitionParticipantsTableFilterComposer get competitionParticipantId {
    final $$CompetitionParticipantsTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.competitionParticipantId,
          referencedTable: $db.competitionParticipants,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$CompetitionParticipantsTableFilterComposer(
                $db: $db,
                $table: $db.competitionParticipants,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$PlayersTableFilterComposer get playerId {
    final $$PlayersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playerId,
      referencedTable: $db.players,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayersTableFilterComposer(
            $db: $db,
            $table: $db.players,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CompetitionSquadMembersTableOrderingComposer
    extends Composer<_$AppDatabase, $CompetitionSquadMembersTable> {
  $$CompetitionSquadMembersTableOrderingComposer({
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

  ColumnOrderings<String> get roleLabel => $composableBuilder(
    column: $table.roleLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get joinedAt => $composableBuilder(
    column: $table.joinedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$CompetitionsTableOrderingComposer get competitionId {
    final $$CompetitionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.competitionId,
      referencedTable: $db.competitions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CompetitionsTableOrderingComposer(
            $db: $db,
            $table: $db.competitions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CompetitionParticipantsTableOrderingComposer get competitionParticipantId {
    final $$CompetitionParticipantsTableOrderingComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.competitionParticipantId,
          referencedTable: $db.competitionParticipants,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$CompetitionParticipantsTableOrderingComposer(
                $db: $db,
                $table: $db.competitionParticipants,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$PlayersTableOrderingComposer get playerId {
    final $$PlayersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playerId,
      referencedTable: $db.players,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayersTableOrderingComposer(
            $db: $db,
            $table: $db.players,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CompetitionSquadMembersTableAnnotationComposer
    extends Composer<_$AppDatabase, $CompetitionSquadMembersTable> {
  $$CompetitionSquadMembersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get roleLabel =>
      $composableBuilder(column: $table.roleLabel, builder: (column) => column);

  GeneratedColumn<int> get joinedAt =>
      $composableBuilder(column: $table.joinedAt, builder: (column) => column);

  $$CompetitionsTableAnnotationComposer get competitionId {
    final $$CompetitionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.competitionId,
      referencedTable: $db.competitions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CompetitionsTableAnnotationComposer(
            $db: $db,
            $table: $db.competitions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CompetitionParticipantsTableAnnotationComposer
  get competitionParticipantId {
    final $$CompetitionParticipantsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.competitionParticipantId,
          referencedTable: $db.competitionParticipants,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$CompetitionParticipantsTableAnnotationComposer(
                $db: $db,
                $table: $db.competitionParticipants,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$PlayersTableAnnotationComposer get playerId {
    final $$PlayersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playerId,
      referencedTable: $db.players,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayersTableAnnotationComposer(
            $db: $db,
            $table: $db.players,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CompetitionSquadMembersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CompetitionSquadMembersTable,
          CompetitionSquadMemberRow,
          $$CompetitionSquadMembersTableFilterComposer,
          $$CompetitionSquadMembersTableOrderingComposer,
          $$CompetitionSquadMembersTableAnnotationComposer,
          $$CompetitionSquadMembersTableCreateCompanionBuilder,
          $$CompetitionSquadMembersTableUpdateCompanionBuilder,
          (CompetitionSquadMemberRow, $$CompetitionSquadMembersTableReferences),
          CompetitionSquadMemberRow,
          PrefetchHooks Function({
            bool competitionId,
            bool competitionParticipantId,
            bool playerId,
          })
        > {
  $$CompetitionSquadMembersTableTableManager(
    _$AppDatabase db,
    $CompetitionSquadMembersTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CompetitionSquadMembersTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$CompetitionSquadMembersTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$CompetitionSquadMembersTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> competitionId = const Value.absent(),
                Value<String> competitionParticipantId = const Value.absent(),
                Value<String> playerId = const Value.absent(),
                Value<String?> roleLabel = const Value.absent(),
                Value<int> joinedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CompetitionSquadMembersCompanion(
                id: id,
                competitionId: competitionId,
                competitionParticipantId: competitionParticipantId,
                playerId: playerId,
                roleLabel: roleLabel,
                joinedAt: joinedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String competitionId,
                required String competitionParticipantId,
                required String playerId,
                Value<String?> roleLabel = const Value.absent(),
                required int joinedAt,
                Value<int> rowid = const Value.absent(),
              }) => CompetitionSquadMembersCompanion.insert(
                id: id,
                competitionId: competitionId,
                competitionParticipantId: competitionParticipantId,
                playerId: playerId,
                roleLabel: roleLabel,
                joinedAt: joinedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $CompetitionSquadMembersTable,
                    CompetitionSquadMemberRow
                  >(table),
                  $$CompetitionSquadMembersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                competitionId = false,
                competitionParticipantId = false,
                playerId = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (competitionId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.competitionId,
                            referencedTable:
                                $$CompetitionSquadMembersTableReferences
                                    ._competitionIdTable(db),
                            referencedColumn:
                                $$CompetitionSquadMembersTableReferences
                                    ._competitionIdTable(db)
                                    .id,
                          ) as T;
                        }
                        if (competitionParticipantId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.competitionParticipantId,
                            referencedTable:
                                $$CompetitionSquadMembersTableReferences
                                    ._competitionParticipantIdTable(db),
                            referencedColumn:
                                $$CompetitionSquadMembersTableReferences
                                    ._competitionParticipantIdTable(db)
                                    .id,
                          ) as T;
                        }
                        if (playerId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.playerId,
                            referencedTable:
                                $$CompetitionSquadMembersTableReferences
                                    ._playerIdTable(db),
                            referencedColumn:
                                $$CompetitionSquadMembersTableReferences
                                    ._playerIdTable(db)
                                    .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [];
                  },
                );
              },
        ),
      );
}

typedef $$CompetitionSquadMembersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CompetitionSquadMembersTable,
      CompetitionSquadMemberRow,
      $$CompetitionSquadMembersTableFilterComposer,
      $$CompetitionSquadMembersTableOrderingComposer,
      $$CompetitionSquadMembersTableAnnotationComposer,
      $$CompetitionSquadMembersTableCreateCompanionBuilder,
      $$CompetitionSquadMembersTableUpdateCompanionBuilder,
      (CompetitionSquadMemberRow, $$CompetitionSquadMembersTableReferences),
      CompetitionSquadMemberRow,
      PrefetchHooks Function({
        bool competitionId,
        bool competitionParticipantId,
        bool playerId,
      })
    >;
typedef $$MatchesTableCreateCompanionBuilder = MatchesCompanion Function({
  required String id,
  required String competitionId,
  required String stage,
  Value<int> roundNumber,
  Value<String?> matchLabel,
  Value<String?> venueLabel,
  Value<int?> bracketSlot,
  Value<String?> feederMatch1Id,
  Value<String?> feederMatch2Id,
  required String status,
  Value<int?> scheduledAt,
  Value<int?> playedAt,
  Value<String?> notes,
  Value<int> version,
  required int createdAt,
  required int updatedAt,
  Value<int> rowid,
});
typedef $$MatchesTableUpdateCompanionBuilder = MatchesCompanion Function({
  Value<String> id,
  Value<String> competitionId,
  Value<String> stage,
  Value<int> roundNumber,
  Value<String?> matchLabel,
  Value<String?> venueLabel,
  Value<int?> bracketSlot,
  Value<String?> feederMatch1Id,
  Value<String?> feederMatch2Id,
  Value<String> status,
  Value<int?> scheduledAt,
  Value<int?> playedAt,
  Value<String?> notes,
  Value<int> version,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int> rowid,
});

final class $$MatchesTableReferences
    extends BaseReferences<_$AppDatabase, $MatchesTable, MatchRow> {
  $$MatchesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CompetitionsTable _competitionIdTable(_$AppDatabase db) =>
      db.competitions.createAlias('matches__competition_id__competitions__id');

  $$CompetitionsTableProcessedTableManager get competitionId {
    final $_column = $_itemColumn<String>('competition_id')!;

    final manager = $$CompetitionsTableTableManager(
      $_db,
      $_db.competitions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_competitionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$MatchParticipantsTable, List<MatchParticipantRow>>
  _matchParticipantsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.matchParticipants,
        aliasName: 'matches__id__match_participants__match_id',
      );

  $$MatchParticipantsTableProcessedTableManager get matchParticipantsRefs {
    final manager = $$MatchParticipantsTableTableManager(
      $_db,
      $_db.matchParticipants,
    ).filter((f) => f.matchId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _matchParticipantsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MatchGoalEventsTable, List<MatchGoalEventRow>>
  _matchGoalEventsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.matchGoalEvents,
    aliasName: 'matches__id__match_goal_events__match_id',
  );

  $$MatchGoalEventsTableProcessedTableManager get matchGoalEventsRefs {
    final manager = $$MatchGoalEventsTableTableManager(
      $_db,
      $_db.matchGoalEvents,
    ).filter((f) => f.matchId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _matchGoalEventsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $FootballMatchDetailsTableTable,
    List<FootballMatchDetailRow>
  >
  _footballMatchDetailsTableRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.footballMatchDetailsTable,
        aliasName: 'matches__id__football_match_details__match_id',
      );

  $$FootballMatchDetailsTableTableProcessedTableManager
  get footballMatchDetailsTableRefs {
    final manager = $$FootballMatchDetailsTableTableTableManager(
      $_db,
      $_db.footballMatchDetailsTable,
    ).filter((f) => f.matchId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _footballMatchDetailsTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $CricketMatchDetailsTableTable,
    List<CricketMatchDetailRow>
  >
  _cricketMatchDetailsTableRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.cricketMatchDetailsTable,
        aliasName: 'matches__id__cricket_match_details__match_id',
      );

  $$CricketMatchDetailsTableTableProcessedTableManager
  get cricketMatchDetailsTableRefs {
    final manager = $$CricketMatchDetailsTableTableTableManager(
      $_db,
      $_db.cricketMatchDetailsTable,
    ).filter((f) => f.matchId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _cricketMatchDetailsTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$MatchesTableFilterComposer
    extends Composer<_$AppDatabase, $MatchesTable> {
  $$MatchesTableFilterComposer({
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

  ColumnFilters<String> get stage => $composableBuilder(
    column: $table.stage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get roundNumber => $composableBuilder(
    column: $table.roundNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get matchLabel => $composableBuilder(
    column: $table.matchLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get venueLabel => $composableBuilder(
    column: $table.venueLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bracketSlot => $composableBuilder(
    column: $table.bracketSlot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get feederMatch1Id => $composableBuilder(
    column: $table.feederMatch1Id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get feederMatch2Id => $composableBuilder(
    column: $table.feederMatch2Id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get scheduledAt => $composableBuilder(
    column: $table.scheduledAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get playedAt => $composableBuilder(
    column: $table.playedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$CompetitionsTableFilterComposer get competitionId {
    final $$CompetitionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.competitionId,
      referencedTable: $db.competitions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CompetitionsTableFilterComposer(
            $db: $db,
            $table: $db.competitions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> matchParticipantsRefs(
    Expression<bool> Function($$MatchParticipantsTableFilterComposer f) f,
  ) {
    final $$MatchParticipantsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.matchParticipants,
      getReferencedColumn: (t) => t.matchId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchParticipantsTableFilterComposer(
            $db: $db,
            $table: $db.matchParticipants,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> matchGoalEventsRefs(
    Expression<bool> Function($$MatchGoalEventsTableFilterComposer f) f,
  ) {
    final $$MatchGoalEventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.matchGoalEvents,
      getReferencedColumn: (t) => t.matchId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchGoalEventsTableFilterComposer(
            $db: $db,
            $table: $db.matchGoalEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> footballMatchDetailsTableRefs(
    Expression<bool> Function($$FootballMatchDetailsTableTableFilterComposer f)
    f,
  ) {
    final $$FootballMatchDetailsTableTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.footballMatchDetailsTable,
          getReferencedColumn: (t) => t.matchId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$FootballMatchDetailsTableTableFilterComposer(
                $db: $db,
                $table: $db.footballMatchDetailsTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> cricketMatchDetailsTableRefs(
    Expression<bool> Function($$CricketMatchDetailsTableTableFilterComposer f)
    f,
  ) {
    final $$CricketMatchDetailsTableTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.cricketMatchDetailsTable,
          getReferencedColumn: (t) => t.matchId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$CricketMatchDetailsTableTableFilterComposer(
                $db: $db,
                $table: $db.cricketMatchDetailsTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$MatchesTableOrderingComposer
    extends Composer<_$AppDatabase, $MatchesTable> {
  $$MatchesTableOrderingComposer({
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

  ColumnOrderings<String> get stage => $composableBuilder(
    column: $table.stage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get roundNumber => $composableBuilder(
    column: $table.roundNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get matchLabel => $composableBuilder(
    column: $table.matchLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get venueLabel => $composableBuilder(
    column: $table.venueLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bracketSlot => $composableBuilder(
    column: $table.bracketSlot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get feederMatch1Id => $composableBuilder(
    column: $table.feederMatch1Id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get feederMatch2Id => $composableBuilder(
    column: $table.feederMatch2Id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get scheduledAt => $composableBuilder(
    column: $table.scheduledAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get playedAt => $composableBuilder(
    column: $table.playedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$CompetitionsTableOrderingComposer get competitionId {
    final $$CompetitionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.competitionId,
      referencedTable: $db.competitions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CompetitionsTableOrderingComposer(
            $db: $db,
            $table: $db.competitions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MatchesTableAnnotationComposer
    extends Composer<_$AppDatabase, $MatchesTable> {
  $$MatchesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get stage =>
      $composableBuilder(column: $table.stage, builder: (column) => column);

  GeneratedColumn<int> get roundNumber => $composableBuilder(
    column: $table.roundNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get matchLabel => $composableBuilder(
    column: $table.matchLabel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get venueLabel => $composableBuilder(
    column: $table.venueLabel,
    builder: (column) => column,
  );

  GeneratedColumn<int> get bracketSlot => $composableBuilder(
    column: $table.bracketSlot,
    builder: (column) => column,
  );

  GeneratedColumn<String> get feederMatch1Id => $composableBuilder(
    column: $table.feederMatch1Id,
    builder: (column) => column,
  );

  GeneratedColumn<String> get feederMatch2Id => $composableBuilder(
    column: $table.feederMatch2Id,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get scheduledAt => $composableBuilder(
    column: $table.scheduledAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get playedAt =>
      $composableBuilder(column: $table.playedAt, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$CompetitionsTableAnnotationComposer get competitionId {
    final $$CompetitionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.competitionId,
      referencedTable: $db.competitions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CompetitionsTableAnnotationComposer(
            $db: $db,
            $table: $db.competitions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> matchParticipantsRefs<T extends Object>(
    Expression<T> Function($$MatchParticipantsTableAnnotationComposer a) f,
  ) {
    final $$MatchParticipantsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.matchParticipants,
          getReferencedColumn: (t) => t.matchId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$MatchParticipantsTableAnnotationComposer(
                $db: $db,
                $table: $db.matchParticipants,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> matchGoalEventsRefs<T extends Object>(
    Expression<T> Function($$MatchGoalEventsTableAnnotationComposer a) f,
  ) {
    final $$MatchGoalEventsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.matchGoalEvents,
      getReferencedColumn: (t) => t.matchId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchGoalEventsTableAnnotationComposer(
            $db: $db,
            $table: $db.matchGoalEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> footballMatchDetailsTableRefs<T extends Object>(
    Expression<T> Function($$FootballMatchDetailsTableTableAnnotationComposer a)
    f,
  ) {
    final $$FootballMatchDetailsTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.footballMatchDetailsTable,
          getReferencedColumn: (t) => t.matchId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$FootballMatchDetailsTableTableAnnotationComposer(
                $db: $db,
                $table: $db.footballMatchDetailsTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> cricketMatchDetailsTableRefs<T extends Object>(
    Expression<T> Function($$CricketMatchDetailsTableTableAnnotationComposer a)
    f,
  ) {
    final $$CricketMatchDetailsTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.cricketMatchDetailsTable,
          getReferencedColumn: (t) => t.matchId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$CricketMatchDetailsTableTableAnnotationComposer(
                $db: $db,
                $table: $db.cricketMatchDetailsTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$MatchesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MatchesTable,
          MatchRow,
          $$MatchesTableFilterComposer,
          $$MatchesTableOrderingComposer,
          $$MatchesTableAnnotationComposer,
          $$MatchesTableCreateCompanionBuilder,
          $$MatchesTableUpdateCompanionBuilder,
          (MatchRow, $$MatchesTableReferences),
          MatchRow,
          PrefetchHooks Function({
            bool competitionId,
            bool matchParticipantsRefs,
            bool matchGoalEventsRefs,
            bool footballMatchDetailsTableRefs,
            bool cricketMatchDetailsTableRefs,
          })
        > {
  $$MatchesTableTableManager(_$AppDatabase db, $MatchesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MatchesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MatchesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MatchesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> competitionId = const Value.absent(),
                Value<String> stage = const Value.absent(),
                Value<int> roundNumber = const Value.absent(),
                Value<String?> matchLabel = const Value.absent(),
                Value<String?> venueLabel = const Value.absent(),
                Value<int?> bracketSlot = const Value.absent(),
                Value<String?> feederMatch1Id = const Value.absent(),
                Value<String?> feederMatch2Id = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int?> scheduledAt = const Value.absent(),
                Value<int?> playedAt = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MatchesCompanion(
                id: id,
                competitionId: competitionId,
                stage: stage,
                roundNumber: roundNumber,
                matchLabel: matchLabel,
                venueLabel: venueLabel,
                bracketSlot: bracketSlot,
                feederMatch1Id: feederMatch1Id,
                feederMatch2Id: feederMatch2Id,
                status: status,
                scheduledAt: scheduledAt,
                playedAt: playedAt,
                notes: notes,
                version: version,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String competitionId,
                required String stage,
                Value<int> roundNumber = const Value.absent(),
                Value<String?> matchLabel = const Value.absent(),
                Value<String?> venueLabel = const Value.absent(),
                Value<int?> bracketSlot = const Value.absent(),
                Value<String?> feederMatch1Id = const Value.absent(),
                Value<String?> feederMatch2Id = const Value.absent(),
                required String status,
                Value<int?> scheduledAt = const Value.absent(),
                Value<int?> playedAt = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int> version = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => MatchesCompanion.insert(
                id: id,
                competitionId: competitionId,
                stage: stage,
                roundNumber: roundNumber,
                matchLabel: matchLabel,
                venueLabel: venueLabel,
                bracketSlot: bracketSlot,
                feederMatch1Id: feederMatch1Id,
                feederMatch2Id: feederMatch2Id,
                status: status,
                scheduledAt: scheduledAt,
                playedAt: playedAt,
                notes: notes,
                version: version,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MatchesTable, MatchRow>(table),
                  $$MatchesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                competitionId = false,
                matchParticipantsRefs = false,
                matchGoalEventsRefs = false,
                footballMatchDetailsTableRefs = false,
                cricketMatchDetailsTableRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (matchParticipantsRefs) db.matchParticipants,
                    if (matchGoalEventsRefs) db.matchGoalEvents,
                    if (footballMatchDetailsTableRefs)
                      db.footballMatchDetailsTable,
                    if (cricketMatchDetailsTableRefs)
                      db.cricketMatchDetailsTable,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (competitionId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.competitionId,
                            referencedTable: $$MatchesTableReferences
                                ._competitionIdTable(db),
                            referencedColumn: $$MatchesTableReferences
                                ._competitionIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (matchParticipantsRefs)
                        await $_getPrefetchedDataByColumns<
                          MatchRow,
                          $MatchesTable,
                          MatchParticipantRow,
                          $MatchParticipantsTable
                        >(
                          currentTable: table,
                          referencedTable: $$MatchesTableReferences
                              ._matchParticipantsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MatchesTableReferences(
                                db,
                                table,
                                p0,
                              ).matchParticipantsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'match_id',
                          typedResults: items,
                        ),
                      if (matchGoalEventsRefs)
                        await $_getPrefetchedDataByColumns<
                          MatchRow,
                          $MatchesTable,
                          MatchGoalEventRow,
                          $MatchGoalEventsTable
                        >(
                          currentTable: table,
                          referencedTable: $$MatchesTableReferences
                              ._matchGoalEventsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MatchesTableReferences(
                                db,
                                table,
                                p0,
                              ).matchGoalEventsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'match_id',
                          typedResults: items,
                        ),
                      if (footballMatchDetailsTableRefs)
                        await $_getPrefetchedDataByColumns<
                          MatchRow,
                          $MatchesTable,
                          FootballMatchDetailRow,
                          $FootballMatchDetailsTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$MatchesTableReferences
                              ._footballMatchDetailsTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MatchesTableReferences(
                                db,
                                table,
                                p0,
                              ).footballMatchDetailsTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'match_id',
                          typedResults: items,
                        ),
                      if (cricketMatchDetailsTableRefs)
                        await $_getPrefetchedDataByColumns<
                          MatchRow,
                          $MatchesTable,
                          CricketMatchDetailRow,
                          $CricketMatchDetailsTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$MatchesTableReferences
                              ._cricketMatchDetailsTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MatchesTableReferences(
                                db,
                                table,
                                p0,
                              ).cricketMatchDetailsTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'match_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$MatchesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MatchesTable,
      MatchRow,
      $$MatchesTableFilterComposer,
      $$MatchesTableOrderingComposer,
      $$MatchesTableAnnotationComposer,
      $$MatchesTableCreateCompanionBuilder,
      $$MatchesTableUpdateCompanionBuilder,
      (MatchRow, $$MatchesTableReferences),
      MatchRow,
      PrefetchHooks Function({
        bool competitionId,
        bool matchParticipantsRefs,
        bool matchGoalEventsRefs,
        bool footballMatchDetailsTableRefs,
        bool cricketMatchDetailsTableRefs,
      })
    >;
typedef $$MatchParticipantsTableCreateCompanionBuilder =
    MatchParticipantsCompanion Function({
      required String id,
      required String matchId,
      required String competitionParticipantId,
      required int slot,
      Value<String?> outcome,
      Value<double?> pointsAwarded,
      Value<int> rowid,
    });
typedef $$MatchParticipantsTableUpdateCompanionBuilder =
    MatchParticipantsCompanion Function({
      Value<String> id,
      Value<String> matchId,
      Value<String> competitionParticipantId,
      Value<int> slot,
      Value<String?> outcome,
      Value<double?> pointsAwarded,
      Value<int> rowid,
    });

final class $$MatchParticipantsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $MatchParticipantsTable,
          MatchParticipantRow
        > {
  $$MatchParticipantsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $MatchesTable _matchIdTable(_$AppDatabase db) =>
      db.matches.createAlias('match_participants__match_id__matches__id');

  $$MatchesTableProcessedTableManager get matchId {
    final $_column = $_itemColumn<String>('match_id')!;

    final manager = $$MatchesTableTableManager(
      $_db,
      $_db.matches,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_matchIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CompetitionParticipantsTable _competitionParticipantIdTable(
    _$AppDatabase db,
  ) => db.competitionParticipants.createAlias(
    'match_participants__competition_participant_id__competition_participants__id',
  );

  $$CompetitionParticipantsTableProcessedTableManager
  get competitionParticipantId {
    final $_column = $_itemColumn<String>('competition_participant_id')!;

    final manager = $$CompetitionParticipantsTableTableManager(
      $_db,
      $_db.competitionParticipants,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(
      _competitionParticipantIdTable($_db),
    );
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MatchParticipantsTableFilterComposer
    extends Composer<_$AppDatabase, $MatchParticipantsTable> {
  $$MatchParticipantsTableFilterComposer({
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

  ColumnFilters<int> get slot => $composableBuilder(
    column: $table.slot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get pointsAwarded => $composableBuilder(
    column: $table.pointsAwarded,
    builder: (column) => ColumnFilters(column),
  );

  $$MatchesTableFilterComposer get matchId {
    final $$MatchesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.matchId,
      referencedTable: $db.matches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchesTableFilterComposer(
            $db: $db,
            $table: $db.matches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CompetitionParticipantsTableFilterComposer get competitionParticipantId {
    final $$CompetitionParticipantsTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.competitionParticipantId,
          referencedTable: $db.competitionParticipants,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$CompetitionParticipantsTableFilterComposer(
                $db: $db,
                $table: $db.competitionParticipants,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$MatchParticipantsTableOrderingComposer
    extends Composer<_$AppDatabase, $MatchParticipantsTable> {
  $$MatchParticipantsTableOrderingComposer({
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

  ColumnOrderings<int> get slot => $composableBuilder(
    column: $table.slot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get pointsAwarded => $composableBuilder(
    column: $table.pointsAwarded,
    builder: (column) => ColumnOrderings(column),
  );

  $$MatchesTableOrderingComposer get matchId {
    final $$MatchesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.matchId,
      referencedTable: $db.matches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchesTableOrderingComposer(
            $db: $db,
            $table: $db.matches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CompetitionParticipantsTableOrderingComposer get competitionParticipantId {
    final $$CompetitionParticipantsTableOrderingComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.competitionParticipantId,
          referencedTable: $db.competitionParticipants,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$CompetitionParticipantsTableOrderingComposer(
                $db: $db,
                $table: $db.competitionParticipants,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$MatchParticipantsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MatchParticipantsTable> {
  $$MatchParticipantsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get slot =>
      $composableBuilder(column: $table.slot, builder: (column) => column);

  GeneratedColumn<String> get outcome =>
      $composableBuilder(column: $table.outcome, builder: (column) => column);

  GeneratedColumn<double> get pointsAwarded => $composableBuilder(
    column: $table.pointsAwarded,
    builder: (column) => column,
  );

  $$MatchesTableAnnotationComposer get matchId {
    final $$MatchesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.matchId,
      referencedTable: $db.matches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchesTableAnnotationComposer(
            $db: $db,
            $table: $db.matches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CompetitionParticipantsTableAnnotationComposer
  get competitionParticipantId {
    final $$CompetitionParticipantsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.competitionParticipantId,
          referencedTable: $db.competitionParticipants,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$CompetitionParticipantsTableAnnotationComposer(
                $db: $db,
                $table: $db.competitionParticipants,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$MatchParticipantsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MatchParticipantsTable,
          MatchParticipantRow,
          $$MatchParticipantsTableFilterComposer,
          $$MatchParticipantsTableOrderingComposer,
          $$MatchParticipantsTableAnnotationComposer,
          $$MatchParticipantsTableCreateCompanionBuilder,
          $$MatchParticipantsTableUpdateCompanionBuilder,
          (MatchParticipantRow, $$MatchParticipantsTableReferences),
          MatchParticipantRow,
          PrefetchHooks Function({bool matchId, bool competitionParticipantId})
        > {
  $$MatchParticipantsTableTableManager(
    _$AppDatabase db,
    $MatchParticipantsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MatchParticipantsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MatchParticipantsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MatchParticipantsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> matchId = const Value.absent(),
                Value<String> competitionParticipantId = const Value.absent(),
                Value<int> slot = const Value.absent(),
                Value<String?> outcome = const Value.absent(),
                Value<double?> pointsAwarded = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MatchParticipantsCompanion(
                id: id,
                matchId: matchId,
                competitionParticipantId: competitionParticipantId,
                slot: slot,
                outcome: outcome,
                pointsAwarded: pointsAwarded,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String matchId,
                required String competitionParticipantId,
                required int slot,
                Value<String?> outcome = const Value.absent(),
                Value<double?> pointsAwarded = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MatchParticipantsCompanion.insert(
                id: id,
                matchId: matchId,
                competitionParticipantId: competitionParticipantId,
                slot: slot,
                outcome: outcome,
                pointsAwarded: pointsAwarded,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MatchParticipantsTable, MatchParticipantRow>(
                    table,
                  ),
                  $$MatchParticipantsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({matchId = false, competitionParticipantId = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (matchId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.matchId,
                            referencedTable: $$MatchParticipantsTableReferences
                                ._matchIdTable(db),
                            referencedColumn: $$MatchParticipantsTableReferences
                                ._matchIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (competitionParticipantId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.competitionParticipantId,
                            referencedTable: $$MatchParticipantsTableReferences
                                ._competitionParticipantIdTable(db),
                            referencedColumn: $$MatchParticipantsTableReferences
                                ._competitionParticipantIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [];
                  },
                );
              },
        ),
      );
}

typedef $$MatchParticipantsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MatchParticipantsTable,
      MatchParticipantRow,
      $$MatchParticipantsTableFilterComposer,
      $$MatchParticipantsTableOrderingComposer,
      $$MatchParticipantsTableAnnotationComposer,
      $$MatchParticipantsTableCreateCompanionBuilder,
      $$MatchParticipantsTableUpdateCompanionBuilder,
      (MatchParticipantRow, $$MatchParticipantsTableReferences),
      MatchParticipantRow,
      PrefetchHooks Function({bool matchId, bool competitionParticipantId})
    >;
typedef $$MatchGoalEventsTableCreateCompanionBuilder =
    MatchGoalEventsCompanion Function({
      required String id,
      required String matchId,
      required String competitionId,
      required String competitionParticipantId,
      required String scorerPlayerId,
      Value<int> goals,
      Value<int> assists,
      required int updatedAt,
      Value<int> rowid,
    });
typedef $$MatchGoalEventsTableUpdateCompanionBuilder =
    MatchGoalEventsCompanion Function({
      Value<String> id,
      Value<String> matchId,
      Value<String> competitionId,
      Value<String> competitionParticipantId,
      Value<String> scorerPlayerId,
      Value<int> goals,
      Value<int> assists,
      Value<int> updatedAt,
      Value<int> rowid,
    });

final class $$MatchGoalEventsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $MatchGoalEventsTable,
          MatchGoalEventRow
        > {
  $$MatchGoalEventsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $MatchesTable _matchIdTable(_$AppDatabase db) =>
      db.matches.createAlias('match_goal_events__match_id__matches__id');

  $$MatchesTableProcessedTableManager get matchId {
    final $_column = $_itemColumn<String>('match_id')!;

    final manager = $$MatchesTableTableManager(
      $_db,
      $_db.matches,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_matchIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CompetitionsTable _competitionIdTable(_$AppDatabase db) => db
      .competitions
      .createAlias('match_goal_events__competition_id__competitions__id');

  $$CompetitionsTableProcessedTableManager get competitionId {
    final $_column = $_itemColumn<String>('competition_id')!;

    final manager = $$CompetitionsTableTableManager(
      $_db,
      $_db.competitions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_competitionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CompetitionParticipantsTable _competitionParticipantIdTable(
    _$AppDatabase db,
  ) => db.competitionParticipants.createAlias(
    'match_goal_events__competition_participant_id__competition_participants__id',
  );

  $$CompetitionParticipantsTableProcessedTableManager
  get competitionParticipantId {
    final $_column = $_itemColumn<String>('competition_participant_id')!;

    final manager = $$CompetitionParticipantsTableTableManager(
      $_db,
      $_db.competitionParticipants,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(
      _competitionParticipantIdTable($_db),
    );
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $PlayersTable _scorerPlayerIdTable(_$AppDatabase db) => db.players
      .createAlias('match_goal_events__scorer_player_id__players__id');

  $$PlayersTableProcessedTableManager get scorerPlayerId {
    final $_column = $_itemColumn<String>('scorer_player_id')!;

    final manager = $$PlayersTableTableManager(
      $_db,
      $_db.players,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_scorerPlayerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MatchGoalEventsTableFilterComposer
    extends Composer<_$AppDatabase, $MatchGoalEventsTable> {
  $$MatchGoalEventsTableFilterComposer({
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

  ColumnFilters<int> get goals => $composableBuilder(
    column: $table.goals,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get assists => $composableBuilder(
    column: $table.assists,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$MatchesTableFilterComposer get matchId {
    final $$MatchesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.matchId,
      referencedTable: $db.matches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchesTableFilterComposer(
            $db: $db,
            $table: $db.matches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CompetitionsTableFilterComposer get competitionId {
    final $$CompetitionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.competitionId,
      referencedTable: $db.competitions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CompetitionsTableFilterComposer(
            $db: $db,
            $table: $db.competitions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CompetitionParticipantsTableFilterComposer get competitionParticipantId {
    final $$CompetitionParticipantsTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.competitionParticipantId,
          referencedTable: $db.competitionParticipants,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$CompetitionParticipantsTableFilterComposer(
                $db: $db,
                $table: $db.competitionParticipants,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$PlayersTableFilterComposer get scorerPlayerId {
    final $$PlayersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.scorerPlayerId,
      referencedTable: $db.players,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayersTableFilterComposer(
            $db: $db,
            $table: $db.players,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MatchGoalEventsTableOrderingComposer
    extends Composer<_$AppDatabase, $MatchGoalEventsTable> {
  $$MatchGoalEventsTableOrderingComposer({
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

  ColumnOrderings<int> get goals => $composableBuilder(
    column: $table.goals,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get assists => $composableBuilder(
    column: $table.assists,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$MatchesTableOrderingComposer get matchId {
    final $$MatchesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.matchId,
      referencedTable: $db.matches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchesTableOrderingComposer(
            $db: $db,
            $table: $db.matches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CompetitionsTableOrderingComposer get competitionId {
    final $$CompetitionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.competitionId,
      referencedTable: $db.competitions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CompetitionsTableOrderingComposer(
            $db: $db,
            $table: $db.competitions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CompetitionParticipantsTableOrderingComposer get competitionParticipantId {
    final $$CompetitionParticipantsTableOrderingComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.competitionParticipantId,
          referencedTable: $db.competitionParticipants,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$CompetitionParticipantsTableOrderingComposer(
                $db: $db,
                $table: $db.competitionParticipants,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$PlayersTableOrderingComposer get scorerPlayerId {
    final $$PlayersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.scorerPlayerId,
      referencedTable: $db.players,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayersTableOrderingComposer(
            $db: $db,
            $table: $db.players,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MatchGoalEventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MatchGoalEventsTable> {
  $$MatchGoalEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get goals =>
      $composableBuilder(column: $table.goals, builder: (column) => column);

  GeneratedColumn<int> get assists =>
      $composableBuilder(column: $table.assists, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$MatchesTableAnnotationComposer get matchId {
    final $$MatchesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.matchId,
      referencedTable: $db.matches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchesTableAnnotationComposer(
            $db: $db,
            $table: $db.matches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CompetitionsTableAnnotationComposer get competitionId {
    final $$CompetitionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.competitionId,
      referencedTable: $db.competitions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CompetitionsTableAnnotationComposer(
            $db: $db,
            $table: $db.competitions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CompetitionParticipantsTableAnnotationComposer
  get competitionParticipantId {
    final $$CompetitionParticipantsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.competitionParticipantId,
          referencedTable: $db.competitionParticipants,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$CompetitionParticipantsTableAnnotationComposer(
                $db: $db,
                $table: $db.competitionParticipants,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$PlayersTableAnnotationComposer get scorerPlayerId {
    final $$PlayersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.scorerPlayerId,
      referencedTable: $db.players,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayersTableAnnotationComposer(
            $db: $db,
            $table: $db.players,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MatchGoalEventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MatchGoalEventsTable,
          MatchGoalEventRow,
          $$MatchGoalEventsTableFilterComposer,
          $$MatchGoalEventsTableOrderingComposer,
          $$MatchGoalEventsTableAnnotationComposer,
          $$MatchGoalEventsTableCreateCompanionBuilder,
          $$MatchGoalEventsTableUpdateCompanionBuilder,
          (MatchGoalEventRow, $$MatchGoalEventsTableReferences),
          MatchGoalEventRow,
          PrefetchHooks Function({
            bool matchId,
            bool competitionId,
            bool competitionParticipantId,
            bool scorerPlayerId,
          })
        > {
  $$MatchGoalEventsTableTableManager(
    _$AppDatabase db,
    $MatchGoalEventsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MatchGoalEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MatchGoalEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MatchGoalEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> matchId = const Value.absent(),
                Value<String> competitionId = const Value.absent(),
                Value<String> competitionParticipantId = const Value.absent(),
                Value<String> scorerPlayerId = const Value.absent(),
                Value<int> goals = const Value.absent(),
                Value<int> assists = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MatchGoalEventsCompanion(
                id: id,
                matchId: matchId,
                competitionId: competitionId,
                competitionParticipantId: competitionParticipantId,
                scorerPlayerId: scorerPlayerId,
                goals: goals,
                assists: assists,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String matchId,
                required String competitionId,
                required String competitionParticipantId,
                required String scorerPlayerId,
                Value<int> goals = const Value.absent(),
                Value<int> assists = const Value.absent(),
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => MatchGoalEventsCompanion.insert(
                id: id,
                matchId: matchId,
                competitionId: competitionId,
                competitionParticipantId: competitionParticipantId,
                scorerPlayerId: scorerPlayerId,
                goals: goals,
                assists: assists,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MatchGoalEventsTable, MatchGoalEventRow>(table),
                  $$MatchGoalEventsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                matchId = false,
                competitionId = false,
                competitionParticipantId = false,
                scorerPlayerId = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (matchId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.matchId,
                            referencedTable: $$MatchGoalEventsTableReferences
                                ._matchIdTable(db),
                            referencedColumn: $$MatchGoalEventsTableReferences
                                ._matchIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (competitionId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.competitionId,
                            referencedTable: $$MatchGoalEventsTableReferences
                                ._competitionIdTable(db),
                            referencedColumn: $$MatchGoalEventsTableReferences
                                ._competitionIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (competitionParticipantId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.competitionParticipantId,
                            referencedTable: $$MatchGoalEventsTableReferences
                                ._competitionParticipantIdTable(db),
                            referencedColumn: $$MatchGoalEventsTableReferences
                                ._competitionParticipantIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (scorerPlayerId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.scorerPlayerId,
                            referencedTable: $$MatchGoalEventsTableReferences
                                ._scorerPlayerIdTable(db),
                            referencedColumn: $$MatchGoalEventsTableReferences
                                ._scorerPlayerIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [];
                  },
                );
              },
        ),
      );
}

typedef $$MatchGoalEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MatchGoalEventsTable,
      MatchGoalEventRow,
      $$MatchGoalEventsTableFilterComposer,
      $$MatchGoalEventsTableOrderingComposer,
      $$MatchGoalEventsTableAnnotationComposer,
      $$MatchGoalEventsTableCreateCompanionBuilder,
      $$MatchGoalEventsTableUpdateCompanionBuilder,
      (MatchGoalEventRow, $$MatchGoalEventsTableReferences),
      MatchGoalEventRow,
      PrefetchHooks Function({
        bool matchId,
        bool competitionId,
        bool competitionParticipantId,
        bool scorerPlayerId,
      })
    >;
typedef $$FootballMatchDetailsTableTableCreateCompanionBuilder =
    FootballMatchDetailsTableCompanion Function({
      required String matchId,
      Value<int> side1Goals,
      Value<int> side2Goals,
      Value<String?> periodLabel,
      Value<int?> minuteMark,
      Value<int?> penaltiesSide1,
      Value<int?> penaltiesSide2,
      required int updatedAt,
      Value<int> rowid,
    });
typedef $$FootballMatchDetailsTableTableUpdateCompanionBuilder =
    FootballMatchDetailsTableCompanion Function({
      Value<String> matchId,
      Value<int> side1Goals,
      Value<int> side2Goals,
      Value<String?> periodLabel,
      Value<int?> minuteMark,
      Value<int?> penaltiesSide1,
      Value<int?> penaltiesSide2,
      Value<int> updatedAt,
      Value<int> rowid,
    });

final class $$FootballMatchDetailsTableTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $FootballMatchDetailsTableTable,
          FootballMatchDetailRow
        > {
  $$FootballMatchDetailsTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $MatchesTable _matchIdTable(_$AppDatabase db) =>
      db.matches.createAlias('football_match_details__match_id__matches__id');

  $$MatchesTableProcessedTableManager get matchId {
    final $_column = $_itemColumn<String>('match_id')!;

    final manager = $$MatchesTableTableManager(
      $_db,
      $_db.matches,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_matchIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$FootballMatchDetailsTableTableFilterComposer
    extends Composer<_$AppDatabase, $FootballMatchDetailsTableTable> {
  $$FootballMatchDetailsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get side1Goals => $composableBuilder(
    column: $table.side1Goals,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get side2Goals => $composableBuilder(
    column: $table.side2Goals,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get periodLabel => $composableBuilder(
    column: $table.periodLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minuteMark => $composableBuilder(
    column: $table.minuteMark,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get penaltiesSide1 => $composableBuilder(
    column: $table.penaltiesSide1,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get penaltiesSide2 => $composableBuilder(
    column: $table.penaltiesSide2,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$MatchesTableFilterComposer get matchId {
    final $$MatchesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.matchId,
      referencedTable: $db.matches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchesTableFilterComposer(
            $db: $db,
            $table: $db.matches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FootballMatchDetailsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $FootballMatchDetailsTableTable> {
  $$FootballMatchDetailsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get side1Goals => $composableBuilder(
    column: $table.side1Goals,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get side2Goals => $composableBuilder(
    column: $table.side2Goals,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get periodLabel => $composableBuilder(
    column: $table.periodLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minuteMark => $composableBuilder(
    column: $table.minuteMark,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get penaltiesSide1 => $composableBuilder(
    column: $table.penaltiesSide1,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get penaltiesSide2 => $composableBuilder(
    column: $table.penaltiesSide2,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$MatchesTableOrderingComposer get matchId {
    final $$MatchesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.matchId,
      referencedTable: $db.matches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchesTableOrderingComposer(
            $db: $db,
            $table: $db.matches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FootballMatchDetailsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $FootballMatchDetailsTableTable> {
  $$FootballMatchDetailsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get side1Goals => $composableBuilder(
    column: $table.side1Goals,
    builder: (column) => column,
  );

  GeneratedColumn<int> get side2Goals => $composableBuilder(
    column: $table.side2Goals,
    builder: (column) => column,
  );

  GeneratedColumn<String> get periodLabel => $composableBuilder(
    column: $table.periodLabel,
    builder: (column) => column,
  );

  GeneratedColumn<int> get minuteMark => $composableBuilder(
    column: $table.minuteMark,
    builder: (column) => column,
  );

  GeneratedColumn<int> get penaltiesSide1 => $composableBuilder(
    column: $table.penaltiesSide1,
    builder: (column) => column,
  );

  GeneratedColumn<int> get penaltiesSide2 => $composableBuilder(
    column: $table.penaltiesSide2,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$MatchesTableAnnotationComposer get matchId {
    final $$MatchesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.matchId,
      referencedTable: $db.matches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchesTableAnnotationComposer(
            $db: $db,
            $table: $db.matches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FootballMatchDetailsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FootballMatchDetailsTableTable,
          FootballMatchDetailRow,
          $$FootballMatchDetailsTableTableFilterComposer,
          $$FootballMatchDetailsTableTableOrderingComposer,
          $$FootballMatchDetailsTableTableAnnotationComposer,
          $$FootballMatchDetailsTableTableCreateCompanionBuilder,
          $$FootballMatchDetailsTableTableUpdateCompanionBuilder,
          (FootballMatchDetailRow, $$FootballMatchDetailsTableTableReferences),
          FootballMatchDetailRow,
          PrefetchHooks Function({bool matchId})
        > {
  $$FootballMatchDetailsTableTableTableManager(
    _$AppDatabase db,
    $FootballMatchDetailsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FootballMatchDetailsTableTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$FootballMatchDetailsTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$FootballMatchDetailsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> matchId = const Value.absent(),
                Value<int> side1Goals = const Value.absent(),
                Value<int> side2Goals = const Value.absent(),
                Value<String?> periodLabel = const Value.absent(),
                Value<int?> minuteMark = const Value.absent(),
                Value<int?> penaltiesSide1 = const Value.absent(),
                Value<int?> penaltiesSide2 = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FootballMatchDetailsTableCompanion(
                matchId: matchId,
                side1Goals: side1Goals,
                side2Goals: side2Goals,
                periodLabel: periodLabel,
                minuteMark: minuteMark,
                penaltiesSide1: penaltiesSide1,
                penaltiesSide2: penaltiesSide2,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String matchId,
                Value<int> side1Goals = const Value.absent(),
                Value<int> side2Goals = const Value.absent(),
                Value<String?> periodLabel = const Value.absent(),
                Value<int?> minuteMark = const Value.absent(),
                Value<int?> penaltiesSide1 = const Value.absent(),
                Value<int?> penaltiesSide2 = const Value.absent(),
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => FootballMatchDetailsTableCompanion.insert(
                matchId: matchId,
                side1Goals: side1Goals,
                side2Goals: side2Goals,
                periodLabel: periodLabel,
                minuteMark: minuteMark,
                penaltiesSide1: penaltiesSide1,
                penaltiesSide2: penaltiesSide2,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $FootballMatchDetailsTableTable,
                    FootballMatchDetailRow
                  >(table),
                  $$FootballMatchDetailsTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({matchId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (matchId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.matchId,
                        referencedTable:
                            $$FootballMatchDetailsTableTableReferences
                                ._matchIdTable(db),
                        referencedColumn:
                            $$FootballMatchDetailsTableTableReferences
                                ._matchIdTable(db)
                                .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$FootballMatchDetailsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FootballMatchDetailsTableTable,
      FootballMatchDetailRow,
      $$FootballMatchDetailsTableTableFilterComposer,
      $$FootballMatchDetailsTableTableOrderingComposer,
      $$FootballMatchDetailsTableTableAnnotationComposer,
      $$FootballMatchDetailsTableTableCreateCompanionBuilder,
      $$FootballMatchDetailsTableTableUpdateCompanionBuilder,
      (FootballMatchDetailRow, $$FootballMatchDetailsTableTableReferences),
      FootballMatchDetailRow,
      PrefetchHooks Function({bool matchId})
    >;
typedef $$CricketMatchDetailsTableTableCreateCompanionBuilder =
    CricketMatchDetailsTableCompanion Function({
      required String matchId,
      required String payloadJson,
      required int updatedAt,
      Value<int> rowid,
    });
typedef $$CricketMatchDetailsTableTableUpdateCompanionBuilder =
    CricketMatchDetailsTableCompanion Function({
      Value<String> matchId,
      Value<String> payloadJson,
      Value<int> updatedAt,
      Value<int> rowid,
    });

final class $$CricketMatchDetailsTableTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $CricketMatchDetailsTableTable,
          CricketMatchDetailRow
        > {
  $$CricketMatchDetailsTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $MatchesTable _matchIdTable(_$AppDatabase db) =>
      db.matches.createAlias('cricket_match_details__match_id__matches__id');

  $$MatchesTableProcessedTableManager get matchId {
    final $_column = $_itemColumn<String>('match_id')!;

    final manager = $$MatchesTableTableManager(
      $_db,
      $_db.matches,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_matchIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$CricketMatchDetailsTableTableFilterComposer
    extends Composer<_$AppDatabase, $CricketMatchDetailsTableTable> {
  $$CricketMatchDetailsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$MatchesTableFilterComposer get matchId {
    final $$MatchesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.matchId,
      referencedTable: $db.matches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchesTableFilterComposer(
            $db: $db,
            $table: $db.matches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CricketMatchDetailsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $CricketMatchDetailsTableTable> {
  $$CricketMatchDetailsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$MatchesTableOrderingComposer get matchId {
    final $$MatchesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.matchId,
      referencedTable: $db.matches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchesTableOrderingComposer(
            $db: $db,
            $table: $db.matches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CricketMatchDetailsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $CricketMatchDetailsTableTable> {
  $$CricketMatchDetailsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$MatchesTableAnnotationComposer get matchId {
    final $$MatchesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.matchId,
      referencedTable: $db.matches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchesTableAnnotationComposer(
            $db: $db,
            $table: $db.matches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CricketMatchDetailsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CricketMatchDetailsTableTable,
          CricketMatchDetailRow,
          $$CricketMatchDetailsTableTableFilterComposer,
          $$CricketMatchDetailsTableTableOrderingComposer,
          $$CricketMatchDetailsTableTableAnnotationComposer,
          $$CricketMatchDetailsTableTableCreateCompanionBuilder,
          $$CricketMatchDetailsTableTableUpdateCompanionBuilder,
          (CricketMatchDetailRow, $$CricketMatchDetailsTableTableReferences),
          CricketMatchDetailRow,
          PrefetchHooks Function({bool matchId})
        > {
  $$CricketMatchDetailsTableTableTableManager(
    _$AppDatabase db,
    $CricketMatchDetailsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CricketMatchDetailsTableTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$CricketMatchDetailsTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$CricketMatchDetailsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> matchId = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CricketMatchDetailsTableCompanion(
                matchId: matchId,
                payloadJson: payloadJson,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String matchId,
                required String payloadJson,
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => CricketMatchDetailsTableCompanion.insert(
                matchId: matchId,
                payloadJson: payloadJson,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $CricketMatchDetailsTableTable,
                    CricketMatchDetailRow
                  >(table),
                  $$CricketMatchDetailsTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({matchId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (matchId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.matchId,
                        referencedTable:
                            $$CricketMatchDetailsTableTableReferences
                                ._matchIdTable(db),
                        referencedColumn:
                            $$CricketMatchDetailsTableTableReferences
                                ._matchIdTable(db)
                                .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$CricketMatchDetailsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CricketMatchDetailsTableTable,
      CricketMatchDetailRow,
      $$CricketMatchDetailsTableTableFilterComposer,
      $$CricketMatchDetailsTableTableOrderingComposer,
      $$CricketMatchDetailsTableTableAnnotationComposer,
      $$CricketMatchDetailsTableTableCreateCompanionBuilder,
      $$CricketMatchDetailsTableTableUpdateCompanionBuilder,
      (CricketMatchDetailRow, $$CricketMatchDetailsTableTableReferences),
      CricketMatchDetailRow,
      PrefetchHooks Function({bool matchId})
    >;
typedef $$PointAdjustmentsTableCreateCompanionBuilder =
    PointAdjustmentsCompanion Function({
      required String id,
      required String competitionId,
      required String competitionParticipantId,
      required double pointsDelta,
      required String reason,
      required int createdAt,
      Value<int> rowid,
    });
typedef $$PointAdjustmentsTableUpdateCompanionBuilder =
    PointAdjustmentsCompanion Function({
      Value<String> id,
      Value<String> competitionId,
      Value<String> competitionParticipantId,
      Value<double> pointsDelta,
      Value<String> reason,
      Value<int> createdAt,
      Value<int> rowid,
    });

final class $$PointAdjustmentsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $PointAdjustmentsTable,
          PointAdjustmentRow
        > {
  $$PointAdjustmentsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $CompetitionsTable _competitionIdTable(_$AppDatabase db) => db
      .competitions
      .createAlias('point_adjustments__competition_id__competitions__id');

  $$CompetitionsTableProcessedTableManager get competitionId {
    final $_column = $_itemColumn<String>('competition_id')!;

    final manager = $$CompetitionsTableTableManager(
      $_db,
      $_db.competitions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_competitionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CompetitionParticipantsTable _competitionParticipantIdTable(
    _$AppDatabase db,
  ) => db.competitionParticipants.createAlias(
    'point_adjustments__competition_participant_id__competition_participants__id',
  );

  $$CompetitionParticipantsTableProcessedTableManager
  get competitionParticipantId {
    final $_column = $_itemColumn<String>('competition_participant_id')!;

    final manager = $$CompetitionParticipantsTableTableManager(
      $_db,
      $_db.competitionParticipants,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(
      _competitionParticipantIdTable($_db),
    );
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PointAdjustmentsTableFilterComposer
    extends Composer<_$AppDatabase, $PointAdjustmentsTable> {
  $$PointAdjustmentsTableFilterComposer({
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

  ColumnFilters<double> get pointsDelta => $composableBuilder(
    column: $table.pointsDelta,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$CompetitionsTableFilterComposer get competitionId {
    final $$CompetitionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.competitionId,
      referencedTable: $db.competitions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CompetitionsTableFilterComposer(
            $db: $db,
            $table: $db.competitions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CompetitionParticipantsTableFilterComposer get competitionParticipantId {
    final $$CompetitionParticipantsTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.competitionParticipantId,
          referencedTable: $db.competitionParticipants,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$CompetitionParticipantsTableFilterComposer(
                $db: $db,
                $table: $db.competitionParticipants,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$PointAdjustmentsTableOrderingComposer
    extends Composer<_$AppDatabase, $PointAdjustmentsTable> {
  $$PointAdjustmentsTableOrderingComposer({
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

  ColumnOrderings<double> get pointsDelta => $composableBuilder(
    column: $table.pointsDelta,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$CompetitionsTableOrderingComposer get competitionId {
    final $$CompetitionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.competitionId,
      referencedTable: $db.competitions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CompetitionsTableOrderingComposer(
            $db: $db,
            $table: $db.competitions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CompetitionParticipantsTableOrderingComposer get competitionParticipantId {
    final $$CompetitionParticipantsTableOrderingComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.competitionParticipantId,
          referencedTable: $db.competitionParticipants,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$CompetitionParticipantsTableOrderingComposer(
                $db: $db,
                $table: $db.competitionParticipants,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$PointAdjustmentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PointAdjustmentsTable> {
  $$PointAdjustmentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get pointsDelta => $composableBuilder(
    column: $table.pointsDelta,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$CompetitionsTableAnnotationComposer get competitionId {
    final $$CompetitionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.competitionId,
      referencedTable: $db.competitions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CompetitionsTableAnnotationComposer(
            $db: $db,
            $table: $db.competitions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CompetitionParticipantsTableAnnotationComposer
  get competitionParticipantId {
    final $$CompetitionParticipantsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.competitionParticipantId,
          referencedTable: $db.competitionParticipants,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$CompetitionParticipantsTableAnnotationComposer(
                $db: $db,
                $table: $db.competitionParticipants,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$PointAdjustmentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PointAdjustmentsTable,
          PointAdjustmentRow,
          $$PointAdjustmentsTableFilterComposer,
          $$PointAdjustmentsTableOrderingComposer,
          $$PointAdjustmentsTableAnnotationComposer,
          $$PointAdjustmentsTableCreateCompanionBuilder,
          $$PointAdjustmentsTableUpdateCompanionBuilder,
          (PointAdjustmentRow, $$PointAdjustmentsTableReferences),
          PointAdjustmentRow,
          PrefetchHooks Function({
            bool competitionId,
            bool competitionParticipantId,
          })
        > {
  $$PointAdjustmentsTableTableManager(
    _$AppDatabase db,
    $PointAdjustmentsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PointAdjustmentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PointAdjustmentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PointAdjustmentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> competitionId = const Value.absent(),
                Value<String> competitionParticipantId = const Value.absent(),
                Value<double> pointsDelta = const Value.absent(),
                Value<String> reason = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PointAdjustmentsCompanion(
                id: id,
                competitionId: competitionId,
                competitionParticipantId: competitionParticipantId,
                pointsDelta: pointsDelta,
                reason: reason,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String competitionId,
                required String competitionParticipantId,
                required double pointsDelta,
                required String reason,
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => PointAdjustmentsCompanion.insert(
                id: id,
                competitionId: competitionId,
                competitionParticipantId: competitionParticipantId,
                pointsDelta: pointsDelta,
                reason: reason,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PointAdjustmentsTable, PointAdjustmentRow>(
                    table,
                  ),
                  $$PointAdjustmentsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({competitionId = false, competitionParticipantId = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (competitionId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.competitionId,
                            referencedTable: $$PointAdjustmentsTableReferences
                                ._competitionIdTable(db),
                            referencedColumn: $$PointAdjustmentsTableReferences
                                ._competitionIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (competitionParticipantId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.competitionParticipantId,
                            referencedTable: $$PointAdjustmentsTableReferences
                                ._competitionParticipantIdTable(db),
                            referencedColumn: $$PointAdjustmentsTableReferences
                                ._competitionParticipantIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [];
                  },
                );
              },
        ),
      );
}

typedef $$PointAdjustmentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PointAdjustmentsTable,
      PointAdjustmentRow,
      $$PointAdjustmentsTableFilterComposer,
      $$PointAdjustmentsTableOrderingComposer,
      $$PointAdjustmentsTableAnnotationComposer,
      $$PointAdjustmentsTableCreateCompanionBuilder,
      $$PointAdjustmentsTableUpdateCompanionBuilder,
      (PointAdjustmentRow, $$PointAdjustmentsTableReferences),
      PointAdjustmentRow,
      PrefetchHooks Function({
        bool competitionId,
        bool competitionParticipantId,
      })
    >;
typedef $$StandingsSnapshotsTableCreateCompanionBuilder =
    StandingsSnapshotsCompanion Function({
      required String competitionId,
      required String competitionParticipantId,
      required int rank,
      Value<int> played,
      Value<int> wins,
      Value<int> draws,
      Value<int> losses,
      Value<double> points,
      Value<String> recentFormJson,
      Value<String> gameStatsJson,
      required int rebuiltAt,
      Value<int> rowid,
    });
typedef $$StandingsSnapshotsTableUpdateCompanionBuilder =
    StandingsSnapshotsCompanion Function({
      Value<String> competitionId,
      Value<String> competitionParticipantId,
      Value<int> rank,
      Value<int> played,
      Value<int> wins,
      Value<int> draws,
      Value<int> losses,
      Value<double> points,
      Value<String> recentFormJson,
      Value<String> gameStatsJson,
      Value<int> rebuiltAt,
      Value<int> rowid,
    });

final class $$StandingsSnapshotsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $StandingsSnapshotsTable,
          StandingsSnapshotRow
        > {
  $$StandingsSnapshotsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $CompetitionsTable _competitionIdTable(_$AppDatabase db) => db
      .competitions
      .createAlias('standings_snapshots__competition_id__competitions__id');

  $$CompetitionsTableProcessedTableManager get competitionId {
    final $_column = $_itemColumn<String>('competition_id')!;

    final manager = $$CompetitionsTableTableManager(
      $_db,
      $_db.competitions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_competitionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CompetitionParticipantsTable _competitionParticipantIdTable(
    _$AppDatabase db,
  ) => db.competitionParticipants.createAlias(
    'standings_snapshots__competition_participant_id__competition_participants__id',
  );

  $$CompetitionParticipantsTableProcessedTableManager
  get competitionParticipantId {
    final $_column = $_itemColumn<String>('competition_participant_id')!;

    final manager = $$CompetitionParticipantsTableTableManager(
      $_db,
      $_db.competitionParticipants,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(
      _competitionParticipantIdTable($_db),
    );
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$StandingsSnapshotsTableFilterComposer
    extends Composer<_$AppDatabase, $StandingsSnapshotsTable> {
  $$StandingsSnapshotsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get rank => $composableBuilder(
    column: $table.rank,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get played => $composableBuilder(
    column: $table.played,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get wins => $composableBuilder(
    column: $table.wins,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get draws => $composableBuilder(
    column: $table.draws,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get losses => $composableBuilder(
    column: $table.losses,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get points => $composableBuilder(
    column: $table.points,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recentFormJson => $composableBuilder(
    column: $table.recentFormJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gameStatsJson => $composableBuilder(
    column: $table.gameStatsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rebuiltAt => $composableBuilder(
    column: $table.rebuiltAt,
    builder: (column) => ColumnFilters(column),
  );

  $$CompetitionsTableFilterComposer get competitionId {
    final $$CompetitionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.competitionId,
      referencedTable: $db.competitions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CompetitionsTableFilterComposer(
            $db: $db,
            $table: $db.competitions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CompetitionParticipantsTableFilterComposer get competitionParticipantId {
    final $$CompetitionParticipantsTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.competitionParticipantId,
          referencedTable: $db.competitionParticipants,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$CompetitionParticipantsTableFilterComposer(
                $db: $db,
                $table: $db.competitionParticipants,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$StandingsSnapshotsTableOrderingComposer
    extends Composer<_$AppDatabase, $StandingsSnapshotsTable> {
  $$StandingsSnapshotsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get rank => $composableBuilder(
    column: $table.rank,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get played => $composableBuilder(
    column: $table.played,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get wins => $composableBuilder(
    column: $table.wins,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get draws => $composableBuilder(
    column: $table.draws,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get losses => $composableBuilder(
    column: $table.losses,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get points => $composableBuilder(
    column: $table.points,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recentFormJson => $composableBuilder(
    column: $table.recentFormJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gameStatsJson => $composableBuilder(
    column: $table.gameStatsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rebuiltAt => $composableBuilder(
    column: $table.rebuiltAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$CompetitionsTableOrderingComposer get competitionId {
    final $$CompetitionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.competitionId,
      referencedTable: $db.competitions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CompetitionsTableOrderingComposer(
            $db: $db,
            $table: $db.competitions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CompetitionParticipantsTableOrderingComposer get competitionParticipantId {
    final $$CompetitionParticipantsTableOrderingComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.competitionParticipantId,
          referencedTable: $db.competitionParticipants,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$CompetitionParticipantsTableOrderingComposer(
                $db: $db,
                $table: $db.competitionParticipants,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$StandingsSnapshotsTableAnnotationComposer
    extends Composer<_$AppDatabase, $StandingsSnapshotsTable> {
  $$StandingsSnapshotsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get rank =>
      $composableBuilder(column: $table.rank, builder: (column) => column);

  GeneratedColumn<int> get played =>
      $composableBuilder(column: $table.played, builder: (column) => column);

  GeneratedColumn<int> get wins =>
      $composableBuilder(column: $table.wins, builder: (column) => column);

  GeneratedColumn<int> get draws =>
      $composableBuilder(column: $table.draws, builder: (column) => column);

  GeneratedColumn<int> get losses =>
      $composableBuilder(column: $table.losses, builder: (column) => column);

  GeneratedColumn<double> get points =>
      $composableBuilder(column: $table.points, builder: (column) => column);

  GeneratedColumn<String> get recentFormJson => $composableBuilder(
    column: $table.recentFormJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get gameStatsJson => $composableBuilder(
    column: $table.gameStatsJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get rebuiltAt =>
      $composableBuilder(column: $table.rebuiltAt, builder: (column) => column);

  $$CompetitionsTableAnnotationComposer get competitionId {
    final $$CompetitionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.competitionId,
      referencedTable: $db.competitions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CompetitionsTableAnnotationComposer(
            $db: $db,
            $table: $db.competitions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CompetitionParticipantsTableAnnotationComposer
  get competitionParticipantId {
    final $$CompetitionParticipantsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.competitionParticipantId,
          referencedTable: $db.competitionParticipants,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$CompetitionParticipantsTableAnnotationComposer(
                $db: $db,
                $table: $db.competitionParticipants,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$StandingsSnapshotsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StandingsSnapshotsTable,
          StandingsSnapshotRow,
          $$StandingsSnapshotsTableFilterComposer,
          $$StandingsSnapshotsTableOrderingComposer,
          $$StandingsSnapshotsTableAnnotationComposer,
          $$StandingsSnapshotsTableCreateCompanionBuilder,
          $$StandingsSnapshotsTableUpdateCompanionBuilder,
          (StandingsSnapshotRow, $$StandingsSnapshotsTableReferences),
          StandingsSnapshotRow,
          PrefetchHooks Function({
            bool competitionId,
            bool competitionParticipantId,
          })
        > {
  $$StandingsSnapshotsTableTableManager(
    _$AppDatabase db,
    $StandingsSnapshotsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StandingsSnapshotsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StandingsSnapshotsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StandingsSnapshotsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> competitionId = const Value.absent(),
                Value<String> competitionParticipantId = const Value.absent(),
                Value<int> rank = const Value.absent(),
                Value<int> played = const Value.absent(),
                Value<int> wins = const Value.absent(),
                Value<int> draws = const Value.absent(),
                Value<int> losses = const Value.absent(),
                Value<double> points = const Value.absent(),
                Value<String> recentFormJson = const Value.absent(),
                Value<String> gameStatsJson = const Value.absent(),
                Value<int> rebuiltAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StandingsSnapshotsCompanion(
                competitionId: competitionId,
                competitionParticipantId: competitionParticipantId,
                rank: rank,
                played: played,
                wins: wins,
                draws: draws,
                losses: losses,
                points: points,
                recentFormJson: recentFormJson,
                gameStatsJson: gameStatsJson,
                rebuiltAt: rebuiltAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String competitionId,
                required String competitionParticipantId,
                required int rank,
                Value<int> played = const Value.absent(),
                Value<int> wins = const Value.absent(),
                Value<int> draws = const Value.absent(),
                Value<int> losses = const Value.absent(),
                Value<double> points = const Value.absent(),
                Value<String> recentFormJson = const Value.absent(),
                Value<String> gameStatsJson = const Value.absent(),
                required int rebuiltAt,
                Value<int> rowid = const Value.absent(),
              }) => StandingsSnapshotsCompanion.insert(
                competitionId: competitionId,
                competitionParticipantId: competitionParticipantId,
                rank: rank,
                played: played,
                wins: wins,
                draws: draws,
                losses: losses,
                points: points,
                recentFormJson: recentFormJson,
                gameStatsJson: gameStatsJson,
                rebuiltAt: rebuiltAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StandingsSnapshotsTable, StandingsSnapshotRow>(
                    table,
                  ),
                  $$StandingsSnapshotsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({competitionId = false, competitionParticipantId = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (competitionId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.competitionId,
                            referencedTable: $$StandingsSnapshotsTableReferences
                                ._competitionIdTable(db),
                            referencedColumn:
                                $$StandingsSnapshotsTableReferences
                                    ._competitionIdTable(db)
                                    .id,
                          ) as T;
                        }
                        if (competitionParticipantId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.competitionParticipantId,
                            referencedTable: $$StandingsSnapshotsTableReferences
                                ._competitionParticipantIdTable(db),
                            referencedColumn:
                                $$StandingsSnapshotsTableReferences
                                    ._competitionParticipantIdTable(db)
                                    .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [];
                  },
                );
              },
        ),
      );
}

typedef $$StandingsSnapshotsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StandingsSnapshotsTable,
      StandingsSnapshotRow,
      $$StandingsSnapshotsTableFilterComposer,
      $$StandingsSnapshotsTableOrderingComposer,
      $$StandingsSnapshotsTableAnnotationComposer,
      $$StandingsSnapshotsTableCreateCompanionBuilder,
      $$StandingsSnapshotsTableUpdateCompanionBuilder,
      (StandingsSnapshotRow, $$StandingsSnapshotsTableReferences),
      StandingsSnapshotRow,
      PrefetchHooks Function({
        bool competitionId,
        bool competitionParticipantId,
      })
    >;
typedef $$AppSettingsTableTableCreateCompanionBuilder =
    AppSettingsTableCompanion Function({
      required String key,
      required String value,
      required int updatedAt,
      Value<int> rowid,
    });
typedef $$AppSettingsTableTableUpdateCompanionBuilder =
    AppSettingsTableCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> updatedAt,
      Value<int> rowid,
    });

class $$AppSettingsTableTableFilterComposer
    extends Composer<_$AppDatabase, $AppSettingsTableTable> {
  $$AppSettingsTableTableFilterComposer({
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

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppSettingsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $AppSettingsTableTable> {
  $$AppSettingsTableTableOrderingComposer({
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

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppSettingsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppSettingsTableTable> {
  $$AppSettingsTableTableAnnotationComposer({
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

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$AppSettingsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppSettingsTableTable,
          AppSettingRow,
          $$AppSettingsTableTableFilterComposer,
          $$AppSettingsTableTableOrderingComposer,
          $$AppSettingsTableTableAnnotationComposer,
          $$AppSettingsTableTableCreateCompanionBuilder,
          $$AppSettingsTableTableUpdateCompanionBuilder,
          (
            AppSettingRow,
            BaseReferences<
              _$AppDatabase,
              $AppSettingsTableTable,
              AppSettingRow
            >,
          ),
          AppSettingRow,
          PrefetchHooks Function()
        > {
  $$AppSettingsTableTableTableManager(
    _$AppDatabase db,
    $AppSettingsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsTableCompanion(
                key: key,
                value: value,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsTableCompanion.insert(
                key: key,
                value: value,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppSettingsTableTable, AppSettingRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $AppSettingsTableTable,
                    AppSettingRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppSettingsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppSettingsTableTable,
      AppSettingRow,
      $$AppSettingsTableTableFilterComposer,
      $$AppSettingsTableTableOrderingComposer,
      $$AppSettingsTableTableAnnotationComposer,
      $$AppSettingsTableTableCreateCompanionBuilder,
      $$AppSettingsTableTableUpdateCompanionBuilder,
      (
        AppSettingRow,
        BaseReferences<_$AppDatabase, $AppSettingsTableTable, AppSettingRow>,
      ),
      AppSettingRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$GamesTableTableManager get games =>
      $$GamesTableTableManager(_db, _db.games);
  $$PlayersTableTableManager get players =>
      $$PlayersTableTableManager(_db, _db.players);
  $$CompetitionsTableTableManager get competitions =>
      $$CompetitionsTableTableManager(_db, _db.competitions);
  $$CompetitionParticipantsTableTableManager get competitionParticipants =>
      $$CompetitionParticipantsTableTableManager(
        _db,
        _db.competitionParticipants,
      );
  $$CompetitionSquadMembersTableTableManager get competitionSquadMembers =>
      $$CompetitionSquadMembersTableTableManager(
        _db,
        _db.competitionSquadMembers,
      );
  $$MatchesTableTableManager get matches =>
      $$MatchesTableTableManager(_db, _db.matches);
  $$MatchParticipantsTableTableManager get matchParticipants =>
      $$MatchParticipantsTableTableManager(_db, _db.matchParticipants);
  $$MatchGoalEventsTableTableManager get matchGoalEvents =>
      $$MatchGoalEventsTableTableManager(_db, _db.matchGoalEvents);
  $$FootballMatchDetailsTableTableTableManager get footballMatchDetailsTable =>
      $$FootballMatchDetailsTableTableTableManager(
        _db,
        _db.footballMatchDetailsTable,
      );
  $$CricketMatchDetailsTableTableTableManager get cricketMatchDetailsTable =>
      $$CricketMatchDetailsTableTableTableManager(
        _db,
        _db.cricketMatchDetailsTable,
      );
  $$PointAdjustmentsTableTableManager get pointAdjustments =>
      $$PointAdjustmentsTableTableManager(_db, _db.pointAdjustments);
  $$StandingsSnapshotsTableTableManager get standingsSnapshots =>
      $$StandingsSnapshotsTableTableManager(_db, _db.standingsSnapshots);
  $$AppSettingsTableTableTableManager get appSettingsTable =>
      $$AppSettingsTableTableTableManager(_db, _db.appSettingsTable);
}
