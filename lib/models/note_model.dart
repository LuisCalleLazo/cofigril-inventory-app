// lib/models/note_model.dart
class NoteModel {
  final String id;
  final String tipo;
  final String numero;
  final String cliente;
  final String fecha;
  final double total;
  final List<NoteItem> items;

  NoteModel({
    required this.id,
    required this.tipo,
    required this.numero,
    required this.cliente,
    required this.fecha,
    required this.total,
    required this.items,
  });

  // Método para crear desde mapa (si la API devolviera JSON)
  factory NoteModel.fromJson(Map<String, dynamic> json) {
    return NoteModel(
      id: json['id'] ?? '',
      tipo: json['tipo'] ?? '',
      numero: json['numero'] ?? '',
      cliente: json['cliente'] ?? '',
      fecha: json['fecha'] ?? '',
      total: (json['total'] ?? 0).toDouble(),
      items: (json['items'] as List?)
              ?.map((e) => NoteItem.fromJson(e))
              .toList() ??
          [],
    );
  }
}

class NoteItem {
  final String producto;
  final String lote;
  final String partida;
  final double kgLlevados;
  final double precioUnitario;
  final double subtotal;

  NoteItem({
    required this.producto,
    required this.lote,
    required this.partida,
    required this.kgLlevados,
    required this.precioUnitario,
    required this.subtotal,
  });

  factory NoteItem.fromJson(Map<String, dynamic> json) {
    return NoteItem(
      producto: json['producto'] ?? '',
      lote: json['lote'] ?? '',
      partida: json['partida'] ?? '',
      kgLlevados: (json['kgLlevados'] ?? 0).toDouble(),
      precioUnitario: (json['precioUnitario'] ?? 0).toDouble(),
      subtotal: (json['subtotal'] ?? 0).toDouble(),
    );
  }
}

// Datos mock para mostrar mientras se carga
class MockNoteData {
  static List<NoteModel> getNotes() {
    return [
      NoteModel(
        id: '1',
        tipo: 'Venta',
        numero: 'NV-000452',
        cliente: 'Distribuidora Textil Santa Cruz S.R.L.',
        fecha: '25/07/2026',
        total: 1274.25,
        items: [
          NoteItem(
            producto: 'Hilado Acrílico 2/28',
            lote: 'L-2026-014',
            partida: 'P-0891',
            kgLlevados: 120.50,
            precioUnitario: 8.50,
            subtotal: 1024.25,
          ),
          NoteItem(
            producto: 'Hilado de Algodón 20/1',
            lote: 'L-2026-009',
            partida: 'P-0745',
            kgLlevados: 85.00,
            precioUnitario: 12.00,
            subtotal: 1020.00,
          ),
        ],
      ),
      NoteModel(
        id: '2',
        tipo: 'Compra',
        numero: 'NC-000318',
        cliente: 'Proveedor Agroindustrial El Trigal',
        fecha: '24/07/2026',
        total: 113.80,
        items: [
          NoteItem(
            producto: 'Fibra Acrílica',
            lote: 'L-2026-101',
            partida: 'P-1203',
            kgLlevados: 500.00,
            precioUnitario: 3.20,
            subtotal: 1600.00,
          ),
          NoteItem(
            producto: 'Fibra de Algodón',
            lote: 'L-2026-098',
            partida: 'P-1187',
            kgLlevados: 350.40,
            precioUnitario: 4.75,
            subtotal: 1664.40,
          ),
        ],
      ),
      NoteModel(
        id: '3',
        tipo: 'Ingreso',
        numero: 'NI-000129',
        cliente: 'Almacén Central - Sucursal El Alto',
        fecha: '23/07/2026',
        total: 2455.25,
        items: [
          NoteItem(
            producto: 'Hilado Acrílico 2/28',
            lote: 'L-2026-055',
            partida: 'P-0621',
            kgLlevados: 300.00,
            precioUnitario: 2.10,
            subtotal: 630.00,
          ),
          NoteItem(
            producto: 'Hilado de Algodón 20/1',
            lote: 'L-2026-060',
            partida: 'P-0688',
            kgLlevados: 180.00,
            precioUnitario: 9.40,
            subtotal: 1692.00,
          ),
        ],
      ),
      NoteModel(
        id: '4',
        tipo: 'Salida',
        numero: 'NS-000087',
        cliente: 'Sucursal El Alto - Punto de Venta 3',
        fecha: '22/07/2026',
        total: 955.00,
        items: [
          NoteItem(
            producto: 'Hilado de Algodón 20/1',
            lote: 'L-2026-030',
            partida: 'P-0410',
            kgLlevados: 140.00,
            precioUnitario: 6.80,
            subtotal: 952.00,
          ),
          NoteItem(
            producto: 'Hilado Acrílico 2/28',
            lote: 'L-2026-033',
            partida: 'P-0422',
            kgLlevados: 220.00,
            precioUnitario: 1.25,
            subtotal: 275.00,
          ),
        ],
      ),
      NoteModel(
        id: '5',
        tipo: 'Traspaso',
        numero: 'NT-000056',
        cliente: 'Traspaso a Almacén La Paz',
        fecha: '21/07/2026',
        total: 873.20,
        items: [
          NoteItem(
            producto: 'Hilado Acrílico 2/28',
            lote: 'L-2026-045',
            partida: 'P-0721',
            kgLlevados: 180.00,
            precioUnitario: 7.50,
            subtotal: 1350.00,
          ),
          NoteItem(
            producto: 'Hilado de Algodón 20/1',
            lote: 'L-2026-048',
            partida: 'P-0733',
            kgLlevados: 250.00,
            precioUnitario: 11.20,
            subtotal: 2800.00,
          ),
        ],
      ),
    ];
  }
}