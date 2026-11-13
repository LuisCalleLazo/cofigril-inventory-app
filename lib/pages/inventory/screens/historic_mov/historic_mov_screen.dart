import 'package:cofigril_app/models/inventory/historic_movement_model.dart';
import 'package:cofigril_app/pages/inventory/screens/historic_mov/historic_movement_detail_screen.dart';
import 'package:cofigril_app/services/inventory/movement_service.dart';
import 'package:cofigril_app/widgets/table/asa_table.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class HistoricMovScreen extends StatefulWidget {
  final int movementId;
  final int number;
  final String voucherType;
  const HistoricMovScreen({
    super.key,
    required this.movementId,
    required this.number,
    required this.voucherType,
  });

  @override
  State<HistoricMovScreen> createState() => _HistoricMovScreenState();
}

class _HistoricMovScreenState extends State<HistoricMovScreen> {
  final _movementService = MovementService();
  List<HistoricMovementModel> _historics = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadHistorics();
  }

  Future<void> _loadHistorics() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final historics = await _movementService.getHistoricMovements(
        widget.movementId,
      );
      if (mounted) setState(() => _historics = historics);
    } catch (error) {
      if (mounted) {
        setState(() => _errorMessage = 'Error al cargar históricos: $error');
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _formatDate(String? value) {
    if (value == null || value.isEmpty) return '—';
    final date = DateTime.tryParse(value);
    if (date == null) return value;
    return DateFormat('dd/MM/yyyy HH:mm').format(date.toLocal());
  }

  String _displayValue(String? value) =>
      value == null || value.trim().isEmpty ? '—' : value;

  Future<void> _showHistoricDetail(HistoricMovementModel historic) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => HistoricMovementDetailScreen(
          historicId: historic.historicId,
          isActive: historic.isActive,
          number: widget.number,
          voucherType: widget.voucherType,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            'Historicos del movimiento Nro ${widget.number} - ${widget.voucherType}',
          ),
          actions: [
            IconButton(
              onPressed: _isLoading ? null : _loadHistorics,
              tooltip: 'Actualizar',
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.all(12),
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _errorMessage != null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _errorMessage!,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: _loadHistorics,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Reintentar'),
                      ),
                    ],
                  ),
                )
              : AsaTable<HistoricMovementModel>(
                  data: _historics,
                  idGetter: (historic) =>
                      '${historic.historicId}|${historic.createdAt}|'
                      '${historic.updatedAt}|${historic.deletedAt}|'
                      '${historic.isActive}',
                  emptyWidget: const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text('Este movimiento no tiene históricos.'),
                    ),
                  ),
                  columns: [
                    AsaTableColumn(
                      key: 'createAt',
                      label: 'Fecha de creación',
                      align: TextAlign.center,
                      valueGetter: (historic) =>
                          _formatDate(historic.createdAt),
                      sortValue: (historic) =>
                          DateTime.tryParse(historic.createdAt) ??
                          DateTime.fromMillisecondsSinceEpoch(0),
                    ),
                    AsaTableColumn(
                      key: 'createdUser',
                      label: 'Creado por',
                      valueGetter: (historic) => historic.createdUser,
                      sortValue: (historic) => historic.createdUser,
                    ),
                    AsaTableColumn(
                      key: 'updatedAt',
                      label: 'Fecha de actualización',
                      align: TextAlign.center,
                      valueGetter: (historic) =>
                          _formatDate(historic.updatedAt),
                      sortValue: (historic) =>
                          DateTime.tryParse(historic.updatedAt ?? '') ??
                          DateTime.fromMillisecondsSinceEpoch(0),
                    ),
                    AsaTableColumn(
                      key: 'updatedUser',
                      label: 'Actualizado por',
                      valueGetter: (historic) =>
                          _displayValue(historic.updatedUser),
                      sortValue: (historic) => historic.updatedUser ?? '',
                    ),
                    AsaTableColumn(
                      key: 'deletedAt',
                      label: 'Fecha de eliminación',
                      align: TextAlign.center,
                      valueGetter: (historic) =>
                          _formatDate(historic.deletedAt),
                      sortValue: (historic) =>
                          DateTime.tryParse(historic.deletedAt ?? '') ??
                          DateTime.fromMillisecondsSinceEpoch(0),
                    ),
                    AsaTableColumn(
                      key: 'deletedUser',
                      label: 'Eliminado por',
                      valueGetter: (historic) =>
                          _displayValue(historic.deletedUser),
                      sortValue: (historic) => historic.deletedUser ?? '',
                    ),
                    AsaTableColumn(
                      key: 'isActive',
                      label: 'Estado',
                      align: TextAlign.center,
                      valueGetter: (historic) =>
                          historic.isActive ? 'Activo' : 'Eliminado',
                      sortValue: (historic) => historic.isActive.toString(),
                      backgroundColorGetter: (historic) =>
                          historic.isActive ? Colors.green : Colors.red,
                    ),
                  ],
                  actions: [
                    AsaTableAction(
                      label: 'Ver detalle',
                      icon: Icons.visibility_outlined,
                      onPressed: _showHistoricDetail,
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
