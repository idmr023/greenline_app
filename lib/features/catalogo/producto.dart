import '../../core/config.dart';

// Port de adaptarVista() de frontend/lib/productos.js. Si cambia la vista
// vista_productos_web o esa función, revisar este archivo y sus tests.
// Pendiente: la preventa (backend/src/domain/preventa.js) no está portada.

const categorias = [
  'VMP',
  'Scooters',
  'Motos Eléctricas',
  'Trimotos Eléctricas',
  'Cargueros',
  'Cuatrimotos',
];

class Imagen {
  const Imagen({required this.src, this.color});
  final String src;
  final String? color;
}

class Producto {
  const Producto({
    required this.id,
    required this.nombre,
    required this.slug,
    this.descripcion,
    this.categoria,
    this.precioActual,
    this.precioOriginal,
    this.bateria,
    this.motor,
    this.imagenes = const [],
    this.colores = const [],
    this.ficha = const {},
    this.manualPdf,
  });

  final String id;
  final String nombre;
  final String slug;
  final String? descripcion;
  final String? categoria;
  final num? precioActual;
  final num? precioOriginal;
  final String? bateria;
  final String? motor;
  final List<Imagen> imagenes;
  final List<String> colores;
  final Map<String, dynamic> ficha;
  final String? manualPdf;

  String? get imagenPrincipal => imagenes.isEmpty ? null : imagenes.first.src;

  factory Producto.desdeVista(Map<String, dynamic> v) {
    final ficha = (v['ficha_tecnica'] as Map?)?.cast<String, dynamic>() ?? {};

    final colores = ((v['colores_detalle'] as List?) ?? [])
        .cast<Map>()
        .map((c) => c.cast<String, dynamic>())
        .toList();
    final ocultos = colores
        .where((c) => c['visible'] == false)
        .map((c) => normalizarTexto(c['nombre']))
        .toSet();

    final imagenes = ((v['imagenes'] as List?) ?? [])
        .cast<Map>()
        .where((i) => i['src'] != null)
        .where(
          (i) =>
              i['color'] == null ||
              !ocultos.contains(normalizarTexto(i['color'])),
        )
        .map(
          (i) => Imagen(
            src: Config.urlAbsoluta(i['src'] as String),
            color: i['color'] as String?,
          ),
        )
        .toList();

    final nombre = (v['nombre'] ?? '') as String;
    return Producto(
      id: '${v['id']}',
      nombre: nombre,
      slug: (v['slug'] as String?) ?? slugify(nombre),
      descripcion: v['descripcion'] as String?,
      categoria: v['categoria'] as String?,
      precioActual: v['precio_actual'] as num?,
      precioOriginal: v['precio_original'] as num?,
      bateria: ficha['tipo_bateria'] as String?,
      motor: ficha['potencia_motor']?.toString(),
      imagenes: imagenes,
      colores: colores
          .where((c) => c['visible'] != false)
          .map((c) => c['nombre'] as String)
          .toList(),
      ficha: ficha,
      manualPdf: v['manual_pdf'] as String?,
    );
  }
}

// Minúsculas, sin acentos y sin signos: "TC2-160" y "tc2 160" coinciden.
String normalizarTexto(Object? texto) {
  const conAcento = 'áàäâéèëêíìïîóòöôúùüûñ';
  const sinAcento = 'aaaaeeeeiiiioooouuuun';
  final buf = StringBuffer();
  for (final ch in '${texto ?? ''}'.toLowerCase().split('')) {
    final i = conAcento.indexOf(ch);
    buf.write(i >= 0 ? sinAcento[i] : ch);
  }
  return buf.toString().replaceAll(RegExp(r'[^a-z0-9]+'), ' ').trim();
}

String slugify(String texto) => normalizarTexto(texto).replaceAll(' ', '-');

// Todas las palabras de la consulta deben aparecer en nombre, categoría,
// motor, batería o descripción (igual que buscarLocal del sitio).
List<Producto> buscarLocal(List<Producto> productos, String q) {
  final palabras = normalizarTexto(q).split(' ').where((w) => w.isNotEmpty);
  if (palabras.isEmpty) return productos;
  return productos.where((p) {
    final texto = normalizarTexto(
      [
        p.nombre,
        p.categoria,
        p.motor,
        p.bateria,
        p.descripcion,
      ].whereType<String>().join(' '),
    );
    return palabras.every(texto.contains);
  }).toList();
}

// SOAT/Placa se muestran como "Sí"/"No"/"Consultar", nunca como booleanos.
String siNoConsultar(Object? valor) {
  if (valor == true) return 'Sí';
  if (valor == false) return 'No';
  final s = '${valor ?? ''}'.trim();
  return s.isEmpty ? 'Consultar' : s;
}
