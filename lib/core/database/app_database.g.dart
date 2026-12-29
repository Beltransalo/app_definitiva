// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $CachedMembershipsTable extends CachedMemberships
    with TableInfo<$CachedMembershipsTable, CachedMembership> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedMembershipsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _companyNameMeta = const VerificationMeta(
    'companyName',
  );
  @override
  late final GeneratedColumn<String> companyName = GeneratedColumn<String>(
    'company_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _countryCodeMeta = const VerificationMeta(
    'countryCode',
  );
  @override
  late final GeneratedColumn<String> countryCode = GeneratedColumn<String>(
    'country_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _memberNameMeta = const VerificationMeta(
    'memberName',
  );
  @override
  late final GeneratedColumn<String> memberName = GeneratedColumn<String>(
    'member_name',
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
  static const VerificationMeta _locationNameMeta = const VerificationMeta(
    'locationName',
  );
  @override
  late final GeneratedColumn<String> locationName = GeneratedColumn<String>(
    'location_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _locationTypeMeta = const VerificationMeta(
    'locationType',
  );
  @override
  late final GeneratedColumn<String> locationType = GeneratedColumn<String>(
    'location_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _syncedAtMeta = const VerificationMeta(
    'syncedAt',
  );
  @override
  late final GeneratedColumn<DateTime> syncedAt = GeneratedColumn<DateTime>(
    'synced_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    userId,
    companyName,
    countryCode,
    currency,
    memberName,
    role,
    locationName,
    locationType,
    syncedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_memberships';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedMembership> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('company_name')) {
      context.handle(
        _companyNameMeta,
        companyName.isAcceptableOrUnknown(
          data['company_name']!,
          _companyNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_companyNameMeta);
    }
    if (data.containsKey('country_code')) {
      context.handle(
        _countryCodeMeta,
        countryCode.isAcceptableOrUnknown(
          data['country_code']!,
          _countryCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_countryCodeMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    } else if (isInserting) {
      context.missing(_currencyMeta);
    }
    if (data.containsKey('member_name')) {
      context.handle(
        _memberNameMeta,
        memberName.isAcceptableOrUnknown(data['member_name']!, _memberNameMeta),
      );
    } else if (isInserting) {
      context.missing(_memberNameMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    } else if (isInserting) {
      context.missing(_roleMeta);
    }
    if (data.containsKey('location_name')) {
      context.handle(
        _locationNameMeta,
        locationName.isAcceptableOrUnknown(
          data['location_name']!,
          _locationNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_locationNameMeta);
    }
    if (data.containsKey('location_type')) {
      context.handle(
        _locationTypeMeta,
        locationType.isAcceptableOrUnknown(
          data['location_type']!,
          _locationTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_locationTypeMeta);
    }
    if (data.containsKey('synced_at')) {
      context.handle(
        _syncedAtMeta,
        syncedAt.isAcceptableOrUnknown(data['synced_at']!, _syncedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_syncedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {userId};
  @override
  CachedMembership map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedMembership(
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      companyName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}company_name'],
      )!,
      countryCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}country_code'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      memberName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}member_name'],
      )!,
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      )!,
      locationName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}location_name'],
      )!,
      locationType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}location_type'],
      )!,
      syncedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}synced_at'],
      )!,
    );
  }

  @override
  $CachedMembershipsTable createAlias(String alias) {
    return $CachedMembershipsTable(attachedDatabase, alias);
  }
}

