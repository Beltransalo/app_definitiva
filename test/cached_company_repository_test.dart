import 'package:app_definitiva/core/database/app_database.dart';
import 'package:app_definitiva/features/company/data/cached_company_repository.dart';
import 'package:app_definitiva/features/company/data/company_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const _membership = Membership(
  companyName: 'Empresa de prueba',
  countryCode: 'BO',
  currency: 'BOB',
  memberName: 'Ana Pérez',
  role: 'propietario',
  locationName: 'Almacén principal',
  locationType: 'almacen',
);

class _FakeRemote implements CompanyRepository {
  Membership? membership;
  Object? loadError;
  int loadCalls = 0;

  @override
  Future<Membership?> loadMembership() async {
    loadCalls++;
    if (loadError != null) {
      throw loadError!;
    }
    return membership;
  }

  @override
  Future<void> createCompany({
    required String companyId,
    required String warehouseId,
    required String storeId,
    required String memberId,
    required String companyName,
    required String ownerName,
    required String country,
  }) async {}
}

AppDatabase _openDatabase() {
  final database = AppDatabase(NativeDatabase.memory());
  addTearDown(database.close);
  return database;
}

void main() {
  test('guarda y devuelve sin red', () async {
    final database = _openDatabase();
    final remote = _FakeRemote()..membership = _membership;
    final repository = CachedCompanyRepository(
      remote,
      database,
      () => 'usuario-1',
    );

    final online = await repository.loadMembership();
    expect(online, isNotNull);
    expect(online!.companyName, 'Empresa de prueba');
    expect(remote.loadCalls, 1);

    remote.loadError = Exception('sin conexión');
    final offline = await repository.loadMembership();
    expect(offline, isNotNull);
    expect(offline!.companyName, 'Empresa de prueba');
    expect(offline.memberName, 'Ana Pérez');
    expect(offline.role, 'propietario');
    expect(remote.loadCalls, 2);
  });

  test('null remoto borra la copia', () async {
    final database = _openDatabase();
    final remote = _FakeRemote()..membership = _membership;
    final repository = CachedCompanyRepository(
      remote,
      database,
      () => 'usuario-1',
    );

    await repository.loadMembership();
    expect(await database.readMembership('usuario-1'), isNotNull);

    remote.membership = null;
    final result = await repository.loadMembership();
    expect(result, isNull);
    expect(await database.readMembership('usuario-1'), isNull);
  });

  test('PostgrestException no usa la copia', () async {
    final database = _openDatabase();
    final remote = _FakeRemote()..membership = _membership;
    final repository = CachedCompanyRepository(
      remote,
      database,
      () => 'usuario-1',
    );

    await repository.loadMembership();
    remote.loadError = PostgrestException(message: 'error remoto');

    await expectLater(
      repository.loadMembership(),
      throwsA(isA<PostgrestException>()),
    );
    expect(await database.readMembership('usuario-1'), isNotNull);
  });

  test('otro usuario no ve la copia', () async {
    final database = _openDatabase();
    final remote = _FakeRemote()..membership = _membership;
    var userId = 'usuario-1';
    final repository = CachedCompanyRepository(
      remote,
      database,
      () => userId,
    );

    await repository.loadMembership();
    userId = 'usuario-2';
    remote.loadError = Exception('sin conexión');

    await expectLater(
      repository.loadMembership(),
      throwsA(isA<Exception>()),
    );
  });

  test('sin copia relanza el error original', () async {
    final database = _openDatabase();
    final error = StateError('sin red');
    final remote = _FakeRemote()..loadError = error;
    final repository = CachedCompanyRepository(
      remote,
      database,
      () => 'usuario-1',
    );

    await expectLater(
      repository.loadMembership(),
      throwsA(same(error)),
    );
  });
}
