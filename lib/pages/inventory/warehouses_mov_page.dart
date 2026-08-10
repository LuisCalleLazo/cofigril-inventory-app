import 'package:cofigril_app/pages/inventory/dialog/create_movement_dialog.dart';
import 'package:cofigril_app/widgets/button/cofi_action_button.dart';
import 'package:flutter/material.dart';

class WarehousesMovPage extends StatefulWidget {
  static String name = 'warehouse_mov_page';
  const WarehousesMovPage({super.key});

  @override
  State<WarehousesMovPage> createState() => _WarehousesMovPageState();
}

class _WarehousesMovPageState extends State<WarehousesMovPage> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: ListView(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SizedBox(
                width: 300,
                child: TextField(
                  decoration: const InputDecoration(
                    hintText: 'Buscar nota de movimiento...',
                    prefixIcon: Icon(Icons.search, size: 20),
                    isDense: true,
                  ),
                  onChanged: (v) {},
                ),
              ),

              CofiActionButton(
                icon: Icons.add,
                text: "Agregar",
                onPressed: () async {
                  await showDialog(
                    context: context,
                    builder: (_) => const CreateMovementDialog(),
                  );

                  // await _loadProducts();
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
