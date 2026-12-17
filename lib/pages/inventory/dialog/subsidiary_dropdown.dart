import 'package:cofigril_app/services/inventory/subsidiary_service.dart';
import 'package:cofigril_app/widgets/input/cofi_dropdown_base.dart';
import 'package:cofigril_app/widgets/input/cofi_dropdown_input.dart';
import 'package:flutter/material.dart';

/// Dropdown de sucursales: las carga de la API y, si solo hay una y no hay
/// valor inicial, la selecciona automáticamente.
class SubsidiaryDropdown extends StatefulWidget {
  final int? initialValue;
  final ValueChanged<int?> onChanged;

  const SubsidiaryDropdown({
    super.key,
    this.initialValue,
    required this.onChanged,
  });

  @override
  State<SubsidiaryDropdown> createState() => _SubsidiaryDropdownState();
}

class _SubsidiaryDropdownState extends State<SubsidiaryDropdown> {
  final SubsidiaryService _subsidiaryService = SubsidiaryService();
  List<CofiDropdownItem> _items = [];
  int? _value;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _value = widget.initialValue;
    _load();
  }

  Future<void> _load() async {
    try {
      final data = await _subsidiaryService.getAll();
      if (!mounted) return;

      setState(() {
        _items = data
            .map((s) => CofiDropdownItem(id: s.id, label: s.displayName))
            .toList();

        // Una sola sucursal: seleccionarla directamente
        if (_value == null && _items.length == 1) {
          _value = _items.first.id;
          widget.onChanged(_value);
        }
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return CofiDropdownInput(
      items: _items,
      initialValue: _value,
      isLoading: _loading,
      loadingHint: 'Cargando sucursales...',
      label: 'Sucursal',
      hint: _items.isEmpty && !_loading
          ? 'No hay sucursales registradas'
          : 'Selecciona una sucursal',
      prefixIcon: Icons.store_outlined,
      validator: (v) => v == null ? 'Selecciona una sucursal' : null,
      onChanged: (id) {
        _value = id;
        widget.onChanged(id);
      },
    );
  }
}
