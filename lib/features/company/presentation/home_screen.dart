import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/theme_mode_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/data/auth_repository.dart';
import '../data/company_repository.dart';

String _roleLabel(AppLocalizations l10n, String role) {
  switch (role.toLowerCase()) {
    case 'propietario':
    case 'dueno':
    case 'dueño':
    case 'owner':
      return l10n.companyRoleOwner;
    case 'administrador':
    case 'admin':
    case 'gerente':
      return l10n.companyRoleAdmin;
    case 'vendedor':
    case 'cajero':
    case 'seller':
    case 'cashier':
      return l10n.companyRoleSeller;
    case 'almacenero':
    case 'bodeguero':
    case 'inventario':
    case 'warehouse':
      return l10n.companyRoleWarehouse;
    case 'contador':
    case 'accountant':
      return l10n.companyRoleAccountant;
    default:
      return role;
  }
}

String _locationTypeLabel(AppLocalizations l10n, String type) {
  final normalized = type.toLowerCase();
  if (normalized.contains('tienda') || normalized == 'store') {
    return l10n.companyLocationStore;
  }
  if (normalized.contains('almacen') ||
      normalized.contains('almacén') ||
      normalized == 'warehouse') {
    return l10n.companyLocationWarehouse;
  }
  return type;
}

String _countryLabel(AppLocalizations l10n, String code) {
  switch (code.toUpperCase()) {
    case 'BO':
      return l10n.companyCountryBO;
    case 'PE':
      return l10n.companyCountryPE;
    case 'CL':
      return l10n.companyCountryCL;
    case 'AR':
      return l10n.companyCountryAR;
    case 'CO':
      return l10n.companyCountryCO;
    case 'EC':
      return l10n.companyCountryEC;
    case 'PY':
      return l10n.companyCountryPY;
    case 'UY':
      return l10n.companyCountryUY;
    default:
      return code;
  }
}

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final membership = ref.watch(membershipProvider).value;
    if (membership == null) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context);
    final isDark = ref.watch(themeModeProvider) == ThemeMode.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(membership.companyName),
        actions: [
          IconButton(
            onPressed: () {
              ref.read(themeModeProvider.notifier).toggle();
            },
            tooltip: isDark
                ? l10n.companyThemeLightTooltip
                : l10n.companyThemeDarkTooltip,
            icon: Icon(
              isDark
                  ? Icons.wb_sunny_outlined
                  : Icons.dark_mode_outlined,
            ),
          ),
          IconButton(
            onPressed: () {
              ref.read(authRepositoryProvider).signOut();
            },
            tooltip: l10n.authSignOutTooltip,
            icon: const Icon(Icons.logout_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            title: Text(l10n.companyMemberLabel),
            subtitle: Text(membership.memberName),
          ),
          ListTile(
            title: Text(l10n.companyRoleLabel),
            subtitle: Text(_roleLabel(l10n, membership.role)),
          ),
          ListTile(
            title: Text(l10n.companyLocationLabel),
            subtitle: Text(membership.locationName),
          ),
          ListTile(
            title: Text(l10n.companyLocationTypeLabel),
            subtitle: Text(
              _locationTypeLabel(l10n, membership.locationType),
            ),
          ),
          ListTile(
            title: Text(l10n.companyCountryLabel),
            subtitle: Text(
              _countryLabel(l10n, membership.countryCode),
            ),
          ),
          ListTile(
            title: Text(l10n.companyCurrencyLabel),
            subtitle: Text(membership.currency),
          ),
        ],
      ),
    );
  }
}
