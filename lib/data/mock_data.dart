// lib/infrastructure/data/mock_data.dart
// Datos quemados para la presentación al cliente ASA

// ── Tipos ────────────────────────────────────────────────────────────────────

class MockLocation {
  final String code;
  final String name;
  final String? parentCode;
  MockLocation({required this.code, required this.name, this.parentCode});
}

class MockCategory {
  final String code;
  final String name;
  final String? locationCode;
  MockCategory({required this.code, required this.name, this.locationCode});
}

class MockProduct {
  final String code;
  final String name;
  final String categoryCode;
  final String unit;
  final String locationCode;
  MockProduct({
    required this.code,
    required this.name,
    required this.categoryCode,
    required this.unit,
    required this.locationCode,
  });
}

class MockLot {
  final String id;
  final String productCode;
  final String locationCode;
  final double quantity;
  final double unitCost;
  final String entryDate;
  final String documentType;
  MockLot({
    required this.id,
    required this.productCode,
    required this.locationCode,
    required this.quantity,
    required this.unitCost,
    required this.entryDate,
    required this.documentType,
  });
}

class MockPrice {
  final String productCode;
  final double price1;
  final double price2;
  final double price3;
  final String currency;
  final String since;
  MockPrice({
    required this.productCode,
    required this.price1,
    required this.price2,
    required this.price3,
    required this.currency,
    required this.since,
  });
}

class MockCustomer {
  final String id;
  final String code;
  final String name;
  final String documentType;
  final String documentNumber;
  final String city;
  final String phone;
  final String email;
  final double balance;
  MockCustomer({
    required this.id,
    required this.code,
    required this.name,
    required this.documentType,
    required this.documentNumber,
    required this.city,
    required this.phone,
    required this.email,
    required this.balance,
  });
}

class MockSupplier {
  final String id;
  final String code;
  final String name;
  final String documentNumber;
  final String city;
  final String phone;
  final double payable;
  MockSupplier({
    required this.id,
    required this.code,
    required this.name,
    required this.documentNumber,
    required this.city,
    required this.phone,
    required this.payable,
  });
}

class MockSaleLine {
  final String productCode;
  final String productName;
  final String lotId;
  final double quantity;
  final double unitPrice;

  const MockSaleLine({
    required this.productCode,
    required this.productName,
    required this.lotId,
    required this.quantity,
    required this.unitPrice,
  });
}

class MockSale {
  final String id;
  final String invoiceNumber;
  final String customerId;
  final String customerName;
  final String date;
  final double total;
  final String status;
  final String documentType;
  final List<Map<String, dynamic>> lines;
  MockSale({
    required this.id,
    required this.invoiceNumber,
    required this.customerId,
    required this.customerName,
    required this.date,
    required this.total,
    required this.status,
    required this.documentType,
    required this.lines,
  });
}

class MockPayment {
  final String id;
  final String documentType;
  final String customerName;
  final String date;
  final double amount;
  final String reference;
  MockPayment({
    required this.id,
    required this.documentType,
    required this.customerName,
    required this.date,
    required this.amount,
    required this.reference,
  });
}

class MockPurchase {
  final String id;
  final String docNumber;
  final String supplierId;
  final String supplierName;
  final String date;
  final double total;
  final String status;
  final String documentType;
  final List<Map<String, dynamic>> lines;
  MockPurchase({
    required this.id,
    required this.docNumber,
    required this.supplierId,
    required this.supplierName,
    required this.date,
    required this.total,
    required this.status,
    required this.documentType,
    required this.lines,
  });
}

class MockUser {
  final String id;
  final String name;
  final String email;
  final String role;
  final bool isActive;
  final String contract;
  MockUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.isActive,
    required this.contract,
  });
}

class MockRole {
  final String id;
  final String name;
  final List<String> permissions;
  MockRole({required this.id, required this.name, required this.permissions});
}

class MockEmployee {
  final String id;
  final String fullName;
  final String position;
  final String department;
  final String phone;
  final String email;
  MockEmployee({
    required this.id,
    required this.fullName,
    required this.position,
    required this.department,
    required this.phone,
    required this.email,
  });
}

// ── Datos ─────────────────────────────────────────────────────────────────────

class MockData {
  MockData._();

