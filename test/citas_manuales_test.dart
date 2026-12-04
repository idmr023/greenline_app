import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:greenline_app/features/catalogo/manuales.dart';
import 'package:greenline_app/features/citas/citas_api.dart';

// Contratos con el monorepo (backend/frontend hermanos). Fuera de él se omiten.
const _schemaBackend = '../backend/src/domain/schemas/cita.js';
const _manualesSitio = '../frontend/data/manuales_db.json';

String? _sinArchivo(String ruta) =>
    File(ruta).existsSync() ? null : 'No existe $ruta (fuera del monorepo)';

void main() {
  test(
    'motivos de cita iguales al contrato del backend',
    () {
      final schema = File(_schemaBackend).readAsStringSync();
      final bloque = RegExp(
        r'MOTIVOS_CITA = Object\.freeze\(\[([\s\S]*?)\]\)',
      ).firstMatch(schema)!.group(1)!;
      final backend = RegExp(
        r"'([^']+)'",
      ).allMatches(bloque).map((m) => m.group(1)).toList();
      expect(motivosCita, backend);
    },
    skip: _sinArchivo(_schemaBackend),
  );

  test(
    'la copia de manuales_db.json está al día con el sitio',
    () {
      final sitio = File(_manualesSitio).readAsStringSync();
      final app = File('assets/manuales_db.json').readAsStringSync();
      expect(
        jsonDecode(app),
        jsonDecode(sitio),
        reason: 'Correr npm run sync:mobile',
      );
    },
    skip: _sinArchivo(_manualesSitio),
  );

  test('indiceManuales mapea cada slug a su PDF', () {
    final idx = indiceManuales([
      {
        'file': 'A.pdf',
        'productos': ['moto-a', 'moto-a2'],
      },
      {'file': 'B.pdf'},
    ]);
    expect(idx, {'moto-a': 'A.pdf', 'moto-a2': 'A.pdf'});
  });

  test('fechaIso rellena con ceros', () {
    expect(fechaIso(DateTime(2026, 3, 5)), '2026-03-05');
  });
}
