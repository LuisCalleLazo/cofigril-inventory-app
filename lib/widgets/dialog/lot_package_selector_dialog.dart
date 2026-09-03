import 'package:cofigril_app/models/inventory/lot_package_model.dart';
import 'package:cofigril_app/services/inventory/product_service.dart';
import 'package:cofigril_app/widgets/dialog/cofi_dialog.dart';
import 'package:cofigril_app/widgets/input/cofi_text_input.dart';
import 'package:flutter/material.dart';
import 'dart:async';

class LotPackageSelectorDialog extends StatefulWidget {
  final int productId;

  const LotPackageSelectorDialog({super.key, required this.productId});

  static Future<LotPackageModel?> show(BuildContext context, int productId) {
    return showDialog<LotPackageModel>(
      context: context,
      builder: (_) => LotPackageSelectorDialog(productId: productId),
    );
  }

  @override
  State<LotPackageSelectorDialog> createState() =>
      _LotPackageSelectorDialogState();
}

class _LotPackageSelectorDialogState extends State<LotPackageSelectorDialog> {
  final _productService = ProductService();
  bool _isLoading = true;
  List<LotPackageModel> _packages = [];
  final _searchController = TextEditingController();
  Timer? _debounce;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _loadData() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    try {
      final data = await _productService.getLotPackages(
        widget.productId,
        search: _searchQuery,
      );
      if (mounted) {
        setState(() {
          _packages = data;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _onSearchChanged(String value) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      _searchQuery = value;
      _loadData();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return CofiDialog(
      title: 'Seleccionar Lote y Bulto',
      icon: Icons.inventory_2_outlined,
      showActions: false,
      showCloseButton: true,
      maxWidth: 550,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CofiTextInput(
            controller: _searchController,
            labelText: 'Buscar lote o bulto',
            prefixIcon: Icons.search,
            onChanged: _onSearchChanged,
          ),
          const SizedBox(height: 16),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(32.0),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_packages.isEmpty)
            const Padding(
              padding: EdgeInsets.all(32.0),
              child: Center(child: Text('No hay bultos disponibles')),
            )
          else
            SizedBox(
              height: 350,
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: _packages.length,
                separatorBuilder: (_, __) =>
                    Divider(height: 1, color: cs.outlineVariant),
                itemBuilder: (context, index) {
                  final pkg = _packages[index];
                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    title: Text(
                      'Lote: ${pkg.lotNumber}',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text('Bulto: ${pkg.packageNumber}'),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: cs.primaryContainer,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        'Stock: ${pkg.stock}',
                        style: TextStyle(
                          color: cs.onPrimaryContainer,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    onTap: () => Navigator.of(context).pop(pkg),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