  // Tipos de documentos
  static const Map<String, String> documentTypes = {
    'TA': 'NOTA DE INGRESO',
    'TB': 'INGRESO P/ SOBRANTES',
    'TD': 'INGRESO P/TRASPASO ENTRE ALMACENES',
    'TK': 'NOTA DE ENTREGA',
    'TL': 'SALIDA P/FALTANTE',
    'TN': 'SALIDA P/TRASPASO ENTRE ALMACENES',
    'PA': 'COBRANZAS',
    'DP': 'DEPOSITOS BANCARIOS',
    'TC': 'INGRESO POR COMPRAS',
    'TO': 'NOTA DE SALIDA',
    'PE': 'PEDIDOS',
    'TM': 'FACTURACION',
  };

  // ── Locaciones ───────────────────────────────────────────────────────────

  static final List<MockLocation> locations = [
    MockLocation(code: '0000', name: 'SIN ALMACEN'),
    MockLocation(code: '0001', name: 'A-MATERIA PRIMA'),
    MockLocation(code: '0002', name: 'A-PRODUCTO TERMINADO'),
    MockLocation(code: '0003', name: 'A-REPUESTOS Y MATERIALES'),
    MockLocation(code: '0004', name: 'A-COLORANTES Y AUXILIARES'),
    MockLocation(code: '0005', name: 'A-DESPERDICIO (1RA. 2DA. 3RA)'),
    MockLocation(code: '0011', name: 'B-MATERIA PRIMA'),
    MockLocation(code: '0012', name: 'B-PRODUCTO TERMINADO'),
    MockLocation(code: '0013', name: 'B-REPUESTOS Y MATERIALES'),
    MockLocation(code: '0014', name: 'B-COLORANTES Y AUXILIARES'),
    MockLocation(code: '0015', name: 'B-DESPERDICIO'),
    MockLocation(code: '0006', name: 'A-AGENCIA JUAN PABLO II PT.'),
    MockLocation(code: '0007', name: 'A-AGENCIA TARAPACA PT.'),
    MockLocation(code: '0021', name: 'A-ALMACÉN PRODUCTO TERMINADO (MAQUILA)'),
    MockLocation(code: '0008', name: 'A-PRODUCCIÓN TINTORERIA'),
    MockLocation(code: '0022', name: 'A-TALLER DE MANTENIMIENTO'),
    MockLocation(code: '0023', name: 'B-MANTENIMIENTO DE MÁQUINAS'),
    MockLocation(code: '0024', name: 'B-TALLER ELÉCTRICO'),
    MockLocation(code: '0009', name: 'A-ALMACEN DESPERDICIO M.P.'),
    MockLocation(code: '0010', name: 'A-ALMACEN PROD.EN PROCESO (MADEJAS)'),
    MockLocation(code: '0025', name: 'A-PRODUCTO TERMINADO (LIQUIDACIÓN)'),
    MockLocation(code: '0026', name: 'A-DESPERDICIO (PRODUCTO TERMINADO)'),
    MockLocation(code: '0099', name: 'B-RECICLAJE (MADEJA)'),
    MockLocation(code: '0027', name: 'A-ALMACEN PARA MUESTRA DE PRODUCTO'),
    MockLocation(code: '0028', name: 'B-ALMACEN MAQUILA'),
    MockLocation(code: '0016', name: 'B-AGENCIA JUAN PABLO II (PT)'),
    MockLocation(code: '0029', name: 'A-ALMACEN OVILLOS'),
  ];

  // ── Categorías ───────────────────────────────────────────────────────────

  static final List<MockCategory> categories = [
    MockCategory(code: '00', name: 'SIN GRUPO'),
    MockCategory(code: '01', name: 'MATERIA PRIMA', locationCode: '0001'),
    MockCategory(code: '02', name: 'PRODUCTO TERMINADO', locationCode: '0002'),
    MockCategory(code: '03', name: 'MATERIALES', locationCode: '0003'),
    MockCategory(code: '04', name: 'COLORANTES', locationCode: '0004'),
    MockCategory(code: '05', name: 'AUXILIARES', locationCode: '0004'),
    MockCategory(
      code: '06',
      name: 'PREPARACION-REPUESTO',
      locationCode: '0003',
    ),
    MockCategory(code: '07', name: 'HILATURA-REPUESTO', locationCode: '0003'),
    MockCategory(code: '08', name: 'DOBLADO-REPUESTO', locationCode: '0003'),
    MockCategory(code: '09', name: 'RETORCIDO-REPUESTO', locationCode: '0003'),
    MockCategory(code: '10', name: 'MADEJADO-REPUESTO', locationCode: '0003'),
    MockCategory(code: '11', name: 'TINTERERIA-REPUESTO', locationCode: '0008'),
    MockCategory(code: '12', name: 'ENCONAO-REPUESTO', locationCode: '0003'),
    MockCategory(
      code: '13',
      name: 'TALLER MANTTO-REPUESTO',
      locationCode: '0022',
    ),
    MockCategory(
      code: '14',
      name: 'REPUESTOS Y ACCESORIOS EN GENERAL',
      locationCode: '0003',
    ),
    MockCategory(
      code: '15',
      name: 'DESPERDICIO, ENVASES Y OTROS',
      locationCode: '0005',
    ),
    MockCategory(code: 'CO', name: 'CONO 2/32', locationCode: '0002'),
    MockCategory(code: '16', name: 'MADEJA', locationCode: '0010'),
  ];

