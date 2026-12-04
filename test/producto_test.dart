import 'package:flutter_test/flutter_test.dart';
import 'package:greenline_app/features/catalogo/producto.dart';

void main() {
  group('Producto.desdeVista', () {
    final vista = {
      'id': 7,
      'nombre': 'Moto Eléctrica TC2-160',
      'slug': null,
      'precio_actual': 5990,
      'categoria': 'Cargueros',
      'ficha_tecnica': {'tipo_bateria': 'Litio', 'potencia_motor': '1500W'},
      'colores_detalle': [
        {'nombre': 'Rojo', 'visible': true},
        {'nombre': 'Azul', 'visible': false},
      ],
      'imagenes': [
        {'src': '/assets/imagenes/tc2-rojo.webp', 'color': 'Rojo'},
        {'src': '/assets/imagenes/tc2-azul.webp', 'color': 'Azul'},
        {'src': 'https://cdn.example/x.webp', 'color': null},
      ],
    };

    test('oculta imágenes y colores no visibles', () {
      final p = Producto.desdeVista(vista);
      expect(p.colores, ['Rojo']);
      expect(p.imagenes.map((i) => i.color), ['Rojo', null]);
    });

    test('rutas relativas pasan a URL absoluta del sitio', () {
      final p = Producto.desdeVista(vista);
      expect(
        p.imagenes.first.src,
        'https://www.glperu.com/assets/imagenes/tc2-rojo.webp',
      );
      expect(p.imagenes.last.src, 'https://cdn.example/x.webp');
    });

    test('sin slug se deriva del nombre', () {
      expect(Producto.desdeVista(vista).slug, 'moto-electrica-tc2-160');
    });

    test('batería y motor salen de la ficha', () {
      final p = Producto.desdeVista(vista);
      expect(p.bateria, 'Litio');
      expect(p.motor, '1500W');
    });
  });

  test('buscarLocal: todas las palabras, sin acentos ni signos', () {
    final ps = [
      Producto.desdeVista({
        'id': 1,
        'nombre': 'TC2-160',
        'categoria': 'Cargueros',
      }),
      Producto.desdeVista({'id': 2, 'nombre': 'S11', 'categoria': 'VMP'}),
    ];
    expect(buscarLocal(ps, 'tc2 160').map((p) => p.nombre), ['TC2-160']);
    expect(buscarLocal(ps, 'carguéros').length, 1);
    expect(buscarLocal(ps, '').length, 2);
  });

  test('siNoConsultar nunca devuelve booleanos crudos', () {
    expect(siNoConsultar(true), 'Sí');
    expect(siNoConsultar(false), 'No');
    expect(siNoConsultar(null), 'Consultar');
    expect(siNoConsultar('Consultar'), 'Consultar');
  });
}
