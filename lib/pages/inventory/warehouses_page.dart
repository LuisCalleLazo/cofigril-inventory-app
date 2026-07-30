import 'package:cofigril_app/models/inventory/warehouse_model.dart';
import 'package:cofigril_app/pages/inventory/screens/warehouse_list_screen.dart';
import 'package:cofigril_app/pages/inventory/screens/warehouse_location_list_screen.dart';
import 'package:flutter/material.dart';

/// Página principal de almacenes.
///
/// Muestra dos paneles:
///   - Izquierdo: lista de almacenes (WarehouseListScreen)
///   - Derecho: lista de ubicaciones del almacén seleccionado (WarehouseLocationListScreen)
///
/// En pantallas pequeñas los paneles se apilan verticalmente con un divider.
class WarehousesPage extends StatefulWidget {
  static String name = 'warehouse_page';
  const WarehousesPage({super.key});

  @override
  State<WarehousesPage> createState() => _WarehousesPageState();
}

class _WarehousesPageState extends State<WarehousesPage> {
  WarehouseModel? _selectedWarehouse;

  void _onWarehouseSelected(WarehouseModel warehouse) {
    setState(() {
      // Si se toca el mismo almacén lo deselecciona
      _selectedWarehouse =
          _selectedWarehouse?.id == warehouse.id ? null : warehouse;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isWide = screenWidth >= 700;

    if (isWide) {
      // ── Layout horizontal (tablet / desktop) ─────────────────
      return Row(
        children: [
          // Panel izquierdo – almacenes
          SizedBox(
            width: 360,
            child: WarehouseListScreen(
              onWarehouseSelected: _onWarehouseSelected,
            ),
          ),

          // Divisor vertical
          VerticalDivider(
            width: 1,
            thickness: 1,
            color: colorScheme.outline.withAlpha(40),
          ),

          // Panel derecho – ubicaciones
          Expanded(
            child: WarehouseLocationListScreen(
              warehouseId: _selectedWarehouse?.id,
              warehouseName: _selectedWarehouse?.name,
            ),
          ),
        ],
      );
    }

    // ── Layout vertical (móvil) ──────────────────────────────────
    return Column(
      children: [
        // Mitad superior – almacenes
        Expanded(
          child: WarehouseListScreen(
            onWarehouseSelected: _onWarehouseSelected,
          ),
        ),

        Divider(
          height: 1,
          thickness: 1,
          color: colorScheme.outline.withAlpha(40),
        ),

        // Mitad inferior – ubicaciones
        Expanded(
          child: WarehouseLocationListScreen(
            warehouseId: _selectedWarehouse?.id,
            warehouseName: _selectedWarehouse?.name,
          ),
        ),
      ],
    );
  }
}
