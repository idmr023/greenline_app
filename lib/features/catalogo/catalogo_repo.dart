import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/config.dart';
import 'producto.dart';

// El catálogo se lee de Supabase con la anon key, nunca del backend
// (misma regla que el sitio). Caché en memoria de 60 s y, si falla la red,
// se sirve el último catálogo conocido.
class CatalogoRepo {
  static const _ttl = Duration(seconds: 60);
  static List<Producto>? _cache;
  static DateTime? _cacheTs;

  static Future<List<Producto>> productos({bool forzar = false}) async {
    final vigente =
        _cacheTs != null && DateTime.now().difference(_cacheTs!) < _ttl;
    if (!forzar && _cache != null && vigente) return _cache!;
    if (!Config.supabaseConfigurado) return const [];

    try {
      final filas = await Supabase.instance.client
          .from('vista_productos_web')
          .select()
          .order('created_at', ascending: false);
      _cache = filas.map(Producto.desdeVista).toList();
      _cacheTs = DateTime.now();
    } catch (e, st) {
      debugPrint('CatalogoRepo: error al cargar el catálogo: $e');
      debugPrintStack(stackTrace: st, maxFrames: 5);
      if (_cache == null) rethrow;
    }
    return _cache!;
  }

  static Future<Producto?> porSlug(String slug) async {
    final lista = await productos();
    for (final p in lista) {
      if (p.slug == slug) return p;
    }
    return null;
  }
}