class CachedMembership extends DataClass
    implements Insertable<CachedMembership> {
  final String userId;
  final String companyName;
  final String countryCode;
  final String currency;
  final String memberName;
  final String role;
  final String locationName;
  final String locationType;
  final DateTime syncedAt;
  const CachedMembership({
    required this.userId,
    required this.companyName,
    required this.countryCode,
    required this.currency,
    required this.memberName,
    required this.role,
    required this.locationName,
    required this.locationType,
    required this.syncedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['user_id'] = Variable<String>(userId);
    map['company_name'] = Variable<String>(companyName);
    map['country_code'] = Variable<String>(countryCode);
    map['currency'] = Variable<String>(currency);
    map['member_name'] = Variable<String>(memberName);
    map['role'] = Variable<String>(role);
    map['location_name'] = Variable<String>(locationName);
    map['location_type'] = Variable<String>(locationType);
    map['synced_at'] = Variable<DateTime>(syncedAt);
    return map;
  }

  CachedMembershipsCompanion toCompanion(bool nullToAbsent) {
    return CachedMembershipsCompanion(
      userId: Value(userId),
      companyName: Value(companyName),
      countryCode: Value(countryCode),
      currency: Value(currency),
      memberName: Value(memberName),
      role: Value(role),
      locationName: Value(locationName),
      locationType: Value(locationType),
      syncedAt: Value(syncedAt),
    );
  }

  factory CachedMembership.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedMembership(
      userId: serializer.fromJson<String>(json['userId']),
      companyName: serializer.fromJson<String>(json['companyName']),
      countryCode: serializer.fromJson<String>(json['countryCode']),
      currency: serializer.fromJson<String>(json['currency']),
      memberName: serializer.fromJson<String>(json['memberName']),
      role: serializer.fromJson<String>(json['role']),
      locationName: serializer.fromJson<String>(json['locationName']),
      locationType: serializer.fromJson<String>(json['locationType']),
      syncedAt: serializer.fromJson<DateTime>(json['syncedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'userId': serializer.toJson<String>(userId),
      'companyName': serializer.toJson<String>(companyName),
      'countryCode': serializer.toJson<String>(countryCode),
      'currency': serializer.toJson<String>(currency),
      'memberName': serializer.toJson<String>(memberName),
      'role': serializer.toJson<String>(role),
      'locationName': serializer.toJson<String>(locationName),
      'locationType': serializer.toJson<String>(locationType),
      'syncedAt': serializer.toJson<DateTime>(syncedAt),
    };
  }

  CachedMembership copyWith({
    String? userId,
    String? companyName,
    String? countryCode,
    String? currency,
    String? memberName,
    String? role,
    String? locationName,
    String? locationType,
    DateTime? syncedAt,
  }) => CachedMembership(
    userId: userId ?? this.userId,
    companyName: companyName ?? this.companyName,
    countryCode: countryCode ?? this.countryCode,
    currency: currency ?? this.currency,
    memberName: memberName ?? this.memberName,
    role: role ?? this.role,
    locationName: locationName ?? this.locationName,
    locationType: locationType ?? this.locationType,
    syncedAt: syncedAt ?? this.syncedAt,
  );
  CachedMembership copyWithCompanion(CachedMembershipsCompanion data) {
    return CachedMembership(
      userId: data.userId.present ? data.userId.value : this.userId,
      companyName: data.companyName.present
          ? data.companyName.value
          : this.companyName,
      countryCode: data.countryCode.present
          ? data.countryCode.value
          : this.countryCode,
      currency: data.currency.present ? data.currency.value : this.currency,
      memberName: data.memberName.present
          ? data.memberName.value
          : this.memberName,
      role: data.role.present ? data.role.value : this.role,
      locationName: data.locationName.present
          ? data.locationName.value
          : this.locationName,
      locationType: data.locationType.present
          ? data.locationType.value
          : this.locationType,
      syncedAt: data.syncedAt.present ? data.syncedAt.value : this.syncedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedMembership(')
          ..write('userId: $userId, ')
          ..write('companyName: $companyName, ')
          ..write('countryCode: $countryCode, ')
          ..write('currency: $currency, ')
          ..write('memberName: $memberName, ')
          ..write('role: $role, ')
          ..write('locationName: $locationName, ')
          ..write('locationType: $locationType, ')
          ..write('syncedAt: $syncedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    userId,
    companyName,
    countryCode,
    currency,
    memberName,
    role,
    locationName,
    locationType,
    syncedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedMembership &&
          other.userId == this.userId &&
          other.companyName == this.companyName &&
          other.countryCode == this.countryCode &&
          other.currency == this.currency &&
          other.memberName == this.memberName &&
          other.role == this.role &&
          other.locationName == this.locationName &&
          other.locationType == this.locationType &&
          other.syncedAt == this.syncedAt);
}

class CachedMembershipsCompanion extends UpdateCompanion<CachedMembership> {
  final Value<String> userId;
  final Value<String> companyName;
  final Value<String> countryCode;
  final Value<String> currency;
  final Value<String> memberName;
  final Value<String> role;
  final Value<String> locationName;
  final Value<String> locationType;
  final Value<DateTime> syncedAt;
  final Value<int> rowid;
  const CachedMembershipsCompanion({
    this.userId = const Value.absent(),
    this.companyName = const Value.absent(),
    this.countryCode = const Value.absent(),
    this.currency = const Value.absent(),
    this.memberName = const Value.absent(),
    this.role = const Value.absent(),
    this.locationName = const Value.absent(),
    this.locationType = const Value.absent(),
    this.syncedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedMembershipsCompanion.insert({
    required String userId,
    required String companyName,
    required String countryCode,
    required String currency,
    required String memberName,
    required String role,
    required String locationName,
    required String locationType,
    required DateTime syncedAt,
    this.rowid = const Value.absent(),
  }) : userId = Value(userId),
       companyName = Value(companyName),
       countryCode = Value(countryCode),
       currency = Value(currency),
       memberName = Value(memberName),
       role = Value(role),
       locationName = Value(locationName),
       locationType = Value(locationType),
       syncedAt = Value(syncedAt);
  static Insertable<CachedMembership> custom({
    Expression<String>? userId,
    Expression<String>? companyName,
    Expression<String>? countryCode,
    Expression<String>? currency,
    Expression<String>? memberName,
    Expression<String>? role,
    Expression<String>? locationName,
    Expression<String>? locationType,
    Expression<DateTime>? syncedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (userId != null) 'user_id': userId,
      if (companyName != null) 'company_name': companyName,
      if (countryCode != null) 'country_code': countryCode,
      if (currency != null) 'currency': currency,
      if (memberName != null) 'member_name': memberName,
      if (role != null) 'role': role,
      if (locationName != null) 'location_name': locationName,
      if (locationType != null) 'location_type': locationType,
      if (syncedAt != null) 'synced_at': syncedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedMembershipsCompanion copyWith({
    Value<String>? userId,
    Value<String>? companyName,
    Value<String>? countryCode,
    Value<String>? currency,
    Value<String>? memberName,
    Value<String>? role,
    Value<String>? locationName,
    Value<String>? locationType,
    Value<DateTime>? syncedAt,
    Value<int>? rowid,
  }) {
    return CachedMembershipsCompanion(
      userId: userId ?? this.userId,
      companyName: companyName ?? this.companyName,
      countryCode: countryCode ?? this.countryCode,
      currency: currency ?? this.currency,
      memberName: memberName ?? this.memberName,
      role: role ?? this.role,
      locationName: locationName ?? this.locationName,
      locationType: locationType ?? this.locationType,
      syncedAt: syncedAt ?? this.syncedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (companyName.present) {
      map['company_name'] = Variable<String>(companyName.value);
    }
    if (countryCode.present) {
      map['country_code'] = Variable<String>(countryCode.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (memberName.present) {
      map['member_name'] = Variable<String>(memberName.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (locationName.present) {
      map['location_name'] = Variable<String>(locationName.value);
    }
    if (locationType.present) {
      map['location_type'] = Variable<String>(locationType.value);
    }
    if (syncedAt.present) {
      map['synced_at'] = Variable<DateTime>(syncedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedMembershipsCompanion(')
          ..write('userId: $userId, ')
          ..write('companyName: $companyName, ')
          ..write('countryCode: $countryCode, ')
          ..write('currency: $currency, ')
          ..write('memberName: $memberName, ')
          ..write('role: $role, ')
          ..write('locationName: $locationName, ')
          ..write('locationType: $locationType, ')
          ..write('syncedAt: $syncedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $CachedMembershipsTable cachedMemberships =
      $CachedMembershipsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [cachedMemberships];
}

typedef $$CachedMembershipsTableCreateCompanionBuilder =
    CachedMembershipsCompanion Function({
      required String userId,
      required String companyName,
      required String countryCode,
      required String currency,
      required String memberName,
      required String role,
      required String locationName,
      required String locationType,
      required DateTime syncedAt,
      Value<int> rowid,
    });
typedef $$CachedMembershipsTableUpdateCompanionBuilder =
    CachedMembershipsCompanion Function({
      Value<String> userId,
      Value<String> companyName,
      Value<String> countryCode,
      Value<String> currency,
      Value<String> memberName,
      Value<String> role,
      Value<String> locationName,
      Value<String> locationType,
      Value<DateTime> syncedAt,
      Value<int> rowid,
    });

class $$CachedMembershipsTableFilterComposer
    extends Composer<_$AppDatabase, $CachedMembershipsTable> {
  $$CachedMembershipsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get companyName => $composableBuilder(
    column: $table.companyName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get countryCode => $composableBuilder(
    column: $table.countryCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get memberName => $composableBuilder(
    column: $table.memberName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get locationName => $composableBuilder(
    column: $table.locationName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get locationType => $composableBuilder(
    column: $table.locationType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get syncedAt => $composableBuilder(
    column: $table.syncedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedMembershipsTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedMembershipsTable> {
  $$CachedMembershipsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get companyName => $composableBuilder(
    column: $table.companyName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get countryCode => $composableBuilder(
    column: $table.countryCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get memberName => $composableBuilder(
    column: $table.memberName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get locationName => $composableBuilder(
    column: $table.locationName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get locationType => $composableBuilder(
    column: $table.locationType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get syncedAt => $composableBuilder(
    column: $table.syncedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedMembershipsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedMembershipsTable> {
  $$CachedMembershipsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get companyName => $composableBuilder(
    column: $table.companyName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get countryCode => $composableBuilder(
    column: $table.countryCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<String> get memberName => $composableBuilder(
    column: $table.memberName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<String> get locationName => $composableBuilder(
    column: $table.locationName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get locationType => $composableBuilder(
    column: $table.locationType,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get syncedAt =>
      $composableBuilder(column: $table.syncedAt, builder: (column) => column);
}

class $$CachedMembershipsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedMembershipsTable,
          CachedMembership,
          $$CachedMembershipsTableFilterComposer,
          $$CachedMembershipsTableOrderingComposer,
          $$CachedMembershipsTableAnnotationComposer,
          $$CachedMembershipsTableCreateCompanionBuilder,
          $$CachedMembershipsTableUpdateCompanionBuilder,
          (
            CachedMembership,
            BaseReferences<
              _$AppDatabase,
              $CachedMembershipsTable,
              CachedMembership
            >,
          ),
          CachedMembership,
          PrefetchHooks Function()
        > {
  $$CachedMembershipsTableTableManager(
    _$AppDatabase db,
    $CachedMembershipsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedMembershipsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedMembershipsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedMembershipsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> userId = const Value.absent(),
                Value<String> companyName = const Value.absent(),
                Value<String> countryCode = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<String> memberName = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<String> locationName = const Value.absent(),
                Value<String> locationType = const Value.absent(),
                Value<DateTime> syncedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedMembershipsCompanion(
                userId: userId,
                companyName: companyName,
                countryCode: countryCode,
                currency: currency,
                memberName: memberName,
                role: role,
                locationName: locationName,
                locationType: locationType,
                syncedAt: syncedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String userId,
                required String companyName,
                required String countryCode,
                required String currency,
                required String memberName,
                required String role,
                required String locationName,
                required String locationType,
                required DateTime syncedAt,
                Value<int> rowid = const Value.absent(),
              }) => CachedMembershipsCompanion.insert(
                userId: userId,
                companyName: companyName,
                countryCode: countryCode,
                currency: currency,
                memberName: memberName,
                role: role,
                locationName: locationName,
                locationType: locationType,
                syncedAt: syncedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CachedMembershipsTable, CachedMembership>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $CachedMembershipsTable,
                    CachedMembership
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedMembershipsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedMembershipsTable,
      CachedMembership,
      $$CachedMembershipsTableFilterComposer,
      $$CachedMembershipsTableOrderingComposer,
      $$CachedMembershipsTableAnnotationComposer,
      $$CachedMembershipsTableCreateCompanionBuilder,
      $$CachedMembershipsTableUpdateCompanionBuilder,
      (
        CachedMembership,
        BaseReferences<
          _$AppDatabase,
          $CachedMembershipsTable,
          CachedMembership
        >,
      ),
      CachedMembership,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$CachedMembershipsTableTableManager get cachedMemberships =>
      $$CachedMembershipsTableTableManager(_db, _db.cachedMemberships);
}
