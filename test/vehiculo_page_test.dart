import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greenline_app/core/tema.dart';
import 'package:greenline_app/features/vehiculo/vehiculo_page.dart';

void main() {
  Future<void> tocar(WidgetTester tester, Finder f) async {
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    await tester.tap(f);
  }

  testWidgets('la llave NFC enciende y apaga el vehículo', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(theme: temaGreenline(), home: const VehiculoPage()),
    );
    final llave = find.byKey(const Key('llave-nfc'));
    expect(find.text('Bloqueado'), findsOneWidget);

    await tocar(tester, llave);
    await tester.pump();
    expect(find.text('Leyendo llave'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    expect(
      find.text('Vehículo encendido. Acerca la llave para apagarlo.'),
      findsOneWidget,
    );

    await tocar(tester, find.text('Bloquear'));
    await tester.pumpAndSettle(); // el SnackBar anterior se oculta primero
    expect(find.text('Apaga el vehículo antes de bloquearlo.'), findsOneWidget);

    await tocar(tester, llave);
    await tester.pump(const Duration(seconds: 2));
    expect(
      find.text('Acerca tu llave NFC al teléfono para dar contacto.'),
      findsOneWidget,
    );
  });
}
