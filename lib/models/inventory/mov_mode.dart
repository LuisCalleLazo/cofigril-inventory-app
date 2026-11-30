/// Define el modo de operación de un movimiento según
/// la combinación de código de tipo de comprobante y categoría del almacén.
enum MovMode {
  /// TC + rawMaterial → texto libre lote + partida, costo obligatorio
  rawMaterialIn,

  /// TO + rawMaterial → selector lote + partida (dialog), sin costo
  rawMaterialOut,

  /// TA + finishedProduct → texto libre lote + partida, sin costo
  finishedProductOut,

  /// TK + finishedProduct → selector lote + partida (dialog + dropdown), costo
  finishedProductSale,

  /// TC + dyesAndAuxiliaries → selector lote, sin partida, costo
  dyesIn,

  /// TO + dyesAndAuxiliaries → selector lote, sin partida, costo
  dyesOut,

  /// TC + sparePartsAndMaterials → sin lote, sin partida, máquina, costo
  spareIn,

  /// TO + sparePartsAndMaterials → sin lote, sin partida, máquina, sin costo
  spareOut,

  /// Ingreso de desperdicio: producto de materia prima y lote existente.
  wasteIn,

  /// Salida de desperdicio: selección del lote de desperdicio con stock.
  wasteOut,

  /// Combinación no reconocida → oculta la tabla de ítems
  unknown,
}

extension MovModeX on MovMode {
  /// ¿El lote es texto libre (ingreso)?
  bool get isLotFreeText =>
      this == MovMode.rawMaterialIn ||
      this == MovMode.finishedProductOut ||
      this == MovMode.dyesIn;

  /// ¿Incluye lote?
  bool get hasLot =>
      this != MovMode.spareIn &&
      this != MovMode.spareOut &&
      this != MovMode.unknown;

  /// ¿Incluye partida/bulto?
  bool get hasPackage =>
      this == MovMode.rawMaterialIn ||
      this == MovMode.rawMaterialOut ||
      this == MovMode.finishedProductOut ||
      this == MovMode.finishedProductSale;

  /// ¿Incluye columna de costo/precio?
  bool get hasCost =>
      this == MovMode.rawMaterialIn ||
      this == MovMode.finishedProductSale ||
      this == MovMode.dyesIn ||
      this == MovMode.dyesOut ||
      this == MovMode.spareIn ||
      this == MovMode.wasteOut;

  /// ¿Incluye máquina?
  bool get hasMachine => this == MovMode.spareIn || this == MovMode.spareOut;

  /// ¿Usa el diálogo selector (LotPackageSelectorDialog)?
  bool get usesDialog =>
      this == MovMode.finishedProductSale ||
      this == MovMode.rawMaterialOut ||
      this == MovMode.dyesOut ||
      this == MovMode.wasteOut;

  /// ¿La partida se llama "Partida" (vs "Bulto/Partida")?
  bool get packageLabelIsPartida => hasPackage;

  /// ¿Es modo de ingreso (no limita stock)?
  bool get isInMode =>
      this == MovMode.rawMaterialIn ||
      this == MovMode.dyesIn ||
      this == MovMode.spareIn ||
      this == MovMode.wasteIn;

  /// ¿Debe limitar la cantidad al stock disponible?
  bool get limitStock => !isInMode;

  /// Etiqueta amigable del costo / precio
  String get costLabel =>
      hasCost ? (isInMode || this == MovMode.dyesOut ? 'Costo' : 'Precio') : '';
}
