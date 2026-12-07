import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

// Sin login de clientes todavía: la app recuerda los tokens de gestión de
// las citas agendadas desde este teléfono (GET /api/citas/:token).
class MisCitasStore {
  static const _clave = 'mis_citas_tokens';
  static const _storage = FlutterSecureStorage();

  static Future<List<String>> tokens() async {
    final raw = await _storage.read(key: _clave);
    if (raw == null) return [];
    return (jsonDecode(raw) as List).cast<String>();
  }

  static Future<void> agregar(String token) async {
    final t = await tokens();
    if (t.contains(token)) return;
    await _storage.write(key: _clave, value: jsonEncode([token, ...t]));
  }

  static Future<void> quitar(String token) async {
    final t = await tokens()
      ..remove(token);
    await _storage.write(key: _clave, value: jsonEncode(t));
  }
}
