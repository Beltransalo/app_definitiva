import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/database/app_database.dart';
import 'company_repository.dart';

class CachedCompanyRepository implements CompanyRepository {
  CachedCompanyRepository(
    this._remote,
    this._database,
    this._currentUserId, {
    this.timeout = const Duration(seconds: 8),
  });

  final CompanyRepository _remote;
  final AppDatabase _database;
  final String? Function() _currentUserId;
  final Duration timeout;

  @override
  Future<Membership?> loadMembership() async {
    final userId = _currentUserId();
    if (userId == null) {
      return null;
    }
    try {
      final remoteMembership = await _remote.loadMembership().timeout(timeout);
      if (remoteMembership != null) {
        try {
          await _database.saveMembership(
            userId: userId,
            companyName: remoteMembership.companyName,
            countryCode: remoteMembership.countryCode,
            currency: remoteMembership.currency,
            memberName: remoteMembership.memberName,
            role: remoteMembership.role,
            locationName: remoteMembership.locationName,
            locationType: remoteMembership.locationType,
          );
        } catch (_) {
          // A cache write failure does not invalidate the remote result.
        }
      } else {
        try {
          await _database.deleteMembership(userId);
        } catch (_) {
          // A cache cleanup failure does not invalidate the remote result.
        }
      }
      return remoteMembership;
    } on PostgrestException {
      rethrow;
    } catch (error) {
      try {
        final cached = await _database.readMembership(userId);
        if (cached != null) {
          return Membership(
            companyName: cached.companyName,
            countryCode: cached.countryCode,
            currency: cached.currency,
            memberName: cached.memberName,
            role: cached.role,
            locationName: cached.locationName,
            locationType: cached.locationType,
          );
        }
      } catch (_) {
        // If the cache read fails, surface the original remote error.
      }
      rethrow;
    }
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
  }) {
    return _remote.createCompany(
      companyId: companyId,
      warehouseId: warehouseId,
      storeId: storeId,
      memberId: memberId,
      companyName: companyName,
      ownerName: ownerName,
      country: country,
    );
  }
}
