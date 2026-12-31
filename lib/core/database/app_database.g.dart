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

class $UbicacionesTable extends Ubicaciones
    with TableInfo<$UbicacionesTable, LocalUbicacion> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UbicacionesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nombreMeta = const VerificationMeta('nombre');
  @override
  late final GeneratedColumn<String> nombre = GeneratedColumn<String>(
    'nombre',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tipoMeta = const VerificationMeta('tipo');
  @override
  late final GeneratedColumn<String> tipo = GeneratedColumn<String>(
    'tipo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _activaMeta = const VerificationMeta('activa');
  @override
  late final GeneratedColumn<bool> activa = GeneratedColumn<bool>(
    'activa',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("activa" IN (0, 1))',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [id, nombre, tipo, activa];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ubicaciones';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalUbicacion> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('nombre')) {
      context.handle(
        _nombreMeta,
        nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta),
      );
    } else if (isInserting) {
      context.missing(_nombreMeta);
    }
    if (data.containsKey('tipo')) {
      context.handle(
        _tipoMeta,
        tipo.isAcceptableOrUnknown(data['tipo']!, _tipoMeta),
      );
    } else if (isInserting) {
      context.missing(_tipoMeta);
    }
    if (data.containsKey('activa')) {
      context.handle(
        _activaMeta,
        activa.isAcceptableOrUnknown(data['activa']!, _activaMeta),
      );
    } else if (isInserting) {
      context.missing(_activaMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalUbicacion map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalUbicacion(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      nombre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre'],
      )!,
      tipo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tipo'],
      )!,
      activa: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}activa'],
      )!,
    );
  }

  @override
  $UbicacionesTable createAlias(String alias) {
    return $UbicacionesTable(attachedDatabase, alias);
  }
}