  // ── Productos ─────────────────────────────────────────────────────────────

  static final List<MockProduct> products = [
    MockProduct(
      code: 'MP-001',
      name: 'FIBRA DE ALGODON NATURAL 32/1',
      categoryCode: '01',
      unit: 'KG',
      locationCode: '0001',
    ),
    MockProduct(
      code: 'MP-002',
      name: 'FIBRA ACRILICA BLANCA',
      categoryCode: '01',
      unit: 'KG',
      locationCode: '0001',
    ),
    MockProduct(
      code: 'MP-003',
      name: 'FIBRA DE NYLON 70D',
      categoryCode: '01',
      unit: 'KG',
      locationCode: '0001',
    ),
    MockProduct(
      code: 'PT-001',
      name: 'HILO ALGODON 2/40 CRUDO',
      categoryCode: '02',
      unit: 'KG',
      locationCode: '0002',
    ),
    MockProduct(
      code: 'PT-002',
      name: 'HILO ACRILICO 2/32 BLANCO',
      categoryCode: '02',
      unit: 'KG',
      locationCode: '0002',
    ),
    MockProduct(
      code: 'PT-003',
      name: 'HILO MEZCLA 2/32 COLORES',
      categoryCode: '02',
      unit: 'KG',
      locationCode: '0002',
    ),
    MockProduct(
      code: 'CO-001',
      name: 'CONO 2/32 AZUL MARINO',
      categoryCode: 'CO',
      unit: 'CON',
      locationCode: '0002',
    ),
    MockProduct(
      code: 'CO-002',
      name: 'CONO 2/32 ROJO INTENSO',
      categoryCode: 'CO',
      unit: 'CON',
      locationCode: '0002',
    ),
    MockProduct(
      code: 'MA-001',
      name: 'MADEJA 100% ALGODON NATURAL',
      categoryCode: '16',
      unit: 'KG',
      locationCode: '0010',
    ),
    MockProduct(
      code: 'CL-001',
      name: 'COLORANTE NEGRO REACTIVO 5G',
      categoryCode: '04',
      unit: 'KG',
      locationCode: '0004',
    ),
    MockProduct(
      code: 'CL-002',
      name: 'COLORANTE AZUL MARINO RB-100',
      categoryCode: '04',
      unit: 'KG',
      locationCode: '0004',
    ),
    MockProduct(
      code: 'AX-001',
      name: 'SAL EN ESCAMAS INDUSTRIAL',
      categoryCode: '05',
      unit: 'KG',
      locationCode: '0004',
    ),
    MockProduct(
      code: 'AX-002',
      name: 'SODA CAUSTICA PERLADA',
      categoryCode: '05',
      unit: 'KG',
      locationCode: '0004',
    ),
    MockProduct(
      code: 'RP-001',
      name: 'CORREA TRAPECIAL A-52 HILATURA',
      categoryCode: '07',
      unit: 'PZA',
      locationCode: '0003',
    ),
    MockProduct(
      code: 'RP-002',
      name: 'RODAMIENTO 6205 2RS ENCONADO',
      categoryCode: '12',
      unit: 'PZA',
      locationCode: '0003',
    ),
    MockProduct(
      code: 'DE-001',
      name: 'DESPERDICIO ALGODON 1ERA',
      categoryCode: '15',
      unit: 'KG',
      locationCode: '0005',
    ),
  ];

  // ── Lotes / Stock ─────────────────────────────────────────────────────────

