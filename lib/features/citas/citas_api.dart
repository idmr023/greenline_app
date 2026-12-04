import '../../core/api_client.dart';

// Copia del contrato de backend/src/domain/schemas/cita.js (MOTIVOS_CITA,
// COSTO_MOTIVO). Si cambia allí, cambiar aquí: el backend rechaza motivos
// que no estén en su catálogo.
const motivosCita = [
  'Revisión general',
  'Mantenimiento preventivo',
  'Diagnóstico de la batería',
  'Cambio de repuesto',
  'Reparación eléctrica',
];
const motivoRevisionGratuita = 'Revisión general';

String costoMotivo(String motivo) => motivo == motivoRevisionGratuita
    ? 'Sin costo (2 primeras revisiones, hasta 6 meses de la compra)'
    : 'Con costo';

class TiendaCita {
  TiendaCita(this.id, this.nombre, this.direccion);
  final String id;
  final String nombre;
  final String? direccion;
}

class DiaCita {
  DiaCita(this.fecha, this.libres);
  final String fecha; // AAAA-MM-DD
  final int libres;
}

String fechaIso(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

class CitasApi {
  CitasApi([ApiClient? api]) : _api = api ?? ApiClient();
  final ApiClient _api;

  Future<List<TiendaCita>> tiendas() async {
    final r = await _api.get('/citas/tiendas') as Map<String, dynamic>;
    return (r['tiendas'] as List)
        .cast<Map<String, dynamic>>()
        .map(
          (t) => TiendaCita(
            t['id'] as String,
            t['name'] as String,
            t['address'] as String?,
          ),
        )
        .toList();
  }

  Future<List<DiaCita>> disponibilidad(
    String tiendaId,
    DateTime desde, {
    int dias = 14,
  }) async {
    final hasta = desde.add(Duration(days: dias - 1));
    final r =
        await _api.get(
              '/citas/disponibilidad?tiendaId=$tiendaId&desde=${fechaIso(desde)}&hasta=${fechaIso(hasta)}',
            )
            as Map<String, dynamic>;
    return (r['dias'] as List)
        .cast<Map<String, dynamic>>()
        .map((d) => DiaCita(d['fecha'] as String, (d['libres'] as num).toInt()))
        .toList();
  }

  /// Devuelve el token de gestión de la cita.
  Future<String> crear(Map<String, dynamic> datos) async {
    final r =
        await _api.post('/citas', {...datos, 'canalOrigen': 'app'})
            as Map<String, dynamic>;
    return r['token'] as String;
  }
}