class LocalUbicacion extends DataClass implements Insertable<LocalUbicacion> {
  final String id;
  final String nombre;
  final String tipo;
  final bool activa;
  const LocalUbicacion({
    required this.id,
    required this.nombre,
    required this.tipo,
    required this.activa,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['nombre'] = Variable<String>(nombre);
    map['tipo'] = Variable<String>(tipo);
    map['activa'] = Variable<bool>(activa);
    return map;
  }

  UbicacionesCompanion toCompanion(bool nullToAbsent) {
    return UbicacionesCompanion(
      id: Value(id),
      nombre: Value(nombre),
      tipo: Value(tipo),
      activa: Value(activa),
    );
  }

  factory LocalUbicacion.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalUbicacion(
      id: serializer.fromJson<String>(json['id']),
      nombre: serializer.fromJson<String>(json['nombre']),
      tipo: serializer.fromJson<String>(json['tipo']),
      activa: serializer.fromJson<bool>(json['activa']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'nombre': serializer.toJson<String>(nombre),
      'tipo': serializer.toJson<String>(tipo),
      'activa': serializer.toJson<bool>(activa),
    };
  }

  LocalUbicacion copyWith({
    String? id,
    String? nombre,
    String? tipo,
    bool? activa,
  }) => LocalUbicacion(
    id: id ?? this.id,
    nombre: nombre ?? this.nombre,
    tipo: tipo ?? this.tipo,
    activa: activa ?? this.activa,
  );
  LocalUbicacion copyWithCompanion(UbicacionesCompanion data) {
    return LocalUbicacion(
      id: data.id.present ? data.id.value : this.id,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      tipo: data.tipo.present ? data.tipo.value : this.tipo,
      activa: data.activa.present ? data.activa.value : this.activa,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalUbicacion(')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('tipo: $tipo, ')
          ..write('activa: $activa')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, nombre, tipo, activa);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalUbicacion &&
          other.id == this.id &&
          other.nombre == this.nombre &&
          other.tipo == this.tipo &&
          other.activa == this.activa);
}

class UbicacionesCompanion extends UpdateCompanion<LocalUbicacion> {
  final Value<String> id;
  final Value<String> nombre;
  final Value<String> tipo;
  final Value<bool> activa;
  final Value<int> rowid;
  const UbicacionesCompanion({
    this.id = const Value.absent(),
    this.nombre = const Value.absent(),
    this.tipo = const Value.absent(),
    this.activa = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UbicacionesCompanion.insert({
    required String id,
    required String nombre,
    required String tipo,
    required bool activa,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       nombre = Value(nombre),
       tipo = Value(tipo),
       activa = Value(activa);
  static Insertable<LocalUbicacion> custom({
    Expression<String>? id,
    Expression<String>? nombre,
    Expression<String>? tipo,
    Expression<bool>? activa,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nombre != null) 'nombre': nombre,
      if (tipo != null) 'tipo': tipo,
      if (activa != null) 'activa': activa,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UbicacionesCompanion copyWith({
    Value<String>? id,
    Value<String>? nombre,
    Value<String>? tipo,
    Value<bool>? activa,
    Value<int>? rowid,
  }) {
    return UbicacionesCompanion(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      tipo: tipo ?? this.tipo,
      activa: activa ?? this.activa,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (nombre.present) {
      map['nombre'] = Variable<String>(nombre.value);
    }
    if (tipo.present) {
      map['tipo'] = Variable<String>(tipo.value);
    }
    if (activa.present) {
      map['activa'] = Variable<bool>(activa.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UbicacionesCompanion(')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('tipo: $tipo, ')
          ..write('activa: $activa, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CategoriasTable extends Categorias
    with TableInfo<$CategoriasTable, LocalCategoria> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoriasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoriaPadreIdMeta = const VerificationMeta(
    'categoriaPadreId',
  );
  @override
  late final GeneratedColumn<String> categoriaPadreId = GeneratedColumn<String>(
    'categoria_padre_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nombreMeta = const VerificationMeta('nombre');
  @override
  late final GeneratedColumn<String> nombre = GeneratedColumn<String>(
    'nombre',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _activaMeta = const VerificationMeta('activa');
  @override
  late final GeneratedColumn<bool> activa = GeneratedColumn<bool>(
    'activa',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("activa" IN (0, 1))',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [id, categoriaPadreId, nombre, activa];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'categorias';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalCategoria> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('categoria_padre_id')) {
      context.handle(
        _categoriaPadreIdMeta,
        categoriaPadreId.isAcceptableOrUnknown(
          data['categoria_padre_id']!,
          _categoriaPadreIdMeta,
        ),
      );
    }
    if (data.containsKey('nombre')) {
      context.handle(
        _nombreMeta,
        nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta),
      );
    } else if (isInserting) {
      context.missing(_nombreMeta);
    }
    if (data.containsKey('activa')) {
      context.handle(
        _activaMeta,
        activa.isAcceptableOrUnknown(data['activa']!, _activaMeta),
      );
    } else if (isInserting) {
      context.missing(_activaMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalCategoria map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalCategoria(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      categoriaPadreId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}categoria_padre_id'],
      ),
      nombre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre'],
      )!,
      activa: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}activa'],
      )!,
    );
  }

  @override
  $CategoriasTable createAlias(String alias) {
    return $CategoriasTable(attachedDatabase, alias);
  }
}

class LocalCategoria extends DataClass implements Insertable<LocalCategoria> {
  final String id;
  final String? categoriaPadreId;
  final String nombre;
  final bool activa;
  const LocalCategoria({
    required this.id,
    this.categoriaPadreId,
    required this.nombre,
    required this.activa,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || categoriaPadreId != null) {
      map['categoria_padre_id'] = Variable<String>(categoriaPadreId);
    }
    map['nombre'] = Variable<String>(nombre);
    map['activa'] = Variable<bool>(activa);
    return map;
  }

  CategoriasCompanion toCompanion(bool nullToAbsent) {
    return CategoriasCompanion(
      id: Value(id),
      categoriaPadreId: categoriaPadreId == null && nullToAbsent
          ? const Value.absent()
          : Value(categoriaPadreId),
      nombre: Value(nombre),
      activa: Value(activa),
    );
  }

  factory LocalCategoria.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalCategoria(
      id: serializer.fromJson<String>(json['id']),
      categoriaPadreId: serializer.fromJson<String?>(json['categoriaPadreId']),
      nombre: serializer.fromJson<String>(json['nombre']),
      activa: serializer.fromJson<bool>(json['activa']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'categoriaPadreId': serializer.toJson<String?>(categoriaPadreId),
      'nombre': serializer.toJson<String>(nombre),
      'activa': serializer.toJson<bool>(activa),
    };
  }

  LocalCategoria copyWith({
    String? id,
    Value<String?> categoriaPadreId = const Value.absent(),
    String? nombre,
    bool? activa,
  }) => LocalCategoria(
    id: id ?? this.id,
    categoriaPadreId: categoriaPadreId.present
        ? categoriaPadreId.value
        : this.categoriaPadreId,
    nombre: nombre ?? this.nombre,
    activa: activa ?? this.activa,
  );
  LocalCategoria copyWithCompanion(CategoriasCompanion data) {
    return LocalCategoria(
      id: data.id.present ? data.id.value : this.id,
      categoriaPadreId: data.categoriaPadreId.present
          ? data.categoriaPadreId.value
          : this.categoriaPadreId,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      activa: data.activa.present ? data.activa.value : this.activa,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalCategoria(')
          ..write('id: $id, ')
          ..write('categoriaPadreId: $categoriaPadreId, ')
          ..write('nombre: $nombre, ')
          ..write('activa: $activa')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, categoriaPadreId, nombre, activa);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalCategoria &&
          other.id == this.id &&
          other.categoriaPadreId == this.categoriaPadreId &&
          other.nombre == this.nombre &&
          other.activa == this.activa);
}

class CategoriasCompanion extends UpdateCompanion<LocalCategoria> {
  final Value<String> id;
  final Value<String?> categoriaPadreId;
  final Value<String> nombre;
  final Value<bool> activa;
  final Value<int> rowid;
  const CategoriasCompanion({
    this.id = const Value.absent(),
    this.categoriaPadreId = const Value.absent(),
    this.nombre = const Value.absent(),
    this.activa = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CategoriasCompanion.insert({
    required String id,
    this.categoriaPadreId = const Value.absent(),
    required String nombre,
    required bool activa,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       nombre = Value(nombre),
       activa = Value(activa);
  static Insertable<LocalCategoria> custom({
    Expression<String>? id,
    Expression<String>? categoriaPadreId,
    Expression<String>? nombre,
    Expression<bool>? activa,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (categoriaPadreId != null) 'categoria_padre_id': categoriaPadreId,
      if (nombre != null) 'nombre': nombre,
      if (activa != null) 'activa': activa,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CategoriasCompanion copyWith({
    Value<String>? id,
    Value<String?>? categoriaPadreId,
    Value<String>? nombre,
    Value<bool>? activa,
    Value<int>? rowid,
  }) {
    return CategoriasCompanion(
      id: id ?? this.id,
      categoriaPadreId: categoriaPadreId ?? this.categoriaPadreId,
      nombre: nombre ?? this.nombre,
      activa: activa ?? this.activa,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (categoriaPadreId.present) {
      map['categoria_padre_id'] = Variable<String>(categoriaPadreId.value);
    }
    if (nombre.present) {
      map['nombre'] = Variable<String>(nombre.value);
    }
    if (activa.present) {
      map['activa'] = Variable<bool>(activa.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoriasCompanion(')
          ..write('id: $id, ')
          ..write('categoriaPadreId: $categoriaPadreId, ')
          ..write('nombre: $nombre, ')
          ..write('activa: $activa, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProductosTable extends Productos
    with TableInfo<$ProductosTable, LocalProducto> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProductosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nombreMeta = const VerificationMeta('nombre');
  @override
  late final GeneratedColumn<String> nombre = GeneratedColumn<String>(
    'nombre',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _skuMeta = const VerificationMeta('sku');
  @override
  late final GeneratedColumn<String> sku = GeneratedColumn<String>(
    'sku',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _codigoBarrasMeta = const VerificationMeta(
    'codigoBarras',
  );
  @override
  late final GeneratedColumn<String> codigoBarras = GeneratedColumn<String>(
    'codigo_barras',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _categoriaIdMeta = const VerificationMeta(
    'categoriaId',
  );
  @override
  late final GeneratedColumn<String> categoriaId = GeneratedColumn<String>(
    'categoria_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _subcategoriaIdMeta = const VerificationMeta(
    'subcategoriaId',
  );
  @override
  late final GeneratedColumn<String> subcategoriaId = GeneratedColumn<String>(
    'subcategoria_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _unidadMedidaMeta = const VerificationMeta(
    'unidadMedida',
  );
  @override
  late final GeneratedColumn<String> unidadMedida = GeneratedColumn<String>(
    'unidad_medida',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _marcaMeta = const VerificationMeta('marca');
  @override
  late final GeneratedColumn<String> marca = GeneratedColumn<String>(
    'marca',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _stockMinimoMeta = const VerificationMeta(
    'stockMinimo',
  );
  @override
  late final GeneratedColumn<int> stockMinimo = GeneratedColumn<int>(
    'stock_minimo',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fotoRutaMeta = const VerificationMeta(
    'fotoRuta',
  );
  @override
  late final GeneratedColumn<String> fotoRuta = GeneratedColumn<String>(
    'foto_ruta',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _activoMeta = const VerificationMeta('activo');
  @override
  late final GeneratedColumn<bool> activo = GeneratedColumn<bool>(
    'activo',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("activo" IN (0, 1))',
    ),
  );
  static const VerificationMeta _busquedaMeta = const VerificationMeta(
    'busqueda',
  );
  @override
  late final GeneratedColumn<String> busqueda = GeneratedColumn<String>(
    'busqueda',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nombre,
    sku,
    codigoBarras,
    categoriaId,
    subcategoriaId,
    unidadMedida,
    marca,
    stockMinimo,
    fotoRuta,
    activo,
    busqueda,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'productos';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalProducto> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('nombre')) {
      context.handle(
        _nombreMeta,
        nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta),
      );
    } else if (isInserting) {
      context.missing(_nombreMeta);
    }
    if (data.containsKey('sku')) {
      context.handle(
        _skuMeta,
        sku.isAcceptableOrUnknown(data['sku']!, _skuMeta),
      );
    }
    if (data.containsKey('codigo_barras')) {
      context.handle(
        _codigoBarrasMeta,
        codigoBarras.isAcceptableOrUnknown(
          data['codigo_barras']!,
          _codigoBarrasMeta,
        ),
      );
    }
    if (data.containsKey('categoria_id')) {
      context.handle(
        _categoriaIdMeta,
        categoriaId.isAcceptableOrUnknown(
          data['categoria_id']!,
          _categoriaIdMeta,
        ),
      );
    }
    if (data.containsKey('subcategoria_id')) {
      context.handle(
        _subcategoriaIdMeta,
        subcategoriaId.isAcceptableOrUnknown(
          data['subcategoria_id']!,
          _subcategoriaIdMeta,
        ),
      );
    }
    if (data.containsKey('unidad_medida')) {
      context.handle(
        _unidadMedidaMeta,
        unidadMedida.isAcceptableOrUnknown(
          data['unidad_medida']!,
          _unidadMedidaMeta,
        ),
      );
    }
    if (data.containsKey('marca')) {
      context.handle(
        _marcaMeta,
        marca.isAcceptableOrUnknown(data['marca']!, _marcaMeta),
      );
    }
    if (data.containsKey('stock_minimo')) {
      context.handle(
        _stockMinimoMeta,
        stockMinimo.isAcceptableOrUnknown(
          data['stock_minimo']!,
          _stockMinimoMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_stockMinimoMeta);
    }
    if (data.containsKey('foto_ruta')) {
      context.handle(
        _fotoRutaMeta,
        fotoRuta.isAcceptableOrUnknown(data['foto_ruta']!, _fotoRutaMeta),
      );
    }
    if (data.containsKey('activo')) {
      context.handle(
        _activoMeta,
        activo.isAcceptableOrUnknown(data['activo']!, _activoMeta),
      );
    } else if (isInserting) {
      context.missing(_activoMeta);
    }
    if (data.containsKey('busqueda')) {
      context.handle(
        _busquedaMeta,
        busqueda.isAcceptableOrUnknown(data['busqueda']!, _busquedaMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalProducto map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalProducto(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      nombre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre'],
      )!,
      sku: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sku'],
      ),
      codigoBarras: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}codigo_barras'],
      ),
      categoriaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}categoria_id'],
      ),
      subcategoriaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subcategoria_id'],
      ),
      unidadMedida: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unidad_medida'],
      ),
      marca: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}marca'],
      ),
      stockMinimo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}stock_minimo'],
      )!,
      fotoRuta: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}foto_ruta'],
      ),
      activo: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}activo'],
      )!,
      busqueda: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}busqueda'],
      ),
    );
  }

  @override
  $ProductosTable createAlias(String alias) {
    return $ProductosTable(attachedDatabase, alias);
  }
}

class LocalProducto extends DataClass implements Insertable<LocalProducto> {
  final String id;
  final String nombre;
  final String? sku;
  final String? codigoBarras;
  final String? categoriaId;
  final String? subcategoriaId;
  final String? unidadMedida;
  final String? marca;
  final int stockMinimo;
  final String? fotoRuta;
  final bool activo;
  final String? busqueda;
  const LocalProducto({
    required this.id,
    required this.nombre,
    this.sku,
    this.codigoBarras,
    this.categoriaId,
    this.subcategoriaId,
    this.unidadMedida,
    this.marca,
    required this.stockMinimo,
    this.fotoRuta,
    required this.activo,
    this.busqueda,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['nombre'] = Variable<String>(nombre);
    if (!nullToAbsent || sku != null) {
      map['sku'] = Variable<String>(sku);
    }
    if (!nullToAbsent || codigoBarras != null) {
      map['codigo_barras'] = Variable<String>(codigoBarras);
    }
    if (!nullToAbsent || categoriaId != null) {
      map['categoria_id'] = Variable<String>(categoriaId);
    }
    if (!nullToAbsent || subcategoriaId != null) {
      map['subcategoria_id'] = Variable<String>(subcategoriaId);
    }
    if (!nullToAbsent || unidadMedida != null) {
      map['unidad_medida'] = Variable<String>(unidadMedida);
    }
    if (!nullToAbsent || marca != null) {
      map['marca'] = Variable<String>(marca);
    }
    map['stock_minimo'] = Variable<int>(stockMinimo);
    if (!nullToAbsent || fotoRuta != null) {
      map['foto_ruta'] = Variable<String>(fotoRuta);
    }
    map['activo'] = Variable<bool>(activo);
    if (!nullToAbsent || busqueda != null) {
      map['busqueda'] = Variable<String>(busqueda);
    }
    return map;
  }

  ProductosCompanion toCompanion(bool nullToAbsent) {
    return ProductosCompanion(
      id: Value(id),
      nombre: Value(nombre),
      sku: sku == null && nullToAbsent ? const Value.absent() : Value(sku),
      codigoBarras: codigoBarras == null && nullToAbsent
          ? const Value.absent()
          : Value(codigoBarras),
      categoriaId: categoriaId == null && nullToAbsent
          ? const Value.absent()
          : Value(categoriaId),
      subcategoriaId: subcategoriaId == null && nullToAbsent
          ? const Value.absent()
          : Value(subcategoriaId),
      unidadMedida: unidadMedida == null && nullToAbsent
          ? const Value.absent()
          : Value(unidadMedida),
      marca: marca == null && nullToAbsent
          ? const Value.absent()
          : Value(marca),
      stockMinimo: Value(stockMinimo),
      fotoRuta: fotoRuta == null && nullToAbsent
          ? const Value.absent()
          : Value(fotoRuta),
      activo: Value(activo),
      busqueda: busqueda == null && nullToAbsent
          ? const Value.absent()
          : Value(busqueda),
    );
  }

  factory LocalProducto.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalProducto(
      id: serializer.fromJson<String>(json['id']),
      nombre: serializer.fromJson<String>(json['nombre']),
      sku: serializer.fromJson<String?>(json['sku']),
      codigoBarras: serializer.fromJson<String?>(json['codigoBarras']),
      categoriaId: serializer.fromJson<String?>(json['categoriaId']),
      subcategoriaId: serializer.fromJson<String?>(json['subcategoriaId']),
      unidadMedida: serializer.fromJson<String?>(json['unidadMedida']),
      marca: serializer.fromJson<String?>(json['marca']),
      stockMinimo: serializer.fromJson<int>(json['stockMinimo']),
      fotoRuta: serializer.fromJson<String?>(json['fotoRuta']),
      activo: serializer.fromJson<bool>(json['activo']),
      busqueda: serializer.fromJson<String?>(json['busqueda']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'nombre': serializer.toJson<String>(nombre),
      'sku': serializer.toJson<String?>(sku),
      'codigoBarras': serializer.toJson<String?>(codigoBarras),
      'categoriaId': serializer.toJson<String?>(categoriaId),
      'subcategoriaId': serializer.toJson<String?>(subcategoriaId),
      'unidadMedida': serializer.toJson<String?>(unidadMedida),
      'marca': serializer.toJson<String?>(marca),
      'stockMinimo': serializer.toJson<int>(stockMinimo),
      'fotoRuta': serializer.toJson<String?>(fotoRuta),
      'activo': serializer.toJson<bool>(activo),
      'busqueda': serializer.toJson<String?>(busqueda),
    };
  }

  LocalProducto copyWith({
    String? id,
    String? nombre,
    Value<String?> sku = const Value.absent(),
    Value<String?> codigoBarras = const Value.absent(),
    Value<String?> categoriaId = const Value.absent(),
    Value<String?> subcategoriaId = const Value.absent(),
    Value<String?> unidadMedida = const Value.absent(),
    Value<String?> marca = const Value.absent(),
    int? stockMinimo,
    Value<String?> fotoRuta = const Value.absent(),
    bool? activo,
    Value<String?> busqueda = const Value.absent(),
  }) => LocalProducto(
    id: id ?? this.id,
    nombre: nombre ?? this.nombre,
    sku: sku.present ? sku.value : this.sku,
    codigoBarras: codigoBarras.present ? codigoBarras.value : this.codigoBarras,
    categoriaId: categoriaId.present ? categoriaId.value : this.categoriaId,
    subcategoriaId: subcategoriaId.present
        ? subcategoriaId.value
        : this.subcategoriaId,
    unidadMedida: unidadMedida.present ? unidadMedida.value : this.unidadMedida,
    marca: marca.present ? marca.value : this.marca,
    stockMinimo: stockMinimo ?? this.stockMinimo,
    fotoRuta: fotoRuta.present ? fotoRuta.value : this.fotoRuta,
    activo: activo ?? this.activo,
    busqueda: busqueda.present ? busqueda.value : this.busqueda,
  );
  LocalProducto copyWithCompanion(ProductosCompanion data) {
    return LocalProducto(
      id: data.id.present ? data.id.value : this.id,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      sku: data.sku.present ? data.sku.value : this.sku,
      codigoBarras: data.codigoBarras.present
          ? data.codigoBarras.value
          : this.codigoBarras,
      categoriaId: data.categoriaId.present
          ? data.categoriaId.value
          : this.categoriaId,
      subcategoriaId: data.subcategoriaId.present
          ? data.subcategoriaId.value
          : this.subcategoriaId,
      unidadMedida: data.unidadMedida.present
          ? data.unidadMedida.value
          : this.unidadMedida,
      marca: data.marca.present ? data.marca.value : this.marca,
      stockMinimo: data.stockMinimo.present
          ? data.stockMinimo.value
          : this.stockMinimo,
      fotoRuta: data.fotoRuta.present ? data.fotoRuta.value : this.fotoRuta,
      activo: data.activo.present ? data.activo.value : this.activo,
      busqueda: data.busqueda.present ? data.busqueda.value : this.busqueda,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalProducto(')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('sku: $sku, ')
          ..write('codigoBarras: $codigoBarras, ')
          ..write('categoriaId: $categoriaId, ')
          ..write('subcategoriaId: $subcategoriaId, ')
          ..write('unidadMedida: $unidadMedida, ')
          ..write('marca: $marca, ')
          ..write('stockMinimo: $stockMinimo, ')
          ..write('fotoRuta: $fotoRuta, ')
          ..write('activo: $activo, ')
          ..write('busqueda: $busqueda')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    nombre,
    sku,
    codigoBarras,
    categoriaId,
    subcategoriaId,
    unidadMedida,
    marca,
    stockMinimo,
    fotoRuta,
    activo,
    busqueda,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalProducto &&
          other.id == this.id &&
          other.nombre == this.nombre &&
          other.sku == this.sku &&
          other.codigoBarras == this.codigoBarras &&
          other.categoriaId == this.categoriaId &&
          other.subcategoriaId == this.subcategoriaId &&
          other.unidadMedida == this.unidadMedida &&
          other.marca == this.marca &&
          other.stockMinimo == this.stockMinimo &&
          other.fotoRuta == this.fotoRuta &&
          other.activo == this.activo &&
          other.busqueda == this.busqueda);
}

class ProductosCompanion extends UpdateCompanion<LocalProducto> {
  final Value<String> id;
  final Value<String> nombre;
  final Value<String?> sku;
  final Value<String?> codigoBarras;
  final Value<String?> categoriaId;
  final Value<String?> subcategoriaId;
  final Value<String?> unidadMedida;
  final Value<String?> marca;
  final Value<int> stockMinimo;
  final Value<String?> fotoRuta;
  final Value<bool> activo;
  final Value<String?> busqueda;
  final Value<int> rowid;
  const ProductosCompanion({
    this.id = const Value.absent(),
    this.nombre = const Value.absent(),
    this.sku = const Value.absent(),
    this.codigoBarras = const Value.absent(),
    this.categoriaId = const Value.absent(),
    this.subcategoriaId = const Value.absent(),
    this.unidadMedida = const Value.absent(),
    this.marca = const Value.absent(),
    this.stockMinimo = const Value.absent(),
    this.fotoRuta = const Value.absent(),
    this.activo = const Value.absent(),
    this.busqueda = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProductosCompanion.insert({
    required String id,
    required String nombre,
    this.sku = const Value.absent(),
    this.codigoBarras = const Value.absent(),
    this.categoriaId = const Value.absent(),
    this.subcategoriaId = const Value.absent(),
    this.unidadMedida = const Value.absent(),
    this.marca = const Value.absent(),
    required int stockMinimo,
    this.fotoRuta = const Value.absent(),
    required bool activo,
    this.busqueda = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       nombre = Value(nombre),
       stockMinimo = Value(stockMinimo),
       activo = Value(activo);
  static Insertable<LocalProducto> custom({
    Expression<String>? id,
    Expression<String>? nombre,
    Expression<String>? sku,
    Expression<String>? codigoBarras,
    Expression<String>? categoriaId,
    Expression<String>? subcategoriaId,
    Expression<String>? unidadMedida,
    Expression<String>? marca,
    Expression<int>? stockMinimo,
    Expression<String>? fotoRuta,
    Expression<bool>? activo,
    Expression<String>? busqueda,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nombre != null) 'nombre': nombre,
      if (sku != null) 'sku': sku,
      if (codigoBarras != null) 'codigo_barras': codigoBarras,
      if (categoriaId != null) 'categoria_id': categoriaId,
      if (subcategoriaId != null) 'subcategoria_id': subcategoriaId,
      if (unidadMedida != null) 'unidad_medida': unidadMedida,
      if (marca != null) 'marca': marca,
      if (stockMinimo != null) 'stock_minimo': stockMinimo,
      if (fotoRuta != null) 'foto_ruta': fotoRuta,
      if (activo != null) 'activo': activo,
      if (busqueda != null) 'busqueda': busqueda,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProductosCompanion copyWith({
    Value<String>? id,
    Value<String>? nombre,
    Value<String?>? sku,
    Value<String?>? codigoBarras,
    Value<String?>? categoriaId,
    Value<String?>? subcategoriaId,
    Value<String?>? unidadMedida,
    Value<String?>? marca,
    Value<int>? stockMinimo,
    Value<String?>? fotoRuta,
    Value<bool>? activo,
    Value<String?>? busqueda,
    Value<int>? rowid,
  }) {
    return ProductosCompanion(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      sku: sku ?? this.sku,
      codigoBarras: codigoBarras ?? this.codigoBarras,
      categoriaId: categoriaId ?? this.categoriaId,
      subcategoriaId: subcategoriaId ?? this.subcategoriaId,
      unidadMedida: unidadMedida ?? this.unidadMedida,
      marca: marca ?? this.marca,
      stockMinimo: stockMinimo ?? this.stockMinimo,
      fotoRuta: fotoRuta ?? this.fotoRuta,
      activo: activo ?? this.activo,
      busqueda: busqueda ?? this.busqueda,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (nombre.present) {
      map['nombre'] = Variable<String>(nombre.value);
    }
    if (sku.present) {
      map['sku'] = Variable<String>(sku.value);
    }
    if (codigoBarras.present) {
      map['codigo_barras'] = Variable<String>(codigoBarras.value);
    }
    if (categoriaId.present) {
      map['categoria_id'] = Variable<String>(categoriaId.value);
    }
    if (subcategoriaId.present) {
      map['subcategoria_id'] = Variable<String>(subcategoriaId.value);
    }
    if (unidadMedida.present) {
      map['unidad_medida'] = Variable<String>(unidadMedida.value);
    }
    if (marca.present) {
      map['marca'] = Variable<String>(marca.value);
    }
    if (stockMinimo.present) {
      map['stock_minimo'] = Variable<int>(stockMinimo.value);
    }
    if (fotoRuta.present) {
      map['foto_ruta'] = Variable<String>(fotoRuta.value);
    }
    if (activo.present) {
      map['activo'] = Variable<bool>(activo.value);
    }
    if (busqueda.present) {
      map['busqueda'] = Variable<String>(busqueda.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProductosCompanion(')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('sku: $sku, ')
          ..write('codigoBarras: $codigoBarras, ')
          ..write('categoriaId: $categoriaId, ')
          ..write('subcategoriaId: $subcategoriaId, ')
          ..write('unidadMedida: $unidadMedida, ')
          ..write('marca: $marca, ')
          ..write('stockMinimo: $stockMinimo, ')
          ..write('fotoRuta: $fotoRuta, ')
          ..write('activo: $activo, ')
          ..write('busqueda: $busqueda, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProductoPreciosTable extends ProductoPrecios
    with TableInfo<$ProductoPreciosTable, LocalProductoPrecio> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProductoPreciosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _productoIdMeta = const VerificationMeta(
    'productoId',
  );
  @override
  late final GeneratedColumn<String> productoId = GeneratedColumn<String>(
    'producto_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _desdeMeta = const VerificationMeta('desde');
  @override
  late final GeneratedColumn<int> desde = GeneratedColumn<int>(
    'desde',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _precioMicrosMeta = const VerificationMeta(
    'precioMicros',
  );
  @override
  late final GeneratedColumn<int> precioMicros = GeneratedColumn<int>(
    'precio_micros',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _etiquetaMeta = const VerificationMeta(
    'etiqueta',
  );
  @override
  late final GeneratedColumn<String> etiqueta = GeneratedColumn<String>(
    'etiqueta',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    productoId,
    desde,
    precioMicros,
    etiqueta,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'producto_precios';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalProductoPrecio> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('producto_id')) {
      context.handle(
        _productoIdMeta,
        productoId.isAcceptableOrUnknown(data['producto_id']!, _productoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_productoIdMeta);
    }
    if (data.containsKey('desde')) {
      context.handle(
        _desdeMeta,
        desde.isAcceptableOrUnknown(data['desde']!, _desdeMeta),
      );
    } else if (isInserting) {
      context.missing(_desdeMeta);
    }
    if (data.containsKey('precio_micros')) {
      context.handle(
        _precioMicrosMeta,
        precioMicros.isAcceptableOrUnknown(
          data['precio_micros']!,
          _precioMicrosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_precioMicrosMeta);
    }
    if (data.containsKey('etiqueta')) {
      context.handle(
        _etiquetaMeta,
        etiqueta.isAcceptableOrUnknown(data['etiqueta']!, _etiquetaMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalProductoPrecio map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalProductoPrecio(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      productoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}producto_id'],
      )!,
      desde: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}desde'],
      )!,
      precioMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}precio_micros'],
      )!,
      etiqueta: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}etiqueta'],
      ),
    );
  }

  @override
  $ProductoPreciosTable createAlias(String alias) {
    return $ProductoPreciosTable(attachedDatabase, alias);
  }
}

class LocalProductoPrecio extends DataClass
    implements Insertable<LocalProductoPrecio> {
  final String id;
  final String productoId;
  final int desde;
  final int precioMicros;
  final String? etiqueta;
  const LocalProductoPrecio({
    required this.id,
    required this.productoId,
    required this.desde,
    required this.precioMicros,
    this.etiqueta,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['producto_id'] = Variable<String>(productoId);
    map['desde'] = Variable<int>(desde);
    map['precio_micros'] = Variable<int>(precioMicros);
    if (!nullToAbsent || etiqueta != null) {
      map['etiqueta'] = Variable<String>(etiqueta);
    }
    return map;
  }

  ProductoPreciosCompanion toCompanion(bool nullToAbsent) {
    return ProductoPreciosCompanion(
      id: Value(id),
      productoId: Value(productoId),
      desde: Value(desde),
      precioMicros: Value(precioMicros),
      etiqueta: etiqueta == null && nullToAbsent
          ? const Value.absent()
          : Value(etiqueta),
    );
  }

  factory LocalProductoPrecio.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalProductoPrecio(
      id: serializer.fromJson<String>(json['id']),
      productoId: serializer.fromJson<String>(json['productoId']),
      desde: serializer.fromJson<int>(json['desde']),
      precioMicros: serializer.fromJson<int>(json['precioMicros']),
      etiqueta: serializer.fromJson<String?>(json['etiqueta']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'productoId': serializer.toJson<String>(productoId),
      'desde': serializer.toJson<int>(desde),
      'precioMicros': serializer.toJson<int>(precioMicros),
      'etiqueta': serializer.toJson<String?>(etiqueta),
    };
  }

  LocalProductoPrecio copyWith({
    String? id,
    String? productoId,
    int? desde,
    int? precioMicros,
    Value<String?> etiqueta = const Value.absent(),
  }) => LocalProductoPrecio(
    id: id ?? this.id,
    productoId: productoId ?? this.productoId,
    desde: desde ?? this.desde,
    precioMicros: precioMicros ?? this.precioMicros,
    etiqueta: etiqueta.present ? etiqueta.value : this.etiqueta,
  );
  LocalProductoPrecio copyWithCompanion(ProductoPreciosCompanion data) {
    return LocalProductoPrecio(
      id: data.id.present ? data.id.value : this.id,
      productoId: data.productoId.present
          ? data.productoId.value
          : this.productoId,
      desde: data.desde.present ? data.desde.value : this.desde,
      precioMicros: data.precioMicros.present
          ? data.precioMicros.value
          : this.precioMicros,
      etiqueta: data.etiqueta.present ? data.etiqueta.value : this.etiqueta,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalProductoPrecio(')
          ..write('id: $id, ')
          ..write('productoId: $productoId, ')
          ..write('desde: $desde, ')
          ..write('precioMicros: $precioMicros, ')
          ..write('etiqueta: $etiqueta')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, productoId, desde, precioMicros, etiqueta);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalProductoPrecio &&
          other.id == this.id &&
          other.productoId == this.productoId &&
          other.desde == this.desde &&
          other.precioMicros == this.precioMicros &&
          other.etiqueta == this.etiqueta);
}

class ProductoPreciosCompanion extends UpdateCompanion<LocalProductoPrecio> {
  final Value<String> id;
  final Value<String> productoId;
  final Value<int> desde;
  final Value<int> precioMicros;
  final Value<String?> etiqueta;
  final Value<int> rowid;
  const ProductoPreciosCompanion({
    this.id = const Value.absent(),
    this.productoId = const Value.absent(),
    this.desde = const Value.absent(),
    this.precioMicros = const Value.absent(),
    this.etiqueta = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProductoPreciosCompanion.insert({
    required String id,
    required String productoId,
    required int desde,
    required int precioMicros,
    this.etiqueta = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       productoId = Value(productoId),
       desde = Value(desde),
       precioMicros = Value(precioMicros);
  static Insertable<LocalProductoPrecio> custom({
    Expression<String>? id,
    Expression<String>? productoId,
    Expression<int>? desde,
    Expression<int>? precioMicros,
    Expression<String>? etiqueta,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (productoId != null) 'producto_id': productoId,
      if (desde != null) 'desde': desde,
      if (precioMicros != null) 'precio_micros': precioMicros,
      if (etiqueta != null) 'etiqueta': etiqueta,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProductoPreciosCompanion copyWith({
    Value<String>? id,
    Value<String>? productoId,
    Value<int>? desde,
    Value<int>? precioMicros,
    Value<String?>? etiqueta,
    Value<int>? rowid,
  }) {
    return ProductoPreciosCompanion(
      id: id ?? this.id,
      productoId: productoId ?? this.productoId,
      desde: desde ?? this.desde,
      precioMicros: precioMicros ?? this.precioMicros,
      etiqueta: etiqueta ?? this.etiqueta,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (productoId.present) {
      map['producto_id'] = Variable<String>(productoId.value);
    }
    if (desde.present) {
      map['desde'] = Variable<int>(desde.value);
    }
    if (precioMicros.present) {
      map['precio_micros'] = Variable<int>(precioMicros.value);
    }
    if (etiqueta.present) {
      map['etiqueta'] = Variable<String>(etiqueta.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProductoPreciosCompanion(')
          ..write('id: $id, ')
          ..write('productoId: $productoId, ')
          ..write('desde: $desde, ')
          ..write('precioMicros: $precioMicros, ')
          ..write('etiqueta: $etiqueta, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProductoUbicacionConfigTable extends ProductoUbicacionConfig
    with
        TableInfo<$ProductoUbicacionConfigTable, LocalProductoUbicacionConfig> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProductoUbicacionConfigTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _productoIdMeta = const VerificationMeta(
    'productoId',
  );
  @override
  late final GeneratedColumn<String> productoId = GeneratedColumn<String>(
    'producto_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ubicacionIdMeta = const VerificationMeta(
    'ubicacionId',
  );
  @override
  late final GeneratedColumn<String> ubicacionId = GeneratedColumn<String>(
    'ubicacion_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stockMinimoMeta = const VerificationMeta(
    'stockMinimo',
  );
  @override
  late final GeneratedColumn<int> stockMinimo = GeneratedColumn<int>(
    'stock_minimo',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _stockMaximoMeta = const VerificationMeta(
    'stockMaximo',
  );
  @override
  late final GeneratedColumn<int> stockMaximo = GeneratedColumn<int>(
    'stock_maximo',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _stockObjetivoMeta = const VerificationMeta(
    'stockObjetivo',
  );
  @override
  late final GeneratedColumn<int> stockObjetivo = GeneratedColumn<int>(
    'stock_objetivo',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _puntoReposicionMeta = const VerificationMeta(
    'puntoReposicion',
  );
  @override
  late final GeneratedColumn<int> puntoReposicion = GeneratedColumn<int>(
    'punto_reposicion',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    productoId,
    ubicacionId,
    stockMinimo,
    stockMaximo,
    stockObjetivo,
    puntoReposicion,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'producto_ubicacion_config';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalProductoUbicacionConfig> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('producto_id')) {
      context.handle(
        _productoIdMeta,
        productoId.isAcceptableOrUnknown(data['producto_id']!, _productoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_productoIdMeta);
    }
    if (data.containsKey('ubicacion_id')) {
      context.handle(
        _ubicacionIdMeta,
        ubicacionId.isAcceptableOrUnknown(
          data['ubicacion_id']!,
          _ubicacionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_ubicacionIdMeta);
    }
    if (data.containsKey('stock_minimo')) {
      context.handle(
        _stockMinimoMeta,
        stockMinimo.isAcceptableOrUnknown(
          data['stock_minimo']!,
          _stockMinimoMeta,
        ),
      );
    }
    if (data.containsKey('stock_maximo')) {
      context.handle(
        _stockMaximoMeta,
        stockMaximo.isAcceptableOrUnknown(
          data['stock_maximo']!,
          _stockMaximoMeta,
        ),
      );
    }
    if (data.containsKey('stock_objetivo')) {
      context.handle(
        _stockObjetivoMeta,
        stockObjetivo.isAcceptableOrUnknown(
          data['stock_objetivo']!,
          _stockObjetivoMeta,
        ),
      );
    }
    if (data.containsKey('punto_reposicion')) {
      context.handle(
        _puntoReposicionMeta,
        puntoReposicion.isAcceptableOrUnknown(
          data['punto_reposicion']!,
          _puntoReposicionMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {productoId, ubicacionId};
  @override
  LocalProductoUbicacionConfig map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalProductoUbicacionConfig(
      productoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}producto_id'],
      )!,
      ubicacionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ubicacion_id'],
      )!,
      stockMinimo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}stock_minimo'],
      ),
      stockMaximo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}stock_maximo'],
      ),
      stockObjetivo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}stock_objetivo'],
      ),
      puntoReposicion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}punto_reposicion'],
      ),
    );
  }

  @override
  $ProductoUbicacionConfigTable createAlias(String alias) {
    return $ProductoUbicacionConfigTable(attachedDatabase, alias);
  }
}

class LocalProductoUbicacionConfig extends DataClass
    implements Insertable<LocalProductoUbicacionConfig> {
  final String productoId;
  final String ubicacionId;
  final int? stockMinimo;
  final int? stockMaximo;
  final int? stockObjetivo;
  final int? puntoReposicion;
  const LocalProductoUbicacionConfig({
    required this.productoId,
    required this.ubicacionId,
    this.stockMinimo,
    this.stockMaximo,
    this.stockObjetivo,
    this.puntoReposicion,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['producto_id'] = Variable<String>(productoId);
    map['ubicacion_id'] = Variable<String>(ubicacionId);
    if (!nullToAbsent || stockMinimo != null) {
      map['stock_minimo'] = Variable<int>(stockMinimo);
    }
    if (!nullToAbsent || stockMaximo != null) {
      map['stock_maximo'] = Variable<int>(stockMaximo);
    }
    if (!nullToAbsent || stockObjetivo != null) {
      map['stock_objetivo'] = Variable<int>(stockObjetivo);
    }
    if (!nullToAbsent || puntoReposicion != null) {
      map['punto_reposicion'] = Variable<int>(puntoReposicion);
    }
    return map;
  }

  ProductoUbicacionConfigCompanion toCompanion(bool nullToAbsent) {
    return ProductoUbicacionConfigCompanion(
      productoId: Value(productoId),
      ubicacionId: Value(ubicacionId),
      stockMinimo: stockMinimo == null && nullToAbsent
          ? const Value.absent()
          : Value(stockMinimo),
      stockMaximo: stockMaximo == null && nullToAbsent
          ? const Value.absent()
          : Value(stockMaximo),
      stockObjetivo: stockObjetivo == null && nullToAbsent
          ? const Value.absent()
          : Value(stockObjetivo),
      puntoReposicion: puntoReposicion == null && nullToAbsent
          ? const Value.absent()
          : Value(puntoReposicion),
    );
  }

  factory LocalProductoUbicacionConfig.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalProductoUbicacionConfig(
      productoId: serializer.fromJson<String>(json['productoId']),
      ubicacionId: serializer.fromJson<String>(json['ubicacionId']),
      stockMinimo: serializer.fromJson<int?>(json['stockMinimo']),
      stockMaximo: serializer.fromJson<int?>(json['stockMaximo']),
      stockObjetivo: serializer.fromJson<int?>(json['stockObjetivo']),
      puntoReposicion: serializer.fromJson<int?>(json['puntoReposicion']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'productoId': serializer.toJson<String>(productoId),
      'ubicacionId': serializer.toJson<String>(ubicacionId),
      'stockMinimo': serializer.toJson<int?>(stockMinimo),
      'stockMaximo': serializer.toJson<int?>(stockMaximo),
      'stockObjetivo': serializer.toJson<int?>(stockObjetivo),
      'puntoReposicion': serializer.toJson<int?>(puntoReposicion),
    };
  }

  LocalProductoUbicacionConfig copyWith({
    String? productoId,
    String? ubicacionId,
    Value<int?> stockMinimo = const Value.absent(),
    Value<int?> stockMaximo = const Value.absent(),
    Value<int?> stockObjetivo = const Value.absent(),
    Value<int?> puntoReposicion = const Value.absent(),
  }) => LocalProductoUbicacionConfig(
    productoId: productoId ?? this.productoId,
    ubicacionId: ubicacionId ?? this.ubicacionId,
    stockMinimo: stockMinimo.present ? stockMinimo.value : this.stockMinimo,
    stockMaximo: stockMaximo.present ? stockMaximo.value : this.stockMaximo,
    stockObjetivo: stockObjetivo.present
        ? stockObjetivo.value
        : this.stockObjetivo,
    puntoReposicion: puntoReposicion.present
        ? puntoReposicion.value
        : this.puntoReposicion,
  );
  LocalProductoUbicacionConfig copyWithCompanion(
    ProductoUbicacionConfigCompanion data,
  ) {
    return LocalProductoUbicacionConfig(
      productoId: data.productoId.present
          ? data.productoId.value
          : this.productoId,
      ubicacionId: data.ubicacionId.present
          ? data.ubicacionId.value
          : this.ubicacionId,
      stockMinimo: data.stockMinimo.present
          ? data.stockMinimo.value
          : this.stockMinimo,
      stockMaximo: data.stockMaximo.present
          ? data.stockMaximo.value
          : this.stockMaximo,
      stockObjetivo: data.stockObjetivo.present
          ? data.stockObjetivo.value
          : this.stockObjetivo,
      puntoReposicion: data.puntoReposicion.present
          ? data.puntoReposicion.value
          : this.puntoReposicion,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalProductoUbicacionConfig(')
          ..write('productoId: $productoId, ')
          ..write('ubicacionId: $ubicacionId, ')
          ..write('stockMinimo: $stockMinimo, ')
          ..write('stockMaximo: $stockMaximo, ')
          ..write('stockObjetivo: $stockObjetivo, ')
          ..write('puntoReposicion: $puntoReposicion')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    productoId,
    ubicacionId,
    stockMinimo,
    stockMaximo,
    stockObjetivo,
    puntoReposicion,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalProductoUbicacionConfig &&
          other.productoId == this.productoId &&
          other.ubicacionId == this.ubicacionId &&
          other.stockMinimo == this.stockMinimo &&
          other.stockMaximo == this.stockMaximo &&
          other.stockObjetivo == this.stockObjetivo &&
          other.puntoReposicion == this.puntoReposicion);
}

class ProductoUbicacionConfigCompanion
    extends UpdateCompanion<LocalProductoUbicacionConfig> {
  final Value<String> productoId;
  final Value<String> ubicacionId;
  final Value<int?> stockMinimo;
  final Value<int?> stockMaximo;
  final Value<int?> stockObjetivo;
  final Value<int?> puntoReposicion;
  final Value<int> rowid;
  const ProductoUbicacionConfigCompanion({
    this.productoId = const Value.absent(),
    this.ubicacionId = const Value.absent(),
    this.stockMinimo = const Value.absent(),
    this.stockMaximo = const Value.absent(),
    this.stockObjetivo = const Value.absent(),
    this.puntoReposicion = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProductoUbicacionConfigCompanion.insert({
    required String productoId,
    required String ubicacionId,
    this.stockMinimo = const Value.absent(),
    this.stockMaximo = const Value.absent(),
    this.stockObjetivo = const Value.absent(),
    this.puntoReposicion = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : productoId = Value(productoId),
       ubicacionId = Value(ubicacionId);
  static Insertable<LocalProductoUbicacionConfig> custom({
    Expression<String>? productoId,
    Expression<String>? ubicacionId,
    Expression<int>? stockMinimo,
    Expression<int>? stockMaximo,
    Expression<int>? stockObjetivo,
    Expression<int>? puntoReposicion,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (productoId != null) 'producto_id': productoId,
      if (ubicacionId != null) 'ubicacion_id': ubicacionId,
      if (stockMinimo != null) 'stock_minimo': stockMinimo,
      if (stockMaximo != null) 'stock_maximo': stockMaximo,
      if (stockObjetivo != null) 'stock_objetivo': stockObjetivo,
      if (puntoReposicion != null) 'punto_reposicion': puntoReposicion,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProductoUbicacionConfigCompanion copyWith({
    Value<String>? productoId,
    Value<String>? ubicacionId,
    Value<int?>? stockMinimo,
    Value<int?>? stockMaximo,
    Value<int?>? stockObjetivo,
    Value<int?>? puntoReposicion,
    Value<int>? rowid,
  }) {
    return ProductoUbicacionConfigCompanion(
      productoId: productoId ?? this.productoId,
      ubicacionId: ubicacionId ?? this.ubicacionId,
      stockMinimo: stockMinimo ?? this.stockMinimo,
      stockMaximo: stockMaximo ?? this.stockMaximo,
      stockObjetivo: stockObjetivo ?? this.stockObjetivo,
      puntoReposicion: puntoReposicion ?? this.puntoReposicion,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (productoId.present) {
      map['producto_id'] = Variable<String>(productoId.value);
    }
    if (ubicacionId.present) {
      map['ubicacion_id'] = Variable<String>(ubicacionId.value);
    }
    if (stockMinimo.present) {
      map['stock_minimo'] = Variable<int>(stockMinimo.value);
    }
    if (stockMaximo.present) {
      map['stock_maximo'] = Variable<int>(stockMaximo.value);
    }
    if (stockObjetivo.present) {
      map['stock_objetivo'] = Variable<int>(stockObjetivo.value);
    }
    if (puntoReposicion.present) {
      map['punto_reposicion'] = Variable<int>(puntoReposicion.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProductoUbicacionConfigCompanion(')
          ..write('productoId: $productoId, ')
          ..write('ubicacionId: $ubicacionId, ')
          ..write('stockMinimo: $stockMinimo, ')
          ..write('stockMaximo: $stockMaximo, ')
          ..write('stockObjetivo: $stockObjetivo, ')
          ..write('puntoReposicion: $puntoReposicion, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProductoPosicionesTable extends ProductoPosiciones
    with TableInfo<$ProductoPosicionesTable, LocalProductoPosicion> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProductoPosicionesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _productoIdMeta = const VerificationMeta(
    'productoId',
  );
  @override
  late final GeneratedColumn<String> productoId = GeneratedColumn<String>(
    'producto_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ubicacionIdMeta = const VerificationMeta(
    'ubicacionId',
  );
  @override
  late final GeneratedColumn<String> ubicacionId = GeneratedColumn<String>(
    'ubicacion_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _posicionMeta = const VerificationMeta(
    'posicion',
  );
  @override
  late final GeneratedColumn<String> posicion = GeneratedColumn<String>(
    'posicion',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, productoId, ubicacionId, posicion];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'producto_posiciones';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalProductoPosicion> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('producto_id')) {
      context.handle(
        _productoIdMeta,
        productoId.isAcceptableOrUnknown(data['producto_id']!, _productoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_productoIdMeta);
    }
    if (data.containsKey('ubicacion_id')) {
      context.handle(
        _ubicacionIdMeta,
        ubicacionId.isAcceptableOrUnknown(
          data['ubicacion_id']!,
          _ubicacionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_ubicacionIdMeta);
    }
    if (data.containsKey('posicion')) {
      context.handle(
        _posicionMeta,
        posicion.isAcceptableOrUnknown(data['posicion']!, _posicionMeta),
      );
    } else if (isInserting) {
      context.missing(_posicionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalProductoPosicion map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalProductoPosicion(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      productoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}producto_id'],
      )!,
      ubicacionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ubicacion_id'],
      )!,
      posicion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}posicion'],
      )!,
    );
  }

  @override
  $ProductoPosicionesTable createAlias(String alias) {
    return $ProductoPosicionesTable(attachedDatabase, alias);
  }
}

class LocalProductoPosicion extends DataClass
    implements Insertable<LocalProductoPosicion> {
  final String id;
  final String productoId;
  final String ubicacionId;
  final String posicion;
  const LocalProductoPosicion({
    required this.id,
    required this.productoId,
    required this.ubicacionId,
    required this.posicion,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['producto_id'] = Variable<String>(productoId);
    map['ubicacion_id'] = Variable<String>(ubicacionId);
    map['posicion'] = Variable<String>(posicion);
    return map;
  }

  ProductoPosicionesCompanion toCompanion(bool nullToAbsent) {
    return ProductoPosicionesCompanion(
      id: Value(id),
      productoId: Value(productoId),
      ubicacionId: Value(ubicacionId),
      posicion: Value(posicion),
    );
  }

  factory LocalProductoPosicion.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalProductoPosicion(
      id: serializer.fromJson<String>(json['id']),
      productoId: serializer.fromJson<String>(json['productoId']),
      ubicacionId: serializer.fromJson<String>(json['ubicacionId']),
      posicion: serializer.fromJson<String>(json['posicion']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'productoId': serializer.toJson<String>(productoId),
      'ubicacionId': serializer.toJson<String>(ubicacionId),
      'posicion': serializer.toJson<String>(posicion),
    };
  }

  LocalProductoPosicion copyWith({
    String? id,
    String? productoId,
    String? ubicacionId,
    String? posicion,
  }) => LocalProductoPosicion(
    id: id ?? this.id,
    productoId: productoId ?? this.productoId,
    ubicacionId: ubicacionId ?? this.ubicacionId,
    posicion: posicion ?? this.posicion,
  );
  LocalProductoPosicion copyWithCompanion(ProductoPosicionesCompanion data) {
    return LocalProductoPosicion(
      id: data.id.present ? data.id.value : this.id,
      productoId: data.productoId.present
          ? data.productoId.value
          : this.productoId,
      ubicacionId: data.ubicacionId.present
          ? data.ubicacionId.value
          : this.ubicacionId,
      posicion: data.posicion.present ? data.posicion.value : this.posicion,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalProductoPosicion(')
          ..write('id: $id, ')
          ..write('productoId: $productoId, ')
          ..write('ubicacionId: $ubicacionId, ')
          ..write('posicion: $posicion')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, productoId, ubicacionId, posicion);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalProductoPosicion &&
          other.id == this.id &&
          other.productoId == this.productoId &&
          other.ubicacionId == this.ubicacionId &&
          other.posicion == this.posicion);
}

class ProductoPosicionesCompanion
    extends UpdateCompanion<LocalProductoPosicion> {
  final Value<String> id;
  final Value<String> productoId;
  final Value<String> ubicacionId;
  final Value<String> posicion;
  final Value<int> rowid;
  const ProductoPosicionesCompanion({
    this.id = const Value.absent(),
    this.productoId = const Value.absent(),
    this.ubicacionId = const Value.absent(),
    this.posicion = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProductoPosicionesCompanion.insert({
    required String id,
    required String productoId,
    required String ubicacionId,
    required String posicion,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       productoId = Value(productoId),
       ubicacionId = Value(ubicacionId),
       posicion = Value(posicion);
  static Insertable<LocalProductoPosicion> custom({
    Expression<String>? id,
    Expression<String>? productoId,
    Expression<String>? ubicacionId,
    Expression<String>? posicion,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (productoId != null) 'producto_id': productoId,
      if (ubicacionId != null) 'ubicacion_id': ubicacionId,
      if (posicion != null) 'posicion': posicion,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProductoPosicionesCompanion copyWith({
    Value<String>? id,
    Value<String>? productoId,
    Value<String>? ubicacionId,
    Value<String>? posicion,
    Value<int>? rowid,
  }) {
    return ProductoPosicionesCompanion(
      id: id ?? this.id,
      productoId: productoId ?? this.productoId,
      ubicacionId: ubicacionId ?? this.ubicacionId,
      posicion: posicion ?? this.posicion,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (productoId.present) {
      map['producto_id'] = Variable<String>(productoId.value);
    }
    if (ubicacionId.present) {
      map['ubicacion_id'] = Variable<String>(ubicacionId.value);
    }
    if (posicion.present) {
      map['posicion'] = Variable<String>(posicion.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProductoPosicionesCompanion(')
          ..write('id: $id, ')
          ..write('productoId: $productoId, ')
          ..write('ubicacionId: $ubicacionId, ')
          ..write('posicion: $posicion, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProductoCodigosTable extends ProductoCodigos
    with TableInfo<$ProductoCodigosTable, LocalProductoCodigo> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProductoCodigosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _productoIdMeta = const VerificationMeta(
    'productoId',
  );
  @override
  late final GeneratedColumn<String> productoId = GeneratedColumn<String>(
    'producto_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _codigoMeta = const VerificationMeta('codigo');
  @override
  late final GeneratedColumn<String> codigo = GeneratedColumn<String>(
    'codigo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [productoId, codigo];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'producto_codigos';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalProductoCodigo> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('producto_id')) {
      context.handle(
        _productoIdMeta,
        productoId.isAcceptableOrUnknown(data['producto_id']!, _productoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_productoIdMeta);
    }
    if (data.containsKey('codigo')) {
      context.handle(
        _codigoMeta,
        codigo.isAcceptableOrUnknown(data['codigo']!, _codigoMeta),
      );
    } else if (isInserting) {
      context.missing(_codigoMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {codigo};
  @override
  LocalProductoCodigo map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalProductoCodigo(
      productoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}producto_id'],
      )!,
      codigo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}codigo'],
      )!,
    );
  }

  @override
  $ProductoCodigosTable createAlias(String alias) {
    return $ProductoCodigosTable(attachedDatabase, alias);
  }
}

class LocalProductoCodigo extends DataClass
    implements Insertable<LocalProductoCodigo> {
  final String productoId;
  final String codigo;
  const LocalProductoCodigo({required this.productoId, required this.codigo});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['producto_id'] = Variable<String>(productoId);
    map['codigo'] = Variable<String>(codigo);
    return map;
  }

  ProductoCodigosCompanion toCompanion(bool nullToAbsent) {
    return ProductoCodigosCompanion(
      productoId: Value(productoId),
      codigo: Value(codigo),
    );
  }

  factory LocalProductoCodigo.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalProductoCodigo(
      productoId: serializer.fromJson<String>(json['productoId']),
      codigo: serializer.fromJson<String>(json['codigo']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'productoId': serializer.toJson<String>(productoId),
      'codigo': serializer.toJson<String>(codigo),
    };
  }

  LocalProductoCodigo copyWith({String? productoId, String? codigo}) =>
      LocalProductoCodigo(
        productoId: productoId ?? this.productoId,
        codigo: codigo ?? this.codigo,
      );
  LocalProductoCodigo copyWithCompanion(ProductoCodigosCompanion data) {
    return LocalProductoCodigo(
      productoId: data.productoId.present
          ? data.productoId.value
          : this.productoId,
      codigo: data.codigo.present ? data.codigo.value : this.codigo,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalProductoCodigo(')
          ..write('productoId: $productoId, ')
          ..write('codigo: $codigo')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(productoId, codigo);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalProductoCodigo &&
          other.productoId == this.productoId &&
          other.codigo == this.codigo);
}

class ProductoCodigosCompanion extends UpdateCompanion<LocalProductoCodigo> {
  final Value<String> productoId;
  final Value<String> codigo;
  final Value<int> rowid;
  const ProductoCodigosCompanion({
    this.productoId = const Value.absent(),
    this.codigo = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProductoCodigosCompanion.insert({
    required String productoId,
    required String codigo,
    this.rowid = const Value.absent(),
  }) : productoId = Value(productoId),
       codigo = Value(codigo);
  static Insertable<LocalProductoCodigo> custom({
    Expression<String>? productoId,
    Expression<String>? codigo,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (productoId != null) 'producto_id': productoId,
      if (codigo != null) 'codigo': codigo,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProductoCodigosCompanion copyWith({
    Value<String>? productoId,
    Value<String>? codigo,
    Value<int>? rowid,
  }) {
    return ProductoCodigosCompanion(
      productoId: productoId ?? this.productoId,
      codigo: codigo ?? this.codigo,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (productoId.present) {
      map['producto_id'] = Variable<String>(productoId.value);
    }
    if (codigo.present) {
      map['codigo'] = Variable<String>(codigo.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProductoCodigosCompanion(')
          ..write('productoId: $productoId, ')
          ..write('codigo: $codigo, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StockTable extends Stock with TableInfo<$StockTable, LocalStock> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StockTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _productoIdMeta = const VerificationMeta(
    'productoId',
  );
  @override
  late final GeneratedColumn<String> productoId = GeneratedColumn<String>(
    'producto_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ubicacionIdMeta = const VerificationMeta(
    'ubicacionId',
  );
  @override
  late final GeneratedColumn<String> ubicacionId = GeneratedColumn<String>(
    'ubicacion_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cantidadMeta = const VerificationMeta(
    'cantidad',
  );
  @override
  late final GeneratedColumn<int> cantidad = GeneratedColumn<int>(
    'cantidad',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [productoId, ubicacionId, cantidad];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stock';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalStock> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('producto_id')) {
      context.handle(
        _productoIdMeta,
        productoId.isAcceptableOrUnknown(data['producto_id']!, _productoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_productoIdMeta);
    }
    if (data.containsKey('ubicacion_id')) {
      context.handle(
        _ubicacionIdMeta,
        ubicacionId.isAcceptableOrUnknown(
          data['ubicacion_id']!,
          _ubicacionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_ubicacionIdMeta);
    }
    if (data.containsKey('cantidad')) {
      context.handle(
        _cantidadMeta,
        cantidad.isAcceptableOrUnknown(data['cantidad']!, _cantidadMeta),
      );
    } else if (isInserting) {
      context.missing(_cantidadMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {productoId, ubicacionId};
  @override
  LocalStock map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalStock(
      productoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}producto_id'],
      )!,
      ubicacionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ubicacion_id'],
      )!,
      cantidad: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cantidad'],
      )!,
    );
  }

  @override
  $StockTable createAlias(String alias) {
    return $StockTable(attachedDatabase, alias);
  }
}

class LocalStock extends DataClass implements Insertable<LocalStock> {
  final String productoId;
  final String ubicacionId;
  final int cantidad;
  const LocalStock({
    required this.productoId,
    required this.ubicacionId,
    required this.cantidad,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['producto_id'] = Variable<String>(productoId);
    map['ubicacion_id'] = Variable<String>(ubicacionId);
    map['cantidad'] = Variable<int>(cantidad);
    return map;
  }

  StockCompanion toCompanion(bool nullToAbsent) {
    return StockCompanion(
      productoId: Value(productoId),
      ubicacionId: Value(ubicacionId),
      cantidad: Value(cantidad),
    );
  }

  factory LocalStock.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalStock(
      productoId: serializer.fromJson<String>(json['productoId']),
      ubicacionId: serializer.fromJson<String>(json['ubicacionId']),
      cantidad: serializer.fromJson<int>(json['cantidad']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'productoId': serializer.toJson<String>(productoId),
      'ubicacionId': serializer.toJson<String>(ubicacionId),
      'cantidad': serializer.toJson<int>(cantidad),
    };
  }

  LocalStock copyWith({
    String? productoId,
    String? ubicacionId,
    int? cantidad,
  }) => LocalStock(
    productoId: productoId ?? this.productoId,
    ubicacionId: ubicacionId ?? this.ubicacionId,
    cantidad: cantidad ?? this.cantidad,
  );
  LocalStock copyWithCompanion(StockCompanion data) {
    return LocalStock(
      productoId: data.productoId.present
          ? data.productoId.value
          : this.productoId,
      ubicacionId: data.ubicacionId.present
          ? data.ubicacionId.value
          : this.ubicacionId,
      cantidad: data.cantidad.present ? data.cantidad.value : this.cantidad,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalStock(')
          ..write('productoId: $productoId, ')
          ..write('ubicacionId: $ubicacionId, ')
          ..write('cantidad: $cantidad')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(productoId, ubicacionId, cantidad);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalStock &&
          other.productoId == this.productoId &&
          other.ubicacionId == this.ubicacionId &&
          other.cantidad == this.cantidad);
}

class StockCompanion extends UpdateCompanion<LocalStock> {
  final Value<String> productoId;
  final Value<String> ubicacionId;
  final Value<int> cantidad;
  final Value<int> rowid;
  const StockCompanion({
    this.productoId = const Value.absent(),
    this.ubicacionId = const Value.absent(),
    this.cantidad = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StockCompanion.insert({
    required String productoId,
    required String ubicacionId,
    required int cantidad,
    this.rowid = const Value.absent(),
  }) : productoId = Value(productoId),
       ubicacionId = Value(ubicacionId),
       cantidad = Value(cantidad);
  static Insertable<LocalStock> custom({
    Expression<String>? productoId,
    Expression<String>? ubicacionId,
    Expression<int>? cantidad,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (productoId != null) 'producto_id': productoId,
      if (ubicacionId != null) 'ubicacion_id': ubicacionId,
      if (cantidad != null) 'cantidad': cantidad,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StockCompanion copyWith({
    Value<String>? productoId,
    Value<String>? ubicacionId,
    Value<int>? cantidad,
    Value<int>? rowid,
  }) {
    return StockCompanion(
      productoId: productoId ?? this.productoId,
      ubicacionId: ubicacionId ?? this.ubicacionId,
      cantidad: cantidad ?? this.cantidad,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (productoId.present) {
      map['producto_id'] = Variable<String>(productoId.value);
    }
    if (ubicacionId.present) {
      map['ubicacion_id'] = Variable<String>(ubicacionId.value);
    }
    if (cantidad.present) {
      map['cantidad'] = Variable<int>(cantidad.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StockCompanion(')
          ..write('productoId: $productoId, ')
          ..write('ubicacionId: $ubicacionId, ')
          ..write('cantidad: $cantidad, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CatalogSyncInfoTable extends CatalogSyncInfo
    with TableInfo<$CatalogSyncInfoTable, CatalogSyncInfoRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CatalogSyncInfoTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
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
  List<GeneratedColumn> get $columns => [userId, syncedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'catalog_sync_info';
  @override
  VerificationContext validateIntegrity(
    Insertable<CatalogSyncInfoRow> instance, {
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
  CatalogSyncInfoRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CatalogSyncInfoRow(
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      syncedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}synced_at'],
      )!,
    );
  }

  @override
  $CatalogSyncInfoTable createAlias(String alias) {
    return $CatalogSyncInfoTable(attachedDatabase, alias);
  }
}

class CatalogSyncInfoRow extends DataClass
    implements Insertable<CatalogSyncInfoRow> {
  final String userId;
  final DateTime syncedAt;
  const CatalogSyncInfoRow({required this.userId, required this.syncedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['user_id'] = Variable<String>(userId);
    map['synced_at'] = Variable<DateTime>(syncedAt);
    return map;
  }

  CatalogSyncInfoCompanion toCompanion(bool nullToAbsent) {
    return CatalogSyncInfoCompanion(
      userId: Value(userId),
      syncedAt: Value(syncedAt),
    );
  }

  factory CatalogSyncInfoRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CatalogSyncInfoRow(
      userId: serializer.fromJson<String>(json['userId']),
      syncedAt: serializer.fromJson<DateTime>(json['syncedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'userId': serializer.toJson<String>(userId),
      'syncedAt': serializer.toJson<DateTime>(syncedAt),
    };
  }

  CatalogSyncInfoRow copyWith({String? userId, DateTime? syncedAt}) =>
      CatalogSyncInfoRow(
        userId: userId ?? this.userId,
        syncedAt: syncedAt ?? this.syncedAt,
      );
  CatalogSyncInfoRow copyWithCompanion(CatalogSyncInfoCompanion data) {
    return CatalogSyncInfoRow(
      userId: data.userId.present ? data.userId.value : this.userId,
      syncedAt: data.syncedAt.present ? data.syncedAt.value : this.syncedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CatalogSyncInfoRow(')
          ..write('userId: $userId, ')
          ..write('syncedAt: $syncedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(userId, syncedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CatalogSyncInfoRow &&
          other.userId == this.userId &&
          other.syncedAt == this.syncedAt);
}

class CatalogSyncInfoCompanion extends UpdateCompanion<CatalogSyncInfoRow> {
  final Value<String> userId;
  final Value<DateTime> syncedAt;
  final Value<int> rowid;
  const CatalogSyncInfoCompanion({
    this.userId = const Value.absent(),
    this.syncedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CatalogSyncInfoCompanion.insert({
    required String userId,
    required DateTime syncedAt,
    this.rowid = const Value.absent(),
  }) : userId = Value(userId),
       syncedAt = Value(syncedAt);
  static Insertable<CatalogSyncInfoRow> custom({
    Expression<String>? userId,
    Expression<DateTime>? syncedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (userId != null) 'user_id': userId,
      if (syncedAt != null) 'synced_at': syncedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CatalogSyncInfoCompanion copyWith({
    Value<String>? userId,
    Value<DateTime>? syncedAt,
    Value<int>? rowid,
  }) {
    return CatalogSyncInfoCompanion(
      userId: userId ?? this.userId,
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
    return (StringBuffer('CatalogSyncInfoCompanion(')
          ..write('userId: $userId, ')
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
  late final $UbicacionesTable ubicaciones = $UbicacionesTable(this);
  late final $CategoriasTable categorias = $CategoriasTable(this);
  late final $ProductosTable productos = $ProductosTable(this);
  late final $ProductoPreciosTable productoPrecios = $ProductoPreciosTable(
    this,
  );
  late final $ProductoUbicacionConfigTable productoUbicacionConfig =
      $ProductoUbicacionConfigTable(this);
  late final $ProductoPosicionesTable productoPosiciones =
      $ProductoPosicionesTable(this);
  late final $ProductoCodigosTable productoCodigos = $ProductoCodigosTable(
    this,
  );
  late final $StockTable stock = $StockTable(this);
  late final $CatalogSyncInfoTable catalogSyncInfo = $CatalogSyncInfoTable(
    this,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    cachedMemberships,
    ubicaciones,
    categorias,
    productos,
    productoPrecios,
    productoUbicacionConfig,
    productoPosiciones,
    productoCodigos,
    stock,
    catalogSyncInfo,
  ];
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
typedef $$UbicacionesTableCreateCompanionBuilder =
    UbicacionesCompanion Function({
      required String id,
      required String nombre,
      required String tipo,
      required bool activa,
      Value<int> rowid,
    });
typedef $$UbicacionesTableUpdateCompanionBuilder =
    UbicacionesCompanion Function({
      Value<String> id,
      Value<String> nombre,
      Value<String> tipo,
      Value<bool> activa,
      Value<int> rowid,
    });

class $$UbicacionesTableFilterComposer
    extends Composer<_$AppDatabase, $UbicacionesTable> {
  $$UbicacionesTableFilterComposer({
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

  ColumnFilters<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get activa => $composableBuilder(
    column: $table.activa,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UbicacionesTableOrderingComposer
    extends Composer<_$AppDatabase, $UbicacionesTable> {
  $$UbicacionesTableOrderingComposer({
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

  ColumnOrderings<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get activa => $composableBuilder(
    column: $table.activa,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UbicacionesTableAnnotationComposer
    extends Composer<_$AppDatabase, $UbicacionesTable> {
  $$UbicacionesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => column);

  GeneratedColumn<String> get tipo =>
      $composableBuilder(column: $table.tipo, builder: (column) => column);

  GeneratedColumn<bool> get activa =>
      $composableBuilder(column: $table.activa, builder: (column) => column);
}

class $$UbicacionesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UbicacionesTable,
          LocalUbicacion,
          $$UbicacionesTableFilterComposer,
          $$UbicacionesTableOrderingComposer,
          $$UbicacionesTableAnnotationComposer,
          $$UbicacionesTableCreateCompanionBuilder,
          $$UbicacionesTableUpdateCompanionBuilder,
          (
            LocalUbicacion,
            BaseReferences<_$AppDatabase, $UbicacionesTable, LocalUbicacion>,
          ),
          LocalUbicacion,
          PrefetchHooks Function()
        > {
  $$UbicacionesTableTableManager(_$AppDatabase db, $UbicacionesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UbicacionesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UbicacionesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UbicacionesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> nombre = const Value.absent(),
                Value<String> tipo = const Value.absent(),
                Value<bool> activa = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UbicacionesCompanion(
                id: id,
                nombre: nombre,
                tipo: tipo,
                activa: activa,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String nombre,
                required String tipo,
                required bool activa,
                Value<int> rowid = const Value.absent(),
              }) => UbicacionesCompanion.insert(
                id: id,
                nombre: nombre,
                tipo: tipo,
                activa: activa,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UbicacionesTable, LocalUbicacion>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $UbicacionesTable,
                    LocalUbicacion
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UbicacionesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UbicacionesTable,
      LocalUbicacion,
      $$UbicacionesTableFilterComposer,
      $$UbicacionesTableOrderingComposer,
      $$UbicacionesTableAnnotationComposer,
      $$UbicacionesTableCreateCompanionBuilder,
      $$UbicacionesTableUpdateCompanionBuilder,
      (
        LocalUbicacion,
        BaseReferences<_$AppDatabase, $UbicacionesTable, LocalUbicacion>,
      ),
      LocalUbicacion,
      PrefetchHooks Function()
    >;
typedef $$CategoriasTableCreateCompanionBuilder = CategoriasCompanion Function({
  required String id,
  Value<String?> categoriaPadreId,
  required String nombre,
  required bool activa,
  Value<int> rowid,
});
typedef $$CategoriasTableUpdateCompanionBuilder = CategoriasCompanion Function({
  Value<String> id,
  Value<String?> categoriaPadreId,
  Value<String> nombre,
  Value<bool> activa,
  Value<int> rowid,
});

class $$CategoriasTableFilterComposer
    extends Composer<_$AppDatabase, $CategoriasTable> {
  $$CategoriasTableFilterComposer({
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

  ColumnFilters<String> get categoriaPadreId => $composableBuilder(
    column: $table.categoriaPadreId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get activa => $composableBuilder(
    column: $table.activa,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CategoriasTableOrderingComposer
    extends Composer<_$AppDatabase, $CategoriasTable> {
  $$CategoriasTableOrderingComposer({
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

  ColumnOrderings<String> get categoriaPadreId => $composableBuilder(
    column: $table.categoriaPadreId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get activa => $composableBuilder(
    column: $table.activa,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CategoriasTableAnnotationComposer
    extends Composer<_$AppDatabase, $CategoriasTable> {
  $$CategoriasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get categoriaPadreId => $composableBuilder(
    column: $table.categoriaPadreId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => column);

  GeneratedColumn<bool> get activa =>
      $composableBuilder(column: $table.activa, builder: (column) => column);
}

class $$CategoriasTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CategoriasTable,
          LocalCategoria,
          $$CategoriasTableFilterComposer,
          $$CategoriasTableOrderingComposer,
          $$CategoriasTableAnnotationComposer,
          $$CategoriasTableCreateCompanionBuilder,
          $$CategoriasTableUpdateCompanionBuilder,
          (
            LocalCategoria,
            BaseReferences<_$AppDatabase, $CategoriasTable, LocalCategoria>,
          ),
          LocalCategoria,
          PrefetchHooks Function()
        > {
  $$CategoriasTableTableManager(_$AppDatabase db, $CategoriasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CategoriasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CategoriasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CategoriasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> categoriaPadreId = const Value.absent(),
                Value<String> nombre = const Value.absent(),
                Value<bool> activa = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoriasCompanion(
                id: id,
                categoriaPadreId: categoriaPadreId,
                nombre: nombre,
                activa: activa,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> categoriaPadreId = const Value.absent(),
                required String nombre,
                required bool activa,
                Value<int> rowid = const Value.absent(),
              }) => CategoriasCompanion.insert(
                id: id,
                categoriaPadreId: categoriaPadreId,
                nombre: nombre,
                activa: activa,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CategoriasTable, LocalCategoria>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $CategoriasTable,
                    LocalCategoria
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CategoriasTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CategoriasTable,
      LocalCategoria,
      $$CategoriasTableFilterComposer,
      $$CategoriasTableOrderingComposer,
      $$CategoriasTableAnnotationComposer,
      $$CategoriasTableCreateCompanionBuilder,
      $$CategoriasTableUpdateCompanionBuilder,
      (
        LocalCategoria,
        BaseReferences<_$AppDatabase, $CategoriasTable, LocalCategoria>,
      ),
      LocalCategoria,
      PrefetchHooks Function()
    >;
typedef $$ProductosTableCreateCompanionBuilder = ProductosCompanion Function({
  required String id,
  required String nombre,
  Value<String?> sku,
  Value<String?> codigoBarras,
  Value<String?> categoriaId,
  Value<String?> subcategoriaId,
  Value<String?> unidadMedida,
  Value<String?> marca,
  required int stockMinimo,
  Value<String?> fotoRuta,
  required bool activo,
  Value<String?> busqueda,
  Value<int> rowid,
});
typedef $$ProductosTableUpdateCompanionBuilder = ProductosCompanion Function({
  Value<String> id,
  Value<String> nombre,
  Value<String?> sku,
  Value<String?> codigoBarras,
  Value<String?> categoriaId,
  Value<String?> subcategoriaId,
  Value<String?> unidadMedida,
  Value<String?> marca,
  Value<int> stockMinimo,
  Value<String?> fotoRuta,
  Value<bool> activo,
  Value<String?> busqueda,
  Value<int> rowid,
});

class $$ProductosTableFilterComposer
    extends Composer<_$AppDatabase, $ProductosTable> {
  $$ProductosTableFilterComposer({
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

  ColumnFilters<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sku => $composableBuilder(
    column: $table.sku,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get codigoBarras => $composableBuilder(
    column: $table.codigoBarras,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoriaId => $composableBuilder(
    column: $table.categoriaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get subcategoriaId => $composableBuilder(
    column: $table.subcategoriaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unidadMedida => $composableBuilder(
    column: $table.unidadMedida,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get marca => $composableBuilder(
    column: $table.marca,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get stockMinimo => $composableBuilder(
    column: $table.stockMinimo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fotoRuta => $composableBuilder(
    column: $table.fotoRuta,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get activo => $composableBuilder(
    column: $table.activo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get busqueda => $composableBuilder(
    column: $table.busqueda,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProductosTableOrderingComposer
    extends Composer<_$AppDatabase, $ProductosTable> {
  $$ProductosTableOrderingComposer({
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

  ColumnOrderings<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sku => $composableBuilder(
    column: $table.sku,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get codigoBarras => $composableBuilder(
    column: $table.codigoBarras,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoriaId => $composableBuilder(
    column: $table.categoriaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get subcategoriaId => $composableBuilder(
    column: $table.subcategoriaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unidadMedida => $composableBuilder(
    column: $table.unidadMedida,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get marca => $composableBuilder(
    column: $table.marca,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get stockMinimo => $composableBuilder(
    column: $table.stockMinimo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fotoRuta => $composableBuilder(
    column: $table.fotoRuta,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get activo => $composableBuilder(
    column: $table.activo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get busqueda => $composableBuilder(
    column: $table.busqueda,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProductosTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProductosTable> {
  $$ProductosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => column);

  GeneratedColumn<String> get sku =>
      $composableBuilder(column: $table.sku, builder: (column) => column);

  GeneratedColumn<String> get codigoBarras => $composableBuilder(
    column: $table.codigoBarras,
    builder: (column) => column,
  );

  GeneratedColumn<String> get categoriaId => $composableBuilder(
    column: $table.categoriaId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get subcategoriaId => $composableBuilder(
    column: $table.subcategoriaId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get unidadMedida => $composableBuilder(
    column: $table.unidadMedida,
    builder: (column) => column,
  );

  GeneratedColumn<String> get marca =>
      $composableBuilder(column: $table.marca, builder: (column) => column);

  GeneratedColumn<int> get stockMinimo => $composableBuilder(
    column: $table.stockMinimo,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fotoRuta =>
      $composableBuilder(column: $table.fotoRuta, builder: (column) => column);

  GeneratedColumn<bool> get activo =>
      $composableBuilder(column: $table.activo, builder: (column) => column);

  GeneratedColumn<String> get busqueda =>
      $composableBuilder(column: $table.busqueda, builder: (column) => column);
}

class $$ProductosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProductosTable,
          LocalProducto,
          $$ProductosTableFilterComposer,
          $$ProductosTableOrderingComposer,
          $$ProductosTableAnnotationComposer,
          $$ProductosTableCreateCompanionBuilder,
          $$ProductosTableUpdateCompanionBuilder,
          (
            LocalProducto,
            BaseReferences<_$AppDatabase, $ProductosTable, LocalProducto>,
          ),
          LocalProducto,
          PrefetchHooks Function()
        > {
  $$ProductosTableTableManager(_$AppDatabase db, $ProductosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProductosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProductosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProductosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> nombre = const Value.absent(),
                Value<String?> sku = const Value.absent(),
                Value<String?> codigoBarras = const Value.absent(),
                Value<String?> categoriaId = const Value.absent(),
                Value<String?> subcategoriaId = const Value.absent(),
                Value<String?> unidadMedida = const Value.absent(),
                Value<String?> marca = const Value.absent(),
                Value<int> stockMinimo = const Value.absent(),
                Value<String?> fotoRuta = const Value.absent(),
                Value<bool> activo = const Value.absent(),
                Value<String?> busqueda = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProductosCompanion(
                id: id,
                nombre: nombre,
                sku: sku,
                codigoBarras: codigoBarras,
                categoriaId: categoriaId,
                subcategoriaId: subcategoriaId,
                unidadMedida: unidadMedida,
                marca: marca,
                stockMinimo: stockMinimo,
                fotoRuta: fotoRuta,
                activo: activo,
                busqueda: busqueda,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String nombre,
                Value<String?> sku = const Value.absent(),
                Value<String?> codigoBarras = const Value.absent(),
                Value<String?> categoriaId = const Value.absent(),
                Value<String?> subcategoriaId = const Value.absent(),
                Value<String?> unidadMedida = const Value.absent(),
                Value<String?> marca = const Value.absent(),
                required int stockMinimo,
                Value<String?> fotoRuta = const Value.absent(),
                required bool activo,
                Value<String?> busqueda = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProductosCompanion.insert(
                id: id,
                nombre: nombre,
                sku: sku,
                codigoBarras: codigoBarras,
                categoriaId: categoriaId,
                subcategoriaId: subcategoriaId,
                unidadMedida: unidadMedida,
                marca: marca,
                stockMinimo: stockMinimo,
                fotoRuta: fotoRuta,
                activo: activo,
                busqueda: busqueda,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProductosTable, LocalProducto>(table),
                  BaseReferences<_$AppDatabase, $ProductosTable, LocalProducto>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ProductosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProductosTable,
      LocalProducto,
      $$ProductosTableFilterComposer,
      $$ProductosTableOrderingComposer,
      $$ProductosTableAnnotationComposer,
      $$ProductosTableCreateCompanionBuilder,
      $$ProductosTableUpdateCompanionBuilder,
      (
        LocalProducto,
        BaseReferences<_$AppDatabase, $ProductosTable, LocalProducto>,
      ),
      LocalProducto,
      PrefetchHooks Function()
    >;
typedef $$ProductoPreciosTableCreateCompanionBuilder =
    ProductoPreciosCompanion Function({
      required String id,
      required String productoId,
      required int desde,
      required int precioMicros,
      Value<String?> etiqueta,
      Value<int> rowid,
    });
typedef $$ProductoPreciosTableUpdateCompanionBuilder =
    ProductoPreciosCompanion Function({
      Value<String> id,
      Value<String> productoId,
      Value<int> desde,
      Value<int> precioMicros,
      Value<String?> etiqueta,
      Value<int> rowid,
    });

class $$ProductoPreciosTableFilterComposer
    extends Composer<_$AppDatabase, $ProductoPreciosTable> {
  $$ProductoPreciosTableFilterComposer({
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

  ColumnFilters<String> get productoId => $composableBuilder(
    column: $table.productoId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get desde => $composableBuilder(
    column: $table.desde,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get precioMicros => $composableBuilder(
    column: $table.precioMicros,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get etiqueta => $composableBuilder(
    column: $table.etiqueta,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProductoPreciosTableOrderingComposer
    extends Composer<_$AppDatabase, $ProductoPreciosTable> {
  $$ProductoPreciosTableOrderingComposer({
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

  ColumnOrderings<String> get productoId => $composableBuilder(
    column: $table.productoId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get desde => $composableBuilder(
    column: $table.desde,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get precioMicros => $composableBuilder(
    column: $table.precioMicros,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get etiqueta => $composableBuilder(
    column: $table.etiqueta,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProductoPreciosTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProductoPreciosTable> {
  $$ProductoPreciosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get productoId => $composableBuilder(
    column: $table.productoId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get desde =>
      $composableBuilder(column: $table.desde, builder: (column) => column);

  GeneratedColumn<int> get precioMicros => $composableBuilder(
    column: $table.precioMicros,
    builder: (column) => column,
  );

  GeneratedColumn<String> get etiqueta =>
      $composableBuilder(column: $table.etiqueta, builder: (column) => column);
}

class $$ProductoPreciosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProductoPreciosTable,
          LocalProductoPrecio,
          $$ProductoPreciosTableFilterComposer,
          $$ProductoPreciosTableOrderingComposer,
          $$ProductoPreciosTableAnnotationComposer,
          $$ProductoPreciosTableCreateCompanionBuilder,
          $$ProductoPreciosTableUpdateCompanionBuilder,
          (
            LocalProductoPrecio,
            BaseReferences<
              _$AppDatabase,
              $ProductoPreciosTable,
              LocalProductoPrecio
            >,
          ),
          LocalProductoPrecio,
          PrefetchHooks Function()
        > {
  $$ProductoPreciosTableTableManager(
    _$AppDatabase db,
    $ProductoPreciosTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProductoPreciosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProductoPreciosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProductoPreciosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> productoId = const Value.absent(),
                Value<int> desde = const Value.absent(),
                Value<int> precioMicros = const Value.absent(),
                Value<String?> etiqueta = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProductoPreciosCompanion(
                id: id,
                productoId: productoId,
                desde: desde,
                precioMicros: precioMicros,
                etiqueta: etiqueta,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String productoId,
                required int desde,
                required int precioMicros,
                Value<String?> etiqueta = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProductoPreciosCompanion.insert(
                id: id,
                productoId: productoId,
                desde: desde,
                precioMicros: precioMicros,
                etiqueta: etiqueta,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProductoPreciosTable, LocalProductoPrecio>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $ProductoPreciosTable,
                    LocalProductoPrecio
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ProductoPreciosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProductoPreciosTable,
      LocalProductoPrecio,
      $$ProductoPreciosTableFilterComposer,
      $$ProductoPreciosTableOrderingComposer,
      $$ProductoPreciosTableAnnotationComposer,
      $$ProductoPreciosTableCreateCompanionBuilder,
      $$ProductoPreciosTableUpdateCompanionBuilder,
      (
        LocalProductoPrecio,
        BaseReferences<
          _$AppDatabase,
          $ProductoPreciosTable,
          LocalProductoPrecio
        >,
      ),
      LocalProductoPrecio,
      PrefetchHooks Function()
    >;
typedef $$ProductoUbicacionConfigTableCreateCompanionBuilder =
    ProductoUbicacionConfigCompanion Function({
      required String productoId,
      required String ubicacionId,
      Value<int?> stockMinimo,
      Value<int?> stockMaximo,
      Value<int?> stockObjetivo,
      Value<int?> puntoReposicion,
      Value<int> rowid,
    });
typedef $$ProductoUbicacionConfigTableUpdateCompanionBuilder =
    ProductoUbicacionConfigCompanion Function({
      Value<String> productoId,
      Value<String> ubicacionId,
      Value<int?> stockMinimo,
      Value<int?> stockMaximo,
      Value<int?> stockObjetivo,
      Value<int?> puntoReposicion,
      Value<int> rowid,
    });

class $$ProductoUbicacionConfigTableFilterComposer
    extends Composer<_$AppDatabase, $ProductoUbicacionConfigTable> {
  $$ProductoUbicacionConfigTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get productoId => $composableBuilder(
    column: $table.productoId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ubicacionId => $composableBuilder(
    column: $table.ubicacionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get stockMinimo => $composableBuilder(
    column: $table.stockMinimo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get stockMaximo => $composableBuilder(
    column: $table.stockMaximo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get stockObjetivo => $composableBuilder(
    column: $table.stockObjetivo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get puntoReposicion => $composableBuilder(
    column: $table.puntoReposicion,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProductoUbicacionConfigTableOrderingComposer
    extends Composer<_$AppDatabase, $ProductoUbicacionConfigTable> {
  $$ProductoUbicacionConfigTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get productoId => $composableBuilder(
    column: $table.productoId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ubicacionId => $composableBuilder(
    column: $table.ubicacionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get stockMinimo => $composableBuilder(
    column: $table.stockMinimo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get stockMaximo => $composableBuilder(
    column: $table.stockMaximo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get stockObjetivo => $composableBuilder(
    column: $table.stockObjetivo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get puntoReposicion => $composableBuilder(
    column: $table.puntoReposicion,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProductoUbicacionConfigTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProductoUbicacionConfigTable> {
  $$ProductoUbicacionConfigTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get productoId => $composableBuilder(
    column: $table.productoId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ubicacionId => $composableBuilder(
    column: $table.ubicacionId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get stockMinimo => $composableBuilder(
    column: $table.stockMinimo,
    builder: (column) => column,
  );

  GeneratedColumn<int> get stockMaximo => $composableBuilder(
    column: $table.stockMaximo,
    builder: (column) => column,
  );

  GeneratedColumn<int> get stockObjetivo => $composableBuilder(
    column: $table.stockObjetivo,
    builder: (column) => column,
  );

  GeneratedColumn<int> get puntoReposicion => $composableBuilder(
    column: $table.puntoReposicion,
    builder: (column) => column,
  );
}

class $$ProductoUbicacionConfigTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProductoUbicacionConfigTable,
          LocalProductoUbicacionConfig,
          $$ProductoUbicacionConfigTableFilterComposer,
          $$ProductoUbicacionConfigTableOrderingComposer,
          $$ProductoUbicacionConfigTableAnnotationComposer,
          $$ProductoUbicacionConfigTableCreateCompanionBuilder,
          $$ProductoUbicacionConfigTableUpdateCompanionBuilder,
          (
            LocalProductoUbicacionConfig,
            BaseReferences<
              _$AppDatabase,
              $ProductoUbicacionConfigTable,
              LocalProductoUbicacionConfig
            >,
          ),
          LocalProductoUbicacionConfig,
          PrefetchHooks Function()
        > {
  $$ProductoUbicacionConfigTableTableManager(
    _$AppDatabase db,
    $ProductoUbicacionConfigTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProductoUbicacionConfigTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$ProductoUbicacionConfigTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ProductoUbicacionConfigTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> productoId = const Value.absent(),
                Value<String> ubicacionId = const Value.absent(),
                Value<int?> stockMinimo = const Value.absent(),
                Value<int?> stockMaximo = const Value.absent(),
                Value<int?> stockObjetivo = const Value.absent(),
                Value<int?> puntoReposicion = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProductoUbicacionConfigCompanion(
                productoId: productoId,
                ubicacionId: ubicacionId,
                stockMinimo: stockMinimo,
                stockMaximo: stockMaximo,
                stockObjetivo: stockObjetivo,
                puntoReposicion: puntoReposicion,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String productoId,
                required String ubicacionId,
                Value<int?> stockMinimo = const Value.absent(),
                Value<int?> stockMaximo = const Value.absent(),
                Value<int?> stockObjetivo = const Value.absent(),
                Value<int?> puntoReposicion = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProductoUbicacionConfigCompanion.insert(
                productoId: productoId,
                ubicacionId: ubicacionId,
                stockMinimo: stockMinimo,
                stockMaximo: stockMaximo,
                stockObjetivo: stockObjetivo,
                puntoReposicion: puntoReposicion,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $ProductoUbicacionConfigTable,
                    LocalProductoUbicacionConfig
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ProductoUbicacionConfigTable,
                    LocalProductoUbicacionConfig
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ProductoUbicacionConfigTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProductoUbicacionConfigTable,
      LocalProductoUbicacionConfig,
      $$ProductoUbicacionConfigTableFilterComposer,
      $$ProductoUbicacionConfigTableOrderingComposer,
      $$ProductoUbicacionConfigTableAnnotationComposer,
      $$ProductoUbicacionConfigTableCreateCompanionBuilder,
      $$ProductoUbicacionConfigTableUpdateCompanionBuilder,
      (
        LocalProductoUbicacionConfig,
        BaseReferences<
          _$AppDatabase,
          $ProductoUbicacionConfigTable,
          LocalProductoUbicacionConfig
        >,
      ),
      LocalProductoUbicacionConfig,
      PrefetchHooks Function()
    >;
typedef $$ProductoPosicionesTableCreateCompanionBuilder =
    ProductoPosicionesCompanion Function({
      required String id,
      required String productoId,
      required String ubicacionId,
      required String posicion,
      Value<int> rowid,
    });
typedef $$ProductoPosicionesTableUpdateCompanionBuilder =
    ProductoPosicionesCompanion Function({
      Value<String> id,
      Value<String> productoId,
      Value<String> ubicacionId,
      Value<String> posicion,
      Value<int> rowid,
    });

class $$ProductoPosicionesTableFilterComposer
    extends Composer<_$AppDatabase, $ProductoPosicionesTable> {
  $$ProductoPosicionesTableFilterComposer({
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

  ColumnFilters<String> get productoId => $composableBuilder(
    column: $table.productoId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ubicacionId => $composableBuilder(
    column: $table.ubicacionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get posicion => $composableBuilder(
    column: $table.posicion,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProductoPosicionesTableOrderingComposer
    extends Composer<_$AppDatabase, $ProductoPosicionesTable> {
  $$ProductoPosicionesTableOrderingComposer({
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

  ColumnOrderings<String> get productoId => $composableBuilder(
    column: $table.productoId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ubicacionId => $composableBuilder(
    column: $table.ubicacionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get posicion => $composableBuilder(
    column: $table.posicion,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProductoPosicionesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProductoPosicionesTable> {
  $$ProductoPosicionesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get productoId => $composableBuilder(
    column: $table.productoId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ubicacionId => $composableBuilder(
    column: $table.ubicacionId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get posicion =>
      $composableBuilder(column: $table.posicion, builder: (column) => column);
}

class $$ProductoPosicionesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProductoPosicionesTable,
          LocalProductoPosicion,
          $$ProductoPosicionesTableFilterComposer,
          $$ProductoPosicionesTableOrderingComposer,
          $$ProductoPosicionesTableAnnotationComposer,
          $$ProductoPosicionesTableCreateCompanionBuilder,
          $$ProductoPosicionesTableUpdateCompanionBuilder,
          (
            LocalProductoPosicion,
            BaseReferences<
              _$AppDatabase,
              $ProductoPosicionesTable,
              LocalProductoPosicion
            >,
          ),
          LocalProductoPosicion,
          PrefetchHooks Function()
        > {
  $$ProductoPosicionesTableTableManager(
    _$AppDatabase db,
    $ProductoPosicionesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProductoPosicionesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProductoPosicionesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProductoPosicionesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> productoId = const Value.absent(),
                Value<String> ubicacionId = const Value.absent(),
                Value<String> posicion = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProductoPosicionesCompanion(
                id: id,
                productoId: productoId,
                ubicacionId: ubicacionId,
                posicion: posicion,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String productoId,
                required String ubicacionId,
                required String posicion,
                Value<int> rowid = const Value.absent(),
              }) => ProductoPosicionesCompanion.insert(
                id: id,
                productoId: productoId,
                ubicacionId: ubicacionId,
                posicion: posicion,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProductoPosicionesTable, LocalProductoPosicion>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $ProductoPosicionesTable,
                    LocalProductoPosicion
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ProductoPosicionesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProductoPosicionesTable,
      LocalProductoPosicion,
      $$ProductoPosicionesTableFilterComposer,
      $$ProductoPosicionesTableOrderingComposer,
      $$ProductoPosicionesTableAnnotationComposer,
      $$ProductoPosicionesTableCreateCompanionBuilder,
      $$ProductoPosicionesTableUpdateCompanionBuilder,
      (
        LocalProductoPosicion,
        BaseReferences<
          _$AppDatabase,
          $ProductoPosicionesTable,
          LocalProductoPosicion
        >,
      ),
      LocalProductoPosicion,
      PrefetchHooks Function()
    >;
typedef $$ProductoCodigosTableCreateCompanionBuilder =
    ProductoCodigosCompanion Function({
      required String productoId,
      required String codigo,
      Value<int> rowid,
    });
typedef $$ProductoCodigosTableUpdateCompanionBuilder =
    ProductoCodigosCompanion Function({
      Value<String> productoId,
      Value<String> codigo,
      Value<int> rowid,
    });

class $$ProductoCodigosTableFilterComposer
    extends Composer<_$AppDatabase, $ProductoCodigosTable> {
  $$ProductoCodigosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get productoId => $composableBuilder(
    column: $table.productoId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get codigo => $composableBuilder(
    column: $table.codigo,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProductoCodigosTableOrderingComposer
    extends Composer<_$AppDatabase, $ProductoCodigosTable> {
  $$ProductoCodigosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get productoId => $composableBuilder(
    column: $table.productoId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get codigo => $composableBuilder(
    column: $table.codigo,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProductoCodigosTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProductoCodigosTable> {
  $$ProductoCodigosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get productoId => $composableBuilder(
    column: $table.productoId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get codigo =>
      $composableBuilder(column: $table.codigo, builder: (column) => column);
}

class $$ProductoCodigosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProductoCodigosTable,
          LocalProductoCodigo,
          $$ProductoCodigosTableFilterComposer,
          $$ProductoCodigosTableOrderingComposer,
          $$ProductoCodigosTableAnnotationComposer,
          $$ProductoCodigosTableCreateCompanionBuilder,
          $$ProductoCodigosTableUpdateCompanionBuilder,
          (
            LocalProductoCodigo,
            BaseReferences<
              _$AppDatabase,
              $ProductoCodigosTable,
              LocalProductoCodigo
            >,
          ),
          LocalProductoCodigo,
          PrefetchHooks Function()
        > {
  $$ProductoCodigosTableTableManager(
    _$AppDatabase db,
    $ProductoCodigosTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProductoCodigosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProductoCodigosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProductoCodigosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> productoId = const Value.absent(),
                Value<String> codigo = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProductoCodigosCompanion(
                productoId: productoId,
                codigo: codigo,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String productoId,
                required String codigo,
                Value<int> rowid = const Value.absent(),
              }) => ProductoCodigosCompanion.insert(
                productoId: productoId,
                codigo: codigo,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProductoCodigosTable, LocalProductoCodigo>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $ProductoCodigosTable,
                    LocalProductoCodigo
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ProductoCodigosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProductoCodigosTable,
      LocalProductoCodigo,
      $$ProductoCodigosTableFilterComposer,
      $$ProductoCodigosTableOrderingComposer,
      $$ProductoCodigosTableAnnotationComposer,
      $$ProductoCodigosTableCreateCompanionBuilder,
      $$ProductoCodigosTableUpdateCompanionBuilder,
      (
        LocalProductoCodigo,
        BaseReferences<
          _$AppDatabase,
          $ProductoCodigosTable,
          LocalProductoCodigo
        >,
      ),
      LocalProductoCodigo,
      PrefetchHooks Function()
    >;
typedef $$StockTableCreateCompanionBuilder = StockCompanion Function({
  required String productoId,
  required String ubicacionId,
  required int cantidad,
  Value<int> rowid,
});
typedef $$StockTableUpdateCompanionBuilder = StockCompanion Function({
  Value<String> productoId,
  Value<String> ubicacionId,
  Value<int> cantidad,
  Value<int> rowid,
});

class $$StockTableFilterComposer extends Composer<_$AppDatabase, $StockTable> {
  $$StockTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get productoId => $composableBuilder(
    column: $table.productoId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ubicacionId => $composableBuilder(
    column: $table.ubicacionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cantidad => $composableBuilder(
    column: $table.cantidad,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StockTableOrderingComposer
    extends Composer<_$AppDatabase, $StockTable> {
  $$StockTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get productoId => $composableBuilder(
    column: $table.productoId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ubicacionId => $composableBuilder(
    column: $table.ubicacionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cantidad => $composableBuilder(
    column: $table.cantidad,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StockTableAnnotationComposer
    extends Composer<_$AppDatabase, $StockTable> {
  $$StockTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get productoId => $composableBuilder(
    column: $table.productoId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ubicacionId => $composableBuilder(
    column: $table.ubicacionId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get cantidad =>
      $composableBuilder(column: $table.cantidad, builder: (column) => column);
}

class $$StockTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StockTable,
          LocalStock,
          $$StockTableFilterComposer,
          $$StockTableOrderingComposer,
          $$StockTableAnnotationComposer,
          $$StockTableCreateCompanionBuilder,
          $$StockTableUpdateCompanionBuilder,
          (LocalStock, BaseReferences<_$AppDatabase, $StockTable, LocalStock>),
          LocalStock,
          PrefetchHooks Function()
        > {
  $$StockTableTableManager(_$AppDatabase db, $StockTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StockTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StockTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StockTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> productoId = const Value.absent(),
                Value<String> ubicacionId = const Value.absent(),
                Value<int> cantidad = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StockCompanion(
                productoId: productoId,
                ubicacionId: ubicacionId,
                cantidad: cantidad,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String productoId,
                required String ubicacionId,
                required int cantidad,
                Value<int> rowid = const Value.absent(),
              }) => StockCompanion.insert(
                productoId: productoId,
                ubicacionId: ubicacionId,
                cantidad: cantidad,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StockTable, LocalStock>(table),
                  BaseReferences<_$AppDatabase, $StockTable, LocalStock>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StockTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StockTable,
      LocalStock,
      $$StockTableFilterComposer,
      $$StockTableOrderingComposer,
      $$StockTableAnnotationComposer,
      $$StockTableCreateCompanionBuilder,
      $$StockTableUpdateCompanionBuilder,
      (LocalStock, BaseReferences<_$AppDatabase, $StockTable, LocalStock>),
      LocalStock,
      PrefetchHooks Function()
    >;
typedef $$CatalogSyncInfoTableCreateCompanionBuilder =
    CatalogSyncInfoCompanion Function({
      required String userId,
      required DateTime syncedAt,
      Value<int> rowid,
    });
typedef $$CatalogSyncInfoTableUpdateCompanionBuilder =
    CatalogSyncInfoCompanion Function({
      Value<String> userId,
      Value<DateTime> syncedAt,
      Value<int> rowid,
    });

class $$CatalogSyncInfoTableFilterComposer
    extends Composer<_$AppDatabase, $CatalogSyncInfoTable> {
  $$CatalogSyncInfoTableFilterComposer({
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

  ColumnFilters<DateTime> get syncedAt => $composableBuilder(
    column: $table.syncedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CatalogSyncInfoTableOrderingComposer
    extends Composer<_$AppDatabase, $CatalogSyncInfoTable> {
  $$CatalogSyncInfoTableOrderingComposer({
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

  ColumnOrderings<DateTime> get syncedAt => $composableBuilder(
    column: $table.syncedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CatalogSyncInfoTableAnnotationComposer
    extends Composer<_$AppDatabase, $CatalogSyncInfoTable> {
  $$CatalogSyncInfoTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<DateTime> get syncedAt =>
      $composableBuilder(column: $table.syncedAt, builder: (column) => column);
}

class $$CatalogSyncInfoTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CatalogSyncInfoTable,
          CatalogSyncInfoRow,
          $$CatalogSyncInfoTableFilterComposer,
          $$CatalogSyncInfoTableOrderingComposer,
          $$CatalogSyncInfoTableAnnotationComposer,
          $$CatalogSyncInfoTableCreateCompanionBuilder,
          $$CatalogSyncInfoTableUpdateCompanionBuilder,
          (
            CatalogSyncInfoRow,
            BaseReferences<
              _$AppDatabase,
              $CatalogSyncInfoTable,
              CatalogSyncInfoRow
            >,
          ),
          CatalogSyncInfoRow,
          PrefetchHooks Function()
        > {
  $$CatalogSyncInfoTableTableManager(
    _$AppDatabase db,
    $CatalogSyncInfoTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CatalogSyncInfoTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CatalogSyncInfoTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CatalogSyncInfoTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> userId = const Value.absent(),
                Value<DateTime> syncedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CatalogSyncInfoCompanion(
                userId: userId,
                syncedAt: syncedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String userId,
                required DateTime syncedAt,
                Value<int> rowid = const Value.absent(),
              }) => CatalogSyncInfoCompanion.insert(
                userId: userId,
                syncedAt: syncedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CatalogSyncInfoTable, CatalogSyncInfoRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $CatalogSyncInfoTable,
                    CatalogSyncInfoRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CatalogSyncInfoTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CatalogSyncInfoTable,
      CatalogSyncInfoRow,
      $$CatalogSyncInfoTableFilterComposer,
      $$CatalogSyncInfoTableOrderingComposer,
      $$CatalogSyncInfoTableAnnotationComposer,
      $$CatalogSyncInfoTableCreateCompanionBuilder,
      $$CatalogSyncInfoTableUpdateCompanionBuilder,
      (
        CatalogSyncInfoRow,
        BaseReferences<
          _$AppDatabase,
          $CatalogSyncInfoTable,
          CatalogSyncInfoRow
        >,
      ),
      CatalogSyncInfoRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$CachedMembershipsTableTableManager get cachedMemberships =>
      $$CachedMembershipsTableTableManager(_db, _db.cachedMemberships);
  $$UbicacionesTableTableManager get ubicaciones =>
      $$UbicacionesTableTableManager(_db, _db.ubicaciones);
  $$CategoriasTableTableManager get categorias =>
      $$CategoriasTableTableManager(_db, _db.categorias);
  $$ProductosTableTableManager get productos =>
      $$ProductosTableTableManager(_db, _db.productos);
  $$ProductoPreciosTableTableManager get productoPrecios =>
      $$ProductoPreciosTableTableManager(_db, _db.productoPrecios);
  $$ProductoUbicacionConfigTableTableManager get productoUbicacionConfig =>
      $$ProductoUbicacionConfigTableTableManager(
        _db,
        _db.productoUbicacionConfig,
      );
  $$ProductoPosicionesTableTableManager get productoPosiciones =>
      $$ProductoPosicionesTableTableManager(_db, _db.productoPosiciones);
  $$ProductoCodigosTableTableManager get productoCodigos =>
      $$ProductoCodigosTableTableManager(_db, _db.productoCodigos);
  $$StockTableTableManager get stock =>
      $$StockTableTableManager(_db, _db.stock);
  $$CatalogSyncInfoTableTableManager get catalogSyncInfo =>
      $$CatalogSyncInfoTableTableManager(_db, _db.catalogSyncInfo);
}