  static final List<MockLot> lots = [
    MockLot(
      id: 'L-0001',
      productCode: 'MP-001',
      locationCode: '0001',
      quantity: 5420.0,
      unitCost: 12.50,
      entryDate: '2026-01-15',
      documentType: 'TC',
    ),
    MockLot(
      id: 'L-0002',
      productCode: 'MP-001',
      locationCode: '0001',
      quantity: 3200.0,
      unitCost: 12.80,
      entryDate: '2026-03-10',
      documentType: 'TC',
    ),
    MockLot(
      id: 'L-0003',
      productCode: 'MP-002',
      locationCode: '0001',
      quantity: 2100.0,
      unitCost: 15.20,
      entryDate: '2026-02-20',
      documentType: 'TC',
    ),
    MockLot(
      id: 'L-0004',
      productCode: 'MP-003',
      locationCode: '0001',
      quantity: 980.0,
      unitCost: 22.00,
      entryDate: '2026-04-05',
      documentType: 'TC',
    ),
    MockLot(
      id: 'L-0005',
      productCode: 'PT-001',
      locationCode: '0002',
      quantity: 1200.0,
      unitCost: 28.50,
      entryDate: '2026-03-25',
      documentType: 'TA',
    ),
    MockLot(
      id: 'L-0006',
      productCode: 'PT-002',
      locationCode: '0002',
      quantity: 890.0,
      unitCost: 31.00,
      entryDate: '2026-04-10',
      documentType: 'TA',
    ),
    MockLot(
      id: 'L-0007',
      productCode: 'PT-003',
      locationCode: '0002',
      quantity: 640.0,
      unitCost: 35.00,
      entryDate: '2026-05-01',
      documentType: 'TA',
    ),
    MockLot(
      id: 'L-0008',
      productCode: 'CO-001',
      locationCode: '0002',
      quantity: 350.0,
      unitCost: 42.00,
      entryDate: '2026-05-15',
      documentType: 'TA',
    ),
    MockLot(
      id: 'L-0009',
      productCode: 'CO-002',
      locationCode: '0002',
      quantity: 280.0,
      unitCost: 44.00,
      entryDate: '2026-06-01',
      documentType: 'TA',
    ),
    MockLot(
      id: 'L-0010',
      productCode: 'MA-001',
      locationCode: '0010',
      quantity: 760.0,
      unitCost: 38.00,
      entryDate: '2026-04-20',
      documentType: 'TA',
    ),
    MockLot(
      id: 'L-0011',
      productCode: 'CL-001',
      locationCode: '0004',
      quantity: 85.0,
      unitCost: 95.00,
      entryDate: '2026-03-01',
      documentType: 'TC',
    ),
    MockLot(
      id: 'L-0012',
      productCode: 'CL-002',
      locationCode: '0004',
      quantity: 120.0,
      unitCost: 88.00,
      entryDate: '2026-04-12',
      documentType: 'TC',
    ),
    MockLot(
      id: 'L-0013',
      productCode: 'AX-001',
      locationCode: '0004',
      quantity: 2400.0,
      unitCost: 2.10,
      entryDate: '2026-02-28',
      documentType: 'TC',
    ),
    MockLot(
      id: 'L-0014',
      productCode: 'AX-002',
      locationCode: '0004',
      quantity: 320.0,
      unitCost: 8.50,
      entryDate: '2026-05-10',
      documentType: 'TC',
    ),
    MockLot(
      id: 'L-0015',
      productCode: 'RP-001',
      locationCode: '0003',
      quantity: 12.0,
      unitCost: 45.00,
      entryDate: '2026-01-20',
      documentType: 'TC',
    ),
    MockLot(
      id: 'L-0016',
      productCode: 'RP-002',
      locationCode: '0003',
      quantity: 24.0,
      unitCost: 35.00,
      entryDate: '2026-03-18',
      documentType: 'TC',
    ),
  ];

  // ── Precios ───────────────────────────────────────────────────────────────

