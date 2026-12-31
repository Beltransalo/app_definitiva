import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/theme_mode_provider.dart';
import '../../../core/widgets/state_views.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/data/auth_repository.dart';
import '../../catalog/data/catalog_sync.dart';
import '../../inventory/presentation/inventory_screen.dart';
import '../../inventory/presentation/warehouse_screen.dart';
import '../data/company_repository.dart';
import 'bottom_nav_bar.dart';
import 'side_menu.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _menuController;
  int _tabIndex = HomeTab.pos.index;
  bool _menuOpen = false;

  @override
  void initState() {
    super.initState();
    _menuController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
    final membership = ref.read(membershipProvider).value;
    if (membership != null &&
        membership.role.toLowerCase() == 'almacenero') {
      _tabIndex = HomeTab.inventory.index;
    }
  }

  @override
  void dispose() {
    _menuController.dispose();
    super.dispose();
  }

  void _openMenu() {
    if (_menuOpen) return;
    setState(() => _menuOpen = true);
    _menuController.forward();
  }

  void _closeMenu() {
    if (!_menuOpen) return;
    setState(() => _menuOpen = false);
    _menuController.reverse();
  }

  void _showComingSoon() {
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.navComingSoon)),
    );
  }

  void _onComingSoon() {
    _closeMenu();
    _showComingSoon();
  }

  void _onToggleTheme() {
    _closeMenu();
    ref.read(themeModeProvider.notifier).toggle();
  }

  void _onSignOut() {
    _closeMenu();
    ref.read(authRepositoryProvider).signOut();
  }

  @override
  Widget build(BuildContext context) {
    final membership = ref.watch(membershipProvider).value;
    if (membership == null) {
      return const SizedBox.shrink();
    }
    ref.watch(catalogSyncProvider);
    final l10n = AppLocalizations.of(context);
    final isDark = ref.watch(themeModeProvider) == ThemeMode.dark;
    final currentTab = HomeTab.values[_tabIndex];
    final role = membership.role.toLowerCase();
    final canManageInventory =
        role == 'administrador' || role == 'almacenero';

    return PopScope(
      canPop: !_menuOpen,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && _menuOpen) {
          _closeMenu();
        }
      },
      child: AnimatedBuilder(
        animation: _menuController,
        builder: (context, child) {
          final size = MediaQuery.sizeOf(context);
          final menuWidth =
              size.width * 0.82 < 320 ? size.width * 0.82 : 320.0;
          final offset = menuWidth * _menuController.value;

          return Stack(
            fit: StackFit.expand,
            clipBehavior: Clip.hardEdge,
            children: [
              if (_menuOpen)
                Positioned(
                  left: 0,
                  top: 0,
                  bottom: 0,
                  width: menuWidth,
                  child: SideMenu(
                    membership: membership,
                    isDark: isDark,
                    onComingSoon: _onComingSoon,
                    onToggleTheme: _onToggleTheme,
                    onSignOut: _onSignOut,
                  ),
                ),
              Transform.translate(
                offset: Offset(offset, 0),
                child: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onTap: _menuOpen ? _closeMenu : null,
                  child: AbsorbPointer(
                    absorbing: _menuOpen,
                    child: Scaffold(
                      appBar: AppBar(
                        leading: IconButton(
                          onPressed: _openMenu,
                          tooltip: l10n.navOpenMenu,
                          icon: const Icon(Icons.menu),
                        ),
                        title: Text(
                          homeTabLabel(l10n, currentTab),
                        ),
                        actions: [
                          if (currentTab == HomeTab.inventory &&
                              canManageInventory)
                            Padding(
                              padding: const EdgeInsets.only(right: 4),
                              child: TextButton.icon(
                                key: const Key('warehouseButton'),
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) =>
                                          WarehouseScreen(membership: membership),
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.warehouse_outlined),
                                label: Text(l10n.navWarehouse),
                              ),
                            ),
                        ],
                      ),
                      body: IndexedStack(
                        index: _tabIndex,
                        children: [
                          for (final tab in HomeTab.values)
                            if (tab == HomeTab.inventory)
                              InventoryScreen(membership: membership)
                            else
                              EmptyView(
                                icon: homeTabIcon(tab),
                                title: homeTabLabel(l10n, tab),
                                message: l10n.navComingSoon,
                              ),
                        ],
                      ),
                      bottomNavigationBar: BottomNavBar(
                        currentIndex: _tabIndex,
                        onSelected: (index) {
                          setState(() => _tabIndex = index);
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
