import 'package:cofigril_app/widgets/input/cofi_dropdown_base.dart';

enum ProductCategoryEnum {
  finishedProduct,
  rawMaterial,
  waste,
  sparePartsAndMaterials,
  dyesAndAuxiliaries,
}

const inventoryCategory = [
  CofiDropdownItem(id: 0, label: "PRODUCTO TERMINADO"),
  CofiDropdownItem(id: 1, label: "MATERIA PRIMA"),
  CofiDropdownItem(id: 3, label: "REPUESTOS Y MATERIALES"),
  CofiDropdownItem(id: 4, label: "COLORES Y AUXILIARES"),
];
