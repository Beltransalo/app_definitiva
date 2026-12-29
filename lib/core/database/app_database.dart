import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

part 'app_database.g.dart';

class CachedMemberships extends Table {
  TextColumn get userId => text()();
  TextColumn get companyName => text()();
  TextColumn get countryCode => text()();
  TextColumn get currency => text()();
  TextColumn get memberName => text()();
  TextColumn get role => text()();
  TextColumn get locationName => text()();
  TextColumn get locationType => text()();
  DateTimeColumn get syncedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {userId};
}

@DriftDatabase(tables: [CachedMemberships])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
      : super(executor ?? driftDatabase(name: 'app_definitiva'));

  @override
  int get schemaVersion => 1;

  Future<void> saveMembership({
    required String userId,
    required String companyName,
    required String countryCode,
    required String currency,
    required String memberName,
    required String role,
    required String locationName,
    required String locationType,
    DateTime? syncedAt,
  }) async {
    await into(cachedMemberships).insertOnConflictUpdate(
      CachedMembershipsCompanion.insert(
        userId: userId,
        companyName: companyName,
        countryCode: countryCode,
        currency: currency,
        memberName: memberName,
        role: role,
        locationName: locationName,
        locationType: locationType,
        syncedAt: syncedAt ?? DateTime.now(),
      ),
    );
  }

  Future<CachedMembership?> readMembership(String userId) {
    return (select(cachedMemberships)
          ..where((table) => table.userId.equals(userId)))
        .getSingleOrNull();
  }

  Future<void> deleteMembership(String userId) async {
    await (delete(cachedMemberships)
          ..where((table) => table.userId.equals(userId)))
        .go();
  }
}

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();
  ref.onDispose(database.close);
  return database;
});