  static final List<MockPrice> prices = [
    MockPrice(
      productCode: 'PT-001',
      price1: 42.00,
      price2: 40.00,
      price3: 38.00,
      currency: 'BOB',
      since: '2026-01-01',
    ),
    MockPrice(
      productCode: 'PT-002',
      price1: 48.00,
      price2: 46.00,
      price3: 44.00,
      currency: 'BOB',
      since: '2026-01-01',
    ),
    MockPrice(
      productCode: 'PT-003',
      price1: 55.00,
      price2: 52.00,
      price3: 50.00,
      currency: 'BOB',
      since: '2026-02-01',
    ),
    MockPrice(
      productCode: 'CO-001',
      price1: 65.00,
      price2: 62.00,
      price3: 60.00,
      currency: 'BOB',
      since: '2026-03-01',
    ),
    MockPrice(
      productCode: 'CO-002',
      price1: 68.00,
      price2: 65.00,
      price3: 62.00,
      currency: 'BOB',
      since: '2026-03-01',
    ),
    MockPrice(
      productCode: 'MA-001',
      price1: 58.00,
      price2: 56.00,
      price3: 54.00,
      currency: 'BOB',
      since: '2026-04-01',
    ),
    MockPrice(
      productCode: 'MP-001',
      price1: 18.00,
      price2: 17.00,
      price3: 16.00,
      currency: 'BOB',
      since: '2026-01-01',
    ),
    MockPrice(
      productCode: 'MP-002',
      price1: 22.00,
      price2: 21.00,
      price3: 20.00,
      currency: 'BOB',
      since: '2026-01-01',
    ),
    MockPrice(
      productCode: 'CL-001',
      price1: 140.00,
      price2: 135.00,
      price3: 130.00,
      currency: 'BOB',
      since: '2026-01-01',
    ),
    MockPrice(
      productCode: 'AX-001',
      price1: 3.50,
      price2: 3.20,
      price3: 3.00,
      currency: 'BOB',
      since: '2026-01-01',
    ),
  ];

  // ── Clientes ──────────────────────────────────────────────────────────────

  static final List<MockCustomer> customers = [
    MockCustomer(
      id: 'CLI-001',
      code: 'C001',
      name: 'TEXTIL ANDINA S.R.L.',
      documentType: 'NIT',
      documentNumber: '1023456789',
      city: 'La Paz',
      phone: '22440101',
      email: 'textil.andina@gmail.com',
      balance: 15200.00,
    ),
    MockCustomer(
      id: 'CLI-002',
      code: 'C002',
      name: 'CONFECCIONES BOLIVIA S.A.',
      documentType: 'NIT',
      documentNumber: '2034567890',
      city: 'Cochabamba',
      phone: '44220202',
      email: 'conf.bolivia@hotmail.com',
      balance: 8750.00,
    ),
    MockCustomer(
      id: 'CLI-003',
      code: 'C003',
      name: 'DISTRIBUIDORA ANDES',
      documentType: 'NIT',
      documentNumber: '3045678901',
      city: 'La Paz',
      phone: '22330303',
      email: 'dist.andes@gmail.com',
      balance: 0.00,
    ),
    MockCustomer(
      id: 'CLI-004',
      code: 'C004',
      name: 'ALMACENES NORTE S.R.L.',
      documentType: 'NIT',
      documentNumber: '4056789012',
      city: 'El Alto',
      phone: '23440404',
      email: 'almacenesnorte@empresa.bo',
      balance: 32400.00,
    ),
    MockCustomer(
      id: 'CLI-005',
      code: 'C005',
      name: 'JUAN CARLOS MAMANI QUISPE',
      documentType: 'CI',
      documentNumber: '7654321',
      city: 'La Paz',
      phone: '71234567',
      email: 'jcmamani@gmail.com',
      balance: 2100.00,
    ),
    MockCustomer(
      id: 'CLI-006',
      code: 'C006',
      name: 'INDUSTRIAS PACEÑAS S.A.',
      documentType: 'NIT',
      documentNumber: '5067890123',
      city: 'La Paz',
      phone: '22550505',
      email: 'ind.pacenas@empresa.bo',
      balance: 0.00,
    ),
    MockCustomer(
      id: 'CLI-007',
      code: 'C007',
      name: 'EXPORTEX BOLIVIA LTDA.',
      documentType: 'NIT',
      documentNumber: '6078901234',
      city: 'Santa Cruz',
      phone: '33660606',
      email: 'exportex@empresa.bo',
      balance: 18900.00,
    ),
  ];

  // ── Proveedores ───────────────────────────────────────────────────────────

  static final List<MockSupplier> suppliers = [
    MockSupplier(
      id: 'PRV-001',
      code: 'P001',
      name: 'IMPORTADORA TEXTIL DEL NORTE S.A.',
      documentNumber: '1122334455',
      city: 'La Paz',
      phone: '22110101',
      payable: 45000.00,
    ),
    MockSupplier(
      id: 'PRV-002',
      code: 'P002',
      name: 'QUIMICA INDUSTRIAL BOLIVIANA',
      documentNumber: '2233445566',
      city: 'Cochabamba',
      phone: '44220202',
      payable: 12800.00,
    ),
    MockSupplier(
      id: 'PRV-003',
      code: 'P003',
      name: 'REPUESTOS Y MAQUINARIA S.R.L.',
      documentNumber: '3344556677',
      city: 'La Paz',
      phone: '22330303',
      payable: 0.00,
    ),
    MockSupplier(
      id: 'PRV-004',
      code: 'P004',
      name: 'FIBRAS NATURALES DEL SUR',
      documentNumber: '4455667788',
      city: 'Oruro',
      phone: '52440404',
      payable: 28500.00,
    ),
    MockSupplier(
      id: 'PRV-005',
      code: 'P005',
      name: 'COLORANTES Y AUXILIARES S.A.C.',
      documentNumber: '5566778899',
      city: 'Buenos Aires',
      phone: '+54112345678',
      payable: 0.00,
    ),
  ];

