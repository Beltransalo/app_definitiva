import 'package:app_definitiva/features/company/data/company_repository.dart';

class FakeCompanyRepository implements CompanyRepository {
  FakeCompanyRepository({this.membership, this.loadError, this.createError});

  Membership? membership;
  Object? loadError;
  Object? createError;

  final List<String> calls = [];
  final List<Map<String, String>> createCalls = [];

  @override
  Future<Membership?> loadMembership() async {
    calls.add('loadMembership');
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
  }) async {
    calls.add('createCompany');
    createCalls.add({
      'companyId': companyId,
      'warehouseId': warehouseId,
      'storeId': storeId,
      'memberId': memberId,
      'companyName': companyName,
      'ownerName': ownerName,
      'country': country,
    });
    if (createError != null) {
      throw createError!;
    }
    membership = Membership(
      companyName: companyName,
      countryCode: country,
      currency: 'BOB',
      memberName: ownerName,
      role: 'propietario',
      locationName: 'Almacén principal',
      locationType: 'almacen',
    );
  }
}
