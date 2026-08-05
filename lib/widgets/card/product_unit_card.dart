import 'package:cofigril_app/models/inventory/product_unit_model.dart';
import 'package:flutter/material.dart';

class ProductUnitCard extends StatelessWidget {
  final ProductUnitModel productUnit;
  final String unitBase;
  final VoidCallback onDelete;

  const ProductUnitCard({
    super.key,
    required this.productUnit,
    required this.onDelete,
    required this.unitBase,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      elevation: 1,
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: theme.dividerColor.withValues(alpha: 0.1),
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          children: [
            Expanded(
              child: Text(
                '1 ${productUnit.unitMeasureName}',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 12),

            // Único indicador de conversión: flecha + factor + unitBase,
            // todo junto para que se lea como "equivale a X UNIDAD"
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: colorScheme.tertiaryContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.arrow_forward,
                    color: colorScheme.onTertiaryContainer,
                    size: 16,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${productUnit.factorToBase} $unitBase',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colorScheme.onTertiaryContainer,
                      letterSpacing: 0.3,
                    ),
                  ),
                ],
              ),
            ),

            // Botón eliminar
            IconButton(
              icon: Icon(Icons.delete_outline, color: colorScheme.error),
              onPressed: onDelete,
              tooltip: 'Eliminar unidad',
              splashRadius: 24,
              iconSize: 22,
              padding: const EdgeInsets.all(8),
              constraints: const BoxConstraints(),
            ),
          ],
        ),
      ),
    );
  }
}
