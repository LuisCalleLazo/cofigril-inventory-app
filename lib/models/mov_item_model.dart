import 'package:cofigril_app/widgets/input/cofi_dropdown_base.dart';
import 'package:flutter/material.dart';

/// Modelo interno de cada ítem de movimiento.
/// Se mantiene como clase pública para poder ser compartida entre
/// la pantalla principal y el widget de la tabla de ítems.
class MovItem {
  // Valores seleccionados
  int? productId;
  String? sparePartName; // para sparePartsAndMaterials en ingreso (TC)
  int? lotId;
  String? lotNumber; // para pasar al dialog de paquete
  int? packageId;
  String? unitMeasure;
  String? quality;
  String? typeProcess;
  int? machineId; // solo para sparePartsAndMaterials

  /// Stock disponible (limitado según el modo):
  /// - Con package: stock del bulto/partida
  /// - Con lote (sin package): stock del lote
  /// - Sin lote: stock total del producto
  double? availableStock;

  /// Cantidad original guardada en el movimiento que se está editando.
  /// Se usa en modo edición para sumarla al stock de la API (que ya la descontó)
  /// y evitar que la UI la sobreescriba con 0.
  double originalQuantity = 0;

  // Listas cargadas dinámicamente por ítem
  List<CofiDropdownItem> lots = [];
  List<CofiDropdownItem> packages = [];

  // Controllers de texto
  final TextEditingController quantityController = TextEditingController();
  final TextEditingController quantityGrossController = TextEditingController();
  final TextEditingController costController = TextEditingController();
  final TextEditingController lotNumberController = TextEditingController();
  final TextEditingController packageNumberController = TextEditingController();

  // Focus nodes
  final FocusNode quantityFocusNode = FocusNode();
  final FocusNode lotFocusNode = FocusNode();

  bool lotsLoading = false;
  bool packagesLoading = false;

  MovItem();

  double get quantity =>
      double.tryParse(quantityController.text.replaceAll(',', '.')) ?? 0;

  /// Cantidad bruta (solo rawMaterialIn / ingreso por compra TC).
  /// Si el campo está vacío se interpreta como null (no enviado).
  double? get quantityGross {
    final text = quantityGrossController.text.trim();
    if (text.isEmpty) return null;
    return double.tryParse(text.replaceAll(',', '.'));
  }

  double get cost =>
      double.tryParse(costController.text.replaceAll(',', '.')) ?? 0;

  double get total => quantity * cost;

  /// Retrocompatibilidad: antes se llamaba packageStock
  double? get packageStock => availableStock;
  set packageStock(double? v) => availableStock = v;

  void dispose() {
    quantityController.dispose();
    quantityGrossController.dispose();
    costController.dispose();
    lotNumberController.dispose();
    packageNumberController.dispose();
    quantityFocusNode.dispose();
    lotFocusNode.dispose();
  }
}
