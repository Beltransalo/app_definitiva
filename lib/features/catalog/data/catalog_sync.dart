import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/env.dart';
import '../../../core/database/app_database.dart';
import '../../../core/supabase/supabase_provider.dart';
import 'catalog_remote.dart';

class CatalogSync {
  CatalogSync(this._remote, this._database);

  final CatalogRemote _remote;
  final AppDatabase _database;

  Future<void> sync(String userId) async {
    final CatalogData data;
    try {
      data = await _remote.fetchCatalog();
    } catch (_) {
      return;
    }
    await _database.replaceCatalog(userId, data);
  }
}

final catalogSyncProvider = FutureProvider.autoDispose<void>((ref) async {
  if (kIsWeb || !Env.isConfigured) {
    return;
  }
  final client = ref.watch(supabaseClientProvider);
  final userId = client.auth.currentUser?.id;
  if (userId == null) {
    return;
  }
  final remote = SupabaseCatalogRemote(client);
  final database = ref.watch(appDatabaseProvider);
  await CatalogSync(remote, database).sync(userId);
}, retry: (_, _) => null);
