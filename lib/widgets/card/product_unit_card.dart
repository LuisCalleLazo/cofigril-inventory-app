import 'package:cofigril_app/models/inventory/product_unit_model.dart';
import 'package:flutter/material.dart';

class ProductUnitCard extends StatelessWidget {
  final ProductUnitModel productUnit;
  final VoidCallback onDelete;

  const ProductUnitCard({
    super.key,
    required this.productUnit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 0),
      child: ListTile(
        title: Text(productUnit.unitMeasureName),
        subtitle: Text(
          '${productUnit.unitMeasureAbbreviation} · Factor: ${productUnit.factorToBase}',
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: onDelete,
              tooltip: 'Eliminar',
            ),
          ],
        ),
      ),
    );
  }
}
