import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../widgets/state_views.dart';
import 'app_theme.dart';

/// Muestra temporal del tema. Los textos fijos se localizarán en el paso 3.
class ThemePreviewScreen extends StatelessWidget {
  const ThemePreviewScreen({
    super.key,
    required this.isDark,
    required this.onToggleTheme,
    this.onSignOut,
  });

  final bool isDark;
  final VoidCallback onToggleTheme;
  final VoidCallback? onSignOut;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final status = theme.extension<AppStatusColors>()!;
    final styles = theme.extension<AppTextStyles>()!;
    final textTheme = theme.textTheme;
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Vista previa del tema'),
        actions: [
          if (onSignOut != null)
            IconButton(
              onPressed: onSignOut,
              tooltip: l10n.authSignOutTooltip,
              icon: const Icon(Icons.logout_outlined),
            ),
          IconButton(
            onPressed: onToggleTheme,
            icon: Icon(
              isDark ? Icons.wb_sunny_outlined : Icons.dark_mode_outlined,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                styles.isWeb ? 'Tipografía web' : 'Tipografía móvil',
                style: textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                'Estilos según el ancho actual: '
                '${styles.isWeb ? 'web (>= 600)' : 'móvil (< 600)'}.',
                style: textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              _StyleSample(
                name: 'headlineSmall',
                style: textTheme.headlineSmall!,
                sample: 'Encabezado de pantalla',
              ),
              _StyleSample(
                name: 'titleMedium',
                style: textTheme.titleMedium!,
                sample: 'Título de tarjeta o sección',
              ),
              _StyleSample(
                name: 'bodyLarge',
                style: textTheme.bodyLarge!,
                sample: 'Texto de cuerpo grande para formularios y listas.',
              ),
              _StyleSample(
                name: 'bodyMedium',
                style: textTheme.bodyMedium!,
                sample: 'Texto de cuerpo para descripciones y ayudas.',
              ),
              _StyleSample(
                name: 'labelLarge',
                style: textTheme.labelLarge!,
                sample: 'Etiqueta grande',
              ),
              _StyleSample(
                name: 'labelMedium',
                style: textTheme.labelMedium!,
                sample: 'Etiqueta mediana',
              ),
              _StyleSample(
                name: 'labelSmall · SKU 000123',
                style: textTheme.labelSmall!,
                sample: 'ETIQUETA PEQUEÑA',
              ),
              if (!styles.isWeb) ...[
                _StyleSample(
                  name: 'precio',
                  style: styles.price,
                  sample: 'Precio: Bs 1.250,50',
                ),
                _StyleSample(
                  name: 'total',
                  style: styles.total,
                  sample: 'Total: Bs 24.990,00',
                ),
              ] else ...[
                _StyleSample(
                  name: 'celda',
                  style: styles.cell,
                  sample: 'Celda: 1.204 unidades',
                ),
                _StyleSample(
                  name: 'monto',
                  style: styles.amount,
                  sample: 'Monto: Bs 1.250,50',
                ),
                _StyleSample(
                  name: 'atajo',
                  style: styles.shortcut,
                  sample: 'Atajo: Ctrl+K / F2',
                ),
              ],
              _StyleSample(
                name: 'SKU tabular',
                style: AppTheme.tabularFigures.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: colors.onSurfaceVariant,
                ),
                sample: 'SKU: 000123',
              ),
              const SizedBox(height: 8),
              Text('Tienda', style: textTheme.titleLarge),
              const SizedBox(height: 8),
              _StyleSample(
                name: 'tienda · portada',
                style: styles.storeCover,
                sample: 'Colección de temporada',
              ),
              _StyleSample(
                name: 'tienda · sección',
                style: styles.storeSection,
                sample: 'Productos destacados',
              ),
              _StyleSample(
                name: 'tienda · producto',
                style: styles.storeProduct,
                sample: 'Camiseta clásica de algodón',
              ),
              _StyleSample(
                name: 'tienda · precio tarjeta',
                style: styles.storePriceCard,
                sample: 'Bs 129,90',
              ),
              _StyleSample(
                name: 'tienda · precio ficha',
                style: styles.storePriceDetail,
                sample: 'Bs 149,90',
              ),
              _StyleSample(
                name: 'tienda · tachado',
                style: styles.storeStrikethrough,
                sample: 'Bs 199,90',
              ),
              _StyleSample(
                name: 'tienda · descripción',
                style: styles.storeDescription,
                sample: 'Tela suave, corte regular y varios colores.',
              ),
              _StyleSample(
                name: 'tienda · CTA',
                style: styles.storeCta,
                sample: 'Agregar al carrito',
              ),
              _StyleSample(
                name: 'tienda · etiqueta',
                style: styles.storeLabel,
                sample: 'NUEVO',
              ),
              _StyleSample(
                name: 'tienda · confianza',
                style: styles.storeTrust,
                sample: 'Envío seguro · Cambios sin costo',
              ),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Tarjeta de ejemplo',
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Así se ve un texto secundario dentro de una tarjeta.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _StatusLabel(
                            label: 'Éxito',
                            background: status.successLabelBackground,
                            foreground: status.successLabelForeground,
                          ),
                          _StatusLabel(
                            label: 'Alerta',
                            background: status.warningLabelBackground,
                            foreground: status.warningLabelForeground,
                          ),
                          _StatusLabel(
                            label: 'Error',
                            background: status.errorLabelBackground,
                            foreground: status.errorLabelForeground,
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _StatusRow(
                        icon: Icons.check_circle_outline,
                        label: 'Éxito',
                        color: status.success,
                      ),
                      const SizedBox(height: 8),
                      _StatusRow(
                        icon: Icons.warning_amber_rounded,
                        label: 'Alerta',
                        color: status.warning,
                      ),
                      const SizedBox(height: 8),
                      _StatusRow(
                        icon: Icons.error_outline,
                        label: 'Error',
                        color: status.error,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                decoration: InputDecoration(
                  labelText: 'Campo de ejemplo',
                  hintText: 'Escribe aquí',
                  helperText: 'Texto de ayuda del campo',
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () {},
                child: const Text('Botón primario'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () {},
                child: const Text('Botón secundario'),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () {},
                child: const Text('Enlace o botón de texto'),
              ),
              const SizedBox(height: 24),
              Text(l10n.statesSectionTitle, style: textTheme.titleLarge),
              const SizedBox(height: 12),
              const LoadingView(),
              const SizedBox(height: 16),
              EmptyView(
                icon: Icons.inventory_2_outlined,
                title: l10n.stateEmptyTitle,
                message: l10n.stateEmptyMessage,
              ),
              const SizedBox(height: 16),
              ErrorView(onRetry: () {}),
            ],
          ),
        ),
      ),
    );
  }
}

class _StyleSample extends StatelessWidget {
  const _StyleSample({
    required this.name,
    required this.style,
    required this.sample,
  });

  final String name;
  final TextStyle style;
  final String sample;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final size = style.fontSize ?? 0;
    final weight = style.fontWeight?.value ?? 400;
    final sizeLabel = size == size.roundToDouble()
        ? size.toStringAsFixed(0)
        : size.toStringAsFixed(1);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$name · $sizeLabel px · $weight',
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 4),
          Text(sample, style: style),
        ],
      ),
    );
  }
}

class _StatusLabel extends StatelessWidget {
  const _StatusLabel({
    required this.label,
    required this.background,
    required this.foreground,
  });

  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: const BorderRadius.all(Radius.circular(999)),
      ),
      child: Text(
        label,
        style: Theme.of(
          context,
        ).textTheme.labelMedium?.copyWith(color: foreground),
      ),
    );
  }
}

class _StatusRow extends StatelessWidget {
  const _StatusRow({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 8),
        Text(
          label,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: color),
        ),
      ],
    );
  }
}
