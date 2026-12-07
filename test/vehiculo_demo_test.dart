import 'package:flutter_test/flutter_test.dart';
import 'package:greenline_app/features/vehiculo/vehiculo_demo.dart';

void main() {
  VehiculoDemo nuevo() => VehiculoDemo(lecturaLlave: Duration.zero);

  test('empieza apagado y bloqueado', () {
    final v = nuevo();
    expect(v.contacto, Contacto.apagado);
    expect(v.bloqueado, isTrue);
  });

  test('la llave da contacto, desbloquea y luego apaga', () async {
    final v = nuevo();
    expect(await v.acercarLlave(), isTrue);
    expect(v.encendido, isTrue);
    expect(v.bloqueado, isFalse);

    expect(await v.acercarLlave(), isTrue);
    expect(v.contacto, Contacto.apagado);
  });

  test('ignora la llave mientras lee', () async {
    final v = nuevo();
    final primera = v.acercarLlave();
    expect(v.contacto, Contacto.leyendoLlave);
    expect(await v.acercarLlave(), isFalse);
    await primera;
    expect(v.encendido, isTrue);
  });

  test('no enciende con batería muy baja', () async {
    final v = nuevo()..bateria = 5;
    expect(await v.acercarLlave(), isFalse);
    expect(v.contacto, Contacto.apagado);
  });

  test('solo bloquea con el contacto apagado', () async {
    final v = nuevo();
    await v.acercarLlave();
    expect(v.alternarBloqueo(), isFalse);
    await v.acercarLlave();
    expect(v.alternarBloqueo(), isTrue);
    expect(v.bloqueado, isTrue);
  });

  test('autonomía proporcional a la batería', () {
    final v = nuevo()..bateria = 50;
    expect(v.autonomiaKm, 55);
  });

  test('actualizarUbicacion usa el reloj', () {
    final ahora = DateTime(2026, 12, 7, 10);
    final v = VehiculoDemo(lecturaLlave: Duration.zero, reloj: () => ahora);
    v.actualizarUbicacion();
    expect(v.ubicacion.actualizado, ahora);
  });

  test('haceCuanto', () {
    final b = DateTime(2026, 12, 7, 10);
    expect(
      haceCuanto(b, b.add(const Duration(seconds: 20))),
      'hace un momento',
    );
    expect(haceCuanto(b, b.add(const Duration(minutes: 5))), 'hace 5 min');
    expect(haceCuanto(b, b.add(const Duration(hours: 3))), 'hace 3 h');
    expect(haceCuanto(b, b.add(const Duration(days: 2))), 'hace 2 d');
  });
}
