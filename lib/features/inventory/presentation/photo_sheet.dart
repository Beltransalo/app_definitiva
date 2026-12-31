import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';

enum ProductPhotoAction { camera, gallery, remove }

Future<ProductPhotoAction?> showProductPhotoSheet(
  BuildContext context, {
  required bool hasPhoto,
}) {
  return showModalBottomSheet<ProductPhotoAction>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => _PhotoSheet(hasPhoto: hasPhoto),
  );
}

class _PhotoSheet extends StatelessWidget {
  const _PhotoSheet({required this.hasPhoto});

  final bool hasPhoto;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.productPhotoSheetTitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 48),
                  ),
                  onPressed: () => Navigator.of(
                    context,
                  ).pop(ProductPhotoAction.camera),
                  child: Text(l10n.productPhotoTake),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.tonal(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 48),
                  ),
                  onPressed: () => Navigator.of(
                    context,
                  ).pop(ProductPhotoAction.gallery),
                  child: Text(l10n.productPhotoGallery),
                ),
              ),
            ],
          ),
          if (hasPhoto) ...[
            const SizedBox(height: 8),
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: colors.error,
                minimumSize: const Size(0, 48),
              ),
              onPressed: () =>
                  Navigator.of(context).pop(ProductPhotoAction.remove),
              child: Text(l10n.productPhotoRemove),
            ),
          ],
        ],
      ),
    );
  }
}
