import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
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

class SideMenu extends StatelessWidget {
  const SideMenu({
    super.key,
    required this.membership,
    required this.isDark,
    required this.onComingSoon,
    required this.onToggleTheme,
    required this.onSignOut,
  });

  final Membership membership;
  final bool isDark;
  final VoidCallback onComingSoon;
  final VoidCallback onToggleTheme;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isAdmin =
        membership.role.toLowerCase() == 'administrador';

    return Material(
      color: theme.colorScheme.surface,
      child: SafeArea(
        right: false,
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 8),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    membership.companyName,
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    membership.memberName,
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _roleLabel(l10n, membership.role),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    membership.locationName,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _locationTypeLabel(
                      l10n,
                      membership.locationType,
                    ),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.history_outlined),
              title: Text(l10n.navSalesHistory),
              onTap: onComingSoon,
            ),
            ExpansionTile(
              leading: const Icon(Icons.shelves),
              title: Text(l10n.navInventory),
              children: [
                ListTile(
                  title: Text(l10n.navWarehouse),
                  onTap: onComingSoon,
                ),
                ListTile(
                  title: Text(l10n.navMovements),
                  onTap: onComingSoon,
                ),
                ListTile(
                  title: Text(l10n.navCount),
                  onTap: onComingSoon,
                ),
              ],
            ),
            ExpansionTile(
              leading: const Icon(Icons.grid_view),
              title: Text(l10n.navCatalog),
              children: [
                ListTile(
                  title: Text(l10n.navCategories),
                  onTap: onComingSoon,
                ),
                ListTile(
                  title: Text(l10n.navSuppliers),
                  onTap: onComingSoon,
                ),
              ],
            ),
            if (isAdmin)
              ExpansionTile(
                leading: const Icon(Icons.storefront),
                title: Text(l10n.navCompany),
                children: [
                  ListTile(
                    title: Text(l10n.navUsers),
                    onTap: onComingSoon,
                  ),
                  ListTile(
                    title: Text(l10n.navLocations),
                    onTap: onComingSoon,
                  ),
                ],
              ),
            const Divider(height: 1),
            ListTile(
              leading: Icon(
                isDark
                    ? Icons.wb_sunny_outlined
                    : Icons.dark_mode_outlined,
              ),
              title: Text(l10n.navChangeTheme),
              onTap: onToggleTheme,
            ),
            ListTile(
              leading: const Icon(Icons.logout_outlined),
              title: Text(l10n.navSignOut),
              onTap: onSignOut,
            ),
          ],
        ),
      ),
    );
  }
}