  // ── Ventas ────────────────────────────────────────────────────────────────

  static final List<MockSale> sales = [
    MockSale(
      id: 'VTA-001',
      invoiceNumber: 'TM-2026-0001',
      customerId: 'CLI-001',
      customerName: 'TEXTIL ANDINA S.R.L.',
      date: '2026-07-05',
      total: 12600.00,
      status: 'COBRADA',
      documentType: 'TM',
      lines: [
        {
          'productCode': 'PT-001',
          'productName': 'HILO ALGODON 2/40 CRUDO',
          'lotId': 'L-0005',
          'quantity': 200.0,
          'unitPrice': 42.00,
        },
        {
          'productCode': 'PT-002',
          'productName': 'HILO ACRILICO 2/32 BLANCO',
          'lotId': 'L-0006',
          'quantity': 100.0,
          'unitPrice': 48.00,
        },
      ],
    ),
    MockSale(
      id: 'VTA-002',
      invoiceNumber: 'TM-2026-0002',
      customerId: 'CLI-004',
      customerName: 'ALMACENES NORTE S.R.L.',
      date: '2026-07-08',
      total: 21840.00,
      status: 'PENDIENTE',
      documentType: 'TM',
      lines: [
        {
          'productCode': 'CO-001',
          'productName': 'CONO 2/32 AZUL MARINO',
          'lotId': 'L-0008',
          'quantity': 180.0,
          'unitPrice': 65.00,
        },
        {
          'productCode': 'CO-002',
          'productName': 'CONO 2/32 ROJO INTENSO',
          'lotId': 'L-0009',
          'quantity': 120.0,
          'unitPrice': 68.00,
        },
      ],
    ),
    MockSale(
      id: 'VTA-003',
      invoiceNumber: 'TM-2026-0003',
      customerId: 'CLI-007',
      customerName: 'EXPORTEX BOLIVIA LTDA.',
      date: '2026-07-10',
      total: 44080.00,
      status: 'PENDIENTE',
      documentType: 'TM',
      lines: [
        {
          'productCode': 'PT-001',
          'productName': 'HILO ALGODON 2/40 CRUDO',
          'lotId': 'L-0005',
          'quantity': 500.0,
          'unitPrice': 42.00,
        },
        {
          'productCode': 'MA-001',
          'productName': 'MADEJA 100% ALGODON NATURAL',
          'lotId': 'L-0010',
          'quantity': 320.0,
          'unitPrice': 58.00,
        },
      ],
    ),
    MockSale(
      id: 'VTA-004',
      invoiceNumber: 'PE-2026-0001',
      customerId: 'CLI-002',
      customerName: 'CONFECCIONES BOLIVIA S.A.',
      date: '2026-07-12',
      total: 8750.00,
      status: 'EN PROCESO',
      documentType: 'PE',
      lines: [
        {
          'productCode': 'PT-003',
          'productName': 'HILO MEZCLA 2/32 COLORES',
          'lotId': 'L-0007',
          'quantity': 140.0,
          'unitPrice': 55.00,
        },
        {
          'productCode': 'CO-001',
          'productName': 'CONO 2/32 AZUL MARINO',
          'lotId': 'L-0008',
          'quantity': 25.0,
          'unitPrice': 65.00,
        },
      ],
    ),
    MockSale(
      id: 'VTA-005',
      invoiceNumber: 'TM-2026-0004',
      customerId: 'CLI-005',
      customerName: 'JUAN CARLOS MAMANI QUISPE',
      date: '2026-07-15',
      total: 3780.00,
      status: 'COBRADA',
      documentType: 'TM',
      lines: [
        {
          'productCode': 'PT-002',
          'productName': 'HILO ACRILICO 2/32 BLANCO',
          'lotId': 'L-0006',
          'quantity': 45.0,
          'unitPrice': 48.00,
        },
        {
          'productCode': 'MA-001',
          'productName': 'MADEJA 100% ALGODON NATURAL',
          'lotId': 'L-0010',
          'quantity': 55.0,
          'unitPrice': 58.00,
        },
      ],
    ),
  ];

