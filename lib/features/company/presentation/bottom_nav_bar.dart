import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';

enum HomeTab { pos, catalog, inventory, shipping, purchases }

IconData homeTabIcon(HomeTab tab) {
  switch (tab) {
    case HomeTab.pos:
      return Icons.qr_code_scanner;
    case HomeTab.catalog:
      return Icons.grid_view;
    case HomeTab.inventory:
      return Icons.shelves;
    case HomeTab.shipping:
      return Icons.local_shipping;
    case HomeTab.purchases:
      return Icons.storefront;
  }
}

String homeTabLabel(AppLocalizations l10n, HomeTab tab) {
  switch (tab) {
    case HomeTab.pos:
      return l10n.navPos;
    case HomeTab.catalog:
      return l10n.navCatalog;
    case HomeTab.inventory:
      return l10n.navInventory;
    case HomeTab.shipping:
      return l10n.navShipping;
    case HomeTab.purchases:
      return l10n.navPurchases;
  }
}

class BottomNavBar extends StatelessWidget {
  const BottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onSelected,
  });

  final int currentIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Material(
      color: scheme.surface,
      child: SafeArea(
        top: false,
        child: Container(
          height: 64,
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(color: scheme.outlineVariant),
            ),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final tabWidth = constraints.maxWidth / HomeTab.values.length;
              return Stack(
                children: [
                  AnimatedPositioned(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOutCubic,
                    left: currentIndex * tabWidth + 4,
                    top: 6,
                    bottom: 6,
                    width: tabWidth - 8,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: scheme.secondaryContainer,
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      for (var index = 0;
                          index < HomeTab.values.length;
                          index++)
                        Expanded(
                          child: _BottomNavItem(
                            tab: HomeTab.values[index],
                            label: homeTabLabel(
                              l10n,
                              HomeTab.values[index],
                            ),
                            selected: index == currentIndex,
                            onTap: () => onSelected(index),
                          ),
                        ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _BottomNavItem extends StatelessWidget {
  const _BottomNavItem({
    required this.tab,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final HomeTab tab;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final foreground =
        selected ? scheme.onSecondaryContainer : scheme.onSurfaceVariant;

    return Semantics(
      selected: selected,
      button: true,
      label: label,
      child: ExcludeSemantics(
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: 64,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(homeTabIcon(tab), color: foreground, size: 24),
                const SizedBox(height: 2),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: foreground,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
