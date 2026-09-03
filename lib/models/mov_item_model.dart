import 'package:cofigril_app/widgets/input/cofi_dropdown_base.dart';
import 'package:flutter/material.dart';

/// Modelo interno de cada ítem de movimiento.
/// Se mantiene como clase pública para poder ser compartida entre
/// la pantalla principal y el widget de la tabla de ítems.
class MovItem {
  // Valores seleccionados
  int? productId;
  int? lotId;
  String? lotNumber; // para pasar al dialog de paquete
  int? packageId;
  String? unitMeasure;

  /// Stock disponible del bulto seleccionado (solo se carga en egreso/traspaso).
  double? packageStock;

  // Listas cargadas dinámicamente por ítem
  List<CofiDropdownItem> lots = [];
  List<CofiDropdownItem> packages = [];

  // Controllers de texto
  final TextEditingController quantityController = TextEditingController();
  final TextEditingController costController = TextEditingController();
  final TextEditingController lotNumberController = TextEditingController();
  final TextEditingController packageNumberController = TextEditingController();
  
  // Focus nodes
  final FocusNode quantityFocusNode = FocusNode();

  bool lotsLoading = false;
  bool packagesLoading = false;

  MovItem();

  double get quantity =>
      double.tryParse(quantityController.text.replaceAll(',', '.')) ?? 0;

  double get cost =>
      double.tryParse(costController.text.replaceAll(',', '.')) ?? 0;

  double get total => quantity * cost;

  void dispose() {
    quantityController.dispose();
    costController.dispose();
    lotNumberController.dispose();
    packageNumberController.dispose();
    quantityFocusNode.dispose();
  }
}
