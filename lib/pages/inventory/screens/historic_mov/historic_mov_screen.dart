import 'package:cofigril_app/pages/inventory/screens/historic_mov/historic_movement_detail_screen.dart';
import 'package:cofigril_app/pages/inventory/screens/historic_mov/historic_widgets.dart';
import 'package:cofigril_app/services/inventory/movement_service.dart';
import 'package:cofigril_app/widgets/table/asa_table.dart';
import 'package:flutter/material.dart';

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
  List<HistoricVersion> _versions = [];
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
      if (mounted) {
        setState(() => _versions = HistoricVersion.fromHistorics(historics));
      }
    } catch (error) {
      if (mounted) {
        setState(() => _errorMessage = 'Error al cargar históricos: $error');
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _displayValue(String? value) =>
      value == null || value.trim().isEmpty ? '—' : value;

  Future<void> _showHistoricDetail(HistoricVersion version) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => HistoricMovementDetailScreen(
          version: version,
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
              : AsaTable<HistoricVersion>(
                  data: _versions,
                  idGetter: (version) => version.number,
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
                      valueGetter: (version) =>
                          formatHistoricDateTime(version.data.createdAt),
                      sortValue: (version) =>
                          DateTime.tryParse(version.data.createdAt) ??
                          DateTime.fromMillisecondsSinceEpoch(0),
                    ),
                    AsaTableColumn(
                      key: 'createdUser',
                      label: 'Creado por',
                      valueGetter: (version) => version.data.createdUser,
                      sortValue: (version) => version.data.createdUser,
                    ),
                    AsaTableColumn(
                      key: 'updatedAt',
                      label: 'Fecha de actualización',
                      align: TextAlign.center,
                      valueGetter: (version) =>
                          formatHistoricDateTime(version.data.updatedAt),
                      sortValue: (version) =>
                          DateTime.tryParse(version.data.updatedAt ?? '') ??
                          DateTime.fromMillisecondsSinceEpoch(0),
                    ),
                    AsaTableColumn(
                      key: 'updatedUser',
                      label: 'Actualizado por',
                      valueGetter: (version) =>
                          _displayValue(version.data.updatedUser),
                      sortValue: (version) => version.data.updatedUser ?? '',
                    ),
                    AsaTableColumn(
                      key: 'deletedAt',
                      label: 'Fecha de eliminación',
                      align: TextAlign.center,
                      valueGetter: (version) =>
                          formatHistoricDateTime(version.data.deletedAt),
                      sortValue: (version) =>
                          DateTime.tryParse(version.data.deletedAt ?? '') ??
                          DateTime.fromMillisecondsSinceEpoch(0),
                    ),
                    AsaTableColumn(
                      key: 'deletedUser',
                      label: 'Eliminado por',
                      valueGetter: (version) =>
                          _displayValue(version.data.deletedUser),
                      sortValue: (version) => version.data.deletedUser ?? '',
                    ),
                    AsaTableColumn(
                      key: 'isActive',
                      label: 'Estado',
                      align: TextAlign.center,
                      valueGetter: (version) =>
                          version.data.isActive ? 'Activo' : 'Eliminado',
                      sortValue: (version) => version.data.isActive.toString(),
                      backgroundColorGetter: (version) =>
                          version.data.isActive ? Colors.green : Colors.red,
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
