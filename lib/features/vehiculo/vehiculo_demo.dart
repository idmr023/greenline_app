import 'package:flutter/foundation.dart';

// Mockup de "Mi vehículo": todo el estado es simulado en memoria.
// Cuando exista el backend de vehículos, reemplazar esta clase por un
// repositorio real (lectura NFC con nfc_manager y posición desde la API).

enum Contacto { apagado, leyendoLlave, encendido }

class Ubicacion {
  const Ubicacion({
    required this.lat,
    required this.lng,
    required this.direccion,
    required this.actualizado,
  });
  final double lat;
  final double lng;
  final String direccion;
  final DateTime actualizado;

  Uri get enMapa =>
      Uri.parse('https://www.google.com/maps/search/?api=1&query=$lat,$lng');
}

class VehiculoDemo extends ChangeNotifier {
  VehiculoDemo({
    this.lecturaLlave = const Duration(milliseconds: 1400),
    DateTime Function()? reloj,
  }) : _reloj = reloj ?? DateTime.now {
    _ubicacion = Ubicacion(
      lat: -12.0931,
      lng: -77.0465,
      direccion: 'Av. Javier Prado Este 1050, San Isidro',
      actualizado: _reloj().subtract(const Duration(minutes: 3)),
    );
  }

  final Duration lecturaLlave;
  final DateTime Function() _reloj;

  final String modelo = 'GreenLine Moto Eléctrica';
  final String placa = '1234-AB';
  final String llaveId = '04:A2:5F:1C';
  final int odometroKm = 2350;
  static const autonomiaMaxKm = 110;

  int _bateria = 78;
  Contacto _contacto = Contacto.apagado;
  bool _bloqueado = true;
  late Ubicacion _ubicacion;

  int get bateria => _bateria;
  Contacto get contacto => _contacto;
  bool get bloqueado => _bloqueado;
  bool get encendido => _contacto == Contacto.encendido;
  Ubicacion get ubicacion => _ubicacion;
  int get autonomiaKm => (autonomiaMaxKm * _bateria / 100).round();

  /// Simula acercar la llave NFC al teléfono: da o quita el contacto.
  /// Dar contacto también desbloquea. Devuelve false si se ignoró.
  Future<bool> acercarLlave() async {
    if (_contacto == Contacto.leyendoLlave) return false;
    final encender = _contacto == Contacto.apagado;
    if (encender && _bateria <= 5) return false;

    _contacto = Contacto.leyendoLlave;
    notifyListeners();
    await Future<void>.delayed(lecturaLlave);

    _contacto = encender ? Contacto.encendido : Contacto.apagado;
    if (encender) _bloqueado = false;
    notifyListeners();
    return true;
  }

  /// Solo se puede bloquear con el contacto apagado.
  bool alternarBloqueo() {
    if (_contacto != Contacto.apagado) return false;
    _bloqueado = !_bloqueado;
    notifyListeners();
    return true;
  }

  void actualizarUbicacion() {
    _ubicacion = Ubicacion(
      lat: _ubicacion.lat,
      lng: _ubicacion.lng,
      direccion: _ubicacion.direccion,
      actualizado: _reloj(),
    );
    notifyListeners();
  }

  @visibleForTesting
  set bateria(int valor) {
    _bateria = valor.clamp(0, 100);
    notifyListeners();
  }
}

String haceCuanto(DateTime desde, DateTime ahora) {
  final d = ahora.difference(desde);
  if (d.inMinutes < 1) return 'hace un momento';
  if (d.inMinutes < 60) return 'hace ${d.inMinutes} min';
  if (d.inHours < 24) return 'hace ${d.inHours} h';
  return 'hace ${d.inDays} d';
}
