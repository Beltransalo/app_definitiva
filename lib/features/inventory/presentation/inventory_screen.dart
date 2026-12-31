import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/state_views.dart';
import '../../../l10n/app_localizations.dart';
import '../../company/data/company_repository.dart';
import 'new_product_screen.dart';

class InventoryScreen extends StatelessWidget {
  const InventoryScreen({super.key, required this.membership});

  final Membership membership;

  bool get _canCreateProducts {
    final role = membership.role.toLowerCase();
    return role == 'administrador' || role == 'almacenero';
  }

  void _openNewProduct(BuildContext context, String locationType) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => NewProductScreen(locationType: locationType),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (!_canCreateProducts) {
      return EmptyView(
        icon: Icons.inventory_2_outlined,
        title: l10n.navInventory,
        message: l10n.navComingSoon,
      );
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            key: const Key('newInStoreButton'),
            onPressed: () => _openNewProduct(context, 'tienda'),
            icon: const Icon(Icons.store),
            label: Text(l10n.inventoryNewInStore),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            key: const Key('newInWarehouseButton'),
            onPressed: () => _openNewProduct(context, 'almacen'),
            icon: const Icon(Icons.warehouse_outlined),
            label: Text(l10n.inventoryNewInWarehouse),
          ),
        ),
      ],
    );
  }
}
