import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import 'new_product_screen.dart';

class WarehouseScreen extends StatelessWidget {
  const WarehouseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.navWarehouse)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                key: const Key('warehouseNewProductButton'),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          const NewProductScreen(locationType: 'almacen'),
                    ),
                  );
                },
                icon: const Icon(Icons.add),
                label: Text(l10n.productNewTitle),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