  // ── Pagos ─────────────────────────────────────────────────────────────────

  static final List<MockPayment> payments = [
    MockPayment(
      id: 'PAG-001',
      documentType: 'PA',
      customerName: 'TEXTIL ANDINA S.R.L.',
      date: '2026-07-06',
      amount: 12600.00,
      reference: 'CHQ-00145',
    ),
    MockPayment(
      id: 'PAG-002',
      documentType: 'DP',
      customerName: 'EXPORTEX BOLIVIA LTDA.',
      date: '2026-07-11',
      amount: 25000.00,
      reference: 'DEP-BANCO-0912',
    ),
    MockPayment(
      id: 'PAG-003',
      documentType: 'PA',
      customerName: 'JUAN CARLOS MAMANI QUISPE',
      date: '2026-07-16',
      amount: 3780.00,
      reference: 'EFT-00321',
    ),
    MockPayment(
      id: 'PAG-004',
      documentType: 'DP',
      customerName: 'ALMACENES NORTE S.R.L.',
      date: '2026-07-09',
      amount: 10000.00,
      reference: 'DEP-BANCO-0913',
    ),
  ];

  // ── Compras ───────────────────────────────────────────────────────────────

  static final List<MockPurchase> purchases = [
    MockPurchase(
      id: 'CMP-001',
      docNumber: 'TC-2026-0001',
      supplierId: 'PRV-001',
      supplierName: 'IMPORTADORA TEXTIL DEL NORTE S.A.',
      date: '2026-06-15',
      total: 95200.00,
      status: 'PAGADA',
      documentType: 'TC',
      lines: [
        {
          'productCode': 'MP-001',
          'productName': 'FIBRA DE ALGODON NATURAL 32/1',
          'lotId': 'L-0001',
          'quantity': 5420.0,
          'unitCost': 12.50,
        },
        {
          'productCode': 'MP-002',
          'productName': 'FIBRA ACRILICA BLANCA',
          'lotId': 'L-0003',
          'quantity': 2100.0,
          'unitCost': 15.20,
        },
      ],
    ),
    MockPurchase(
      id: 'CMP-002',
      docNumber: 'TC-2026-0002',
      supplierId: 'PRV-002',
      supplierName: 'QUIMICA INDUSTRIAL BOLIVIANA',
      date: '2026-07-01',
      total: 15870.00,
      status: 'PENDIENTE',
      documentType: 'TC',
      lines: [
        {
          'productCode': 'CL-001',
          'productName': 'COLORANTE NEGRO REACTIVO 5G',
          'lotId': 'L-0011',
          'quantity': 85.0,
          'unitCost': 95.00,
        },
        {
          'productCode': 'CL-002',
          'productName': 'COLORANTE AZUL MARINO RB-100',
          'lotId': 'L-0012',
          'quantity': 120.0,
          'unitCost': 88.00,
        },
        {
          'productCode': 'AX-001',
          'productName': 'SAL EN ESCAMAS INDUSTRIAL',
          'lotId': 'L-0013',
          'quantity': 2400.0,
          'unitCost': 2.10,
        },
      ],
    ),
    MockPurchase(
      id: 'CMP-003',
      docNumber: 'TC-2026-0003',
      supplierId: 'PRV-004',
      supplierName: 'FIBRAS NATURALES DEL SUR',
      date: '2026-07-10',
      total: 41000.00,
      status: 'RECIBIDA',
      documentType: 'TC',
      lines: [
        {
          'productCode': 'MP-001',
          'productName': 'FIBRA DE ALGODON NATURAL 32/1',
          'lotId': 'L-0002',
          'quantity': 3200.0,
          'unitCost': 12.80,
        },
      ],
    ),
  ];

  // ── Usuarios ──────────────────────────────────────────────────────────────

  static final List<MockUser> users = [
    MockUser(
      id: 'USR-001',
      name: 'Luis Alberto Flores Mamani',
      email: 'lflores@asa.bo',
      role: 'Administrador',
      isActive: true,
      contract: 'C-2024-001',
    ),
    MockUser(
      id: 'USR-002',
      name: 'María Elena Quispe Condori',
      email: 'mquispe@asa.bo',
      role: 'Vendedor',
      isActive: true,
      contract: 'C-2024-002',
    ),
    MockUser(
      id: 'USR-003',
      name: 'Roberto Carlos Mamani Apaza',
      email: 'rmamani@asa.bo',
      role: 'Almacenero',
      isActive: true,
      contract: 'C-2024-003',
    ),
    MockUser(
      id: 'USR-004',
      name: 'Carmen Rosa Chura López',
      email: 'cchura@asa.bo',
      role: 'Contador',
      isActive: false,
      contract: 'C-2023-004',
    ),
    MockUser(
      id: 'USR-005',
      name: 'Jorge Enrique Villca Ticona',
      email: 'jvillca@asa.bo',
      role: 'Vendedor',
      isActive: true,
      contract: 'C-2025-005',
    ),
  ];

  // ── Roles ─────────────────────────────────────────────────────────────────

  static final List<MockRole> roles = [
    MockRole(
      id: 'ROL-001',
      name: 'Administrador',
      permissions: [
        'Ventas',
        'Compras',
        'Inventario',
        'Productos',
        'Organizaciones',
        'Usuarios',
        'Reportes',
        'Configuración',
      ],
    ),
    MockRole(
      id: 'ROL-002',
      name: 'Vendedor',
      permissions: ['Ventas', 'Productos', 'Organizaciones'],
    ),
    MockRole(
      id: 'ROL-003',
      name: 'Almacenero',
      permissions: ['Inventario', 'Productos', 'Compras'],
    ),
    MockRole(
      id: 'ROL-004',
      name: 'Contador',
      permissions: ['Ventas', 'Compras', 'Reportes', 'Organizaciones'],
    ),
  ];

  // ── Empleados ─────────────────────────────────────────────────────────────

  static final List<MockEmployee> employees = [
    MockEmployee(
      id: 'EMP-001',
      fullName: 'Luis Alberto Flores Mamani',
      position: 'Gerente General',
      department: 'Gerencia',
      phone: '71234501',
      email: 'lflores@asa.bo',
    ),
    MockEmployee(
      id: 'EMP-002',
      fullName: 'María Elena Quispe Condori',
      position: 'Ejecutiva de Ventas',
      department: 'Ventas',
      phone: '71234502',
      email: 'mquispe@asa.bo',
    ),
    MockEmployee(
      id: 'EMP-003',
      fullName: 'Roberto Carlos Mamani Apaza',
      position: 'Jefe de Almacén',
      department: 'Almacén',
      phone: '71234503',
      email: 'rmamani@asa.bo',
    ),
    MockEmployee(
      id: 'EMP-004',
      fullName: 'Carmen Rosa Chura López',
      position: 'Contadora',
      department: 'Contabilidad',
      phone: '71234504',
      email: 'cchura@asa.bo',
    ),
    MockEmployee(
      id: 'EMP-005',
      fullName: 'Jorge Enrique Villca Ticona',
      position: 'Vendedor',
      department: 'Ventas',
      phone: '71234505',
      email: 'jvillca@asa.bo',
    ),
    MockEmployee(
      id: 'EMP-006',
      fullName: 'Ana Patricia Condori Ticona',
      position: 'Operaria Telares',
      department: 'Producción',
      phone: '71234506',
      email: 'acondori@asa.bo',
    ),
    MockEmployee(
      id: 'EMP-007',
      fullName: 'Pedro Antonio Cruz Apaza',
      position: 'Técnico Mantenimiento',
      department: 'Mantenimiento',
      phone: '71234507',
      email: 'pcruz@asa.bo',
    ),
  ];

  // ── Helpers ───────────────────────────────────────────────────────────────

  static String getLocationName(String code) {
    return locations
        .firstWhere(
          (l) => l.code == code,
          orElse: () => MockLocation(code: code, name: code),
        )
        .name;
  }

  static String getCategoryName(String code) {
    return categories
        .firstWhere(
          (c) => c.code == code,
          orElse: () => MockCategory(code: code, name: code),
        )
        .name;
  }

  static String getProductName(String code) {
    return products
        .firstWhere(
          (p) => p.code == code,
          orElse: () => MockProduct(
            code: code,
            name: code,
            categoryCode: '',
            unit: '',
            locationCode: '',
          ),
        )
        .name;
  }

  static double getTotalStock(String productCode) {
    return lots
        .where((l) => l.productCode == productCode)
        .fold(0.0, (sum, l) => sum + l.quantity);
  }

  static List<MockLot> getLotsForProduct(String productCode) {
    return lots
        .where((l) => l.productCode == productCode && l.quantity > 0)
        .toList();
  }
}
