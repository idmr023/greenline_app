import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/tema.dart';
import 'vehiculo_demo.dart';

class VehiculoPage extends StatefulWidget {
  const VehiculoPage({super.key});

  @override
  State<VehiculoPage> createState() => _VehiculoPageState();
}

class _VehiculoPageState extends State<VehiculoPage> {
  final _v = VehiculoDemo();
  late final Timer _tic;

  @override
  void initState() {
    super.initState();
    // Refresca el "hace X min" de la ubicación.
    _tic = Timer.periodic(const Duration(seconds: 30), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _tic.cancel();
    _v.dispose();
    super.dispose();
  }

  void _aviso(String texto) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(texto)));

  Future<void> _llave() async {
    final encender = !_v.encendido;
    if (encender && _v.bateria <= 5) {
      _aviso('Batería muy baja para dar contacto.');
      return;
    }
    final ok = await _v.acercarLlave();
    if (!ok || !mounted) return;
    HapticFeedback.mediumImpact();
    _aviso(
      encender ? 'Contacto dado: vehículo encendido.' : 'Vehículo apagado.',
    );
  }

  void _bloqueo() {
    if (!_v.alternarBloqueo()) {
      _aviso('Apaga el vehículo antes de bloquearlo.');
      return;
    }
    _aviso(_v.bloqueado ? 'Vehículo bloqueado.' : 'Vehículo desbloqueado.');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Marca.fondo,
      appBar: AppBar(
        title: const Text('Mi vehículo'),
        backgroundColor: Marca.fondo,
      ),
      body: ListenableBuilder(
        listenable: _v,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
          children: [
            const _AvisoDemo(),
            const SizedBox(height: 12),
            _Resumen(v: _v),
            const _Titulo('Contacto con llave NFC'),
            _Contacto(v: _v, onLlave: _llave, onBloqueo: _bloqueo),
            const _Titulo('Ubicación GPS'),
            _Gps(v: _v, onAviso: _aviso),
            const _Titulo('Llave vinculada'),
            _Llave(v: _v, onAviso: _aviso),
          ],
        ),
      ),
    );
  }
}

class _AvisoDemo extends StatelessWidget {
  const _AvisoDemo();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    decoration: BoxDecoration(
      color: const Color(0xFFFEF3C7),
      borderRadius: BorderRadius.circular(12),
    ),
    child: const Row(
      children: [
        Icon(Icons.science_outlined, size: 18, color: Color(0xFFB45309)),
        SizedBox(width: 10),
        Expanded(
          child: Text(
            'Modo demostración: los datos y la llave son simulados.',
            style: TextStyle(fontSize: 13, color: Color(0xFF92400E)),
          ),
        ),
      ],
    ),
  );
}

class _Titulo extends StatelessWidget {
  const _Titulo(this.texto);
  final String texto;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 28, 4, 10),
    child: Text(
      texto.toUpperCase(),
      style: Theme.of(context).textTheme.labelSmall?.copyWith(
        color: Marca.texto2,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.1,
      ),
    ),
  );
}

class _Resumen extends StatelessWidget {
  const _Resumen({required this.v});
  final VehiculoDemo v;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final (estado, color, fondo) = switch (v.contacto) {
      Contacto.encendido => ('Encendido', Marca.verdeOscuro, Marca.verdeSuave),
      Contacto.leyendoLlave => (
        'Leyendo llave',
        const Color(0xFF1D4ED8),
        const Color(0xFFDBEAFE),
      ),
      Contacto.apagado when v.bloqueado => (
        'Bloqueado',
        const Color(0xFFB91C1C),
        const Color(0xFFFEE2E2),
      ),
      Contacto.apagado => ('Apagado', Marca.texto2, const Color(0xFFF3F4F6)),
    };
    final colorBateria = v.bateria > 20 ? Marca.verde : const Color(0xFFDC2626);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: const BoxDecoration(
                    color: Marca.verdeSuave,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.electric_moped,
                    color: Marca.verde,
                    size: 30,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(v.modelo, style: t.titleMedium),
                      const SizedBox(height: 2),
                      Text('Placa ${v.placa}', style: t.bodySmall),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: fondo,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    estado,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: color,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Icon(
                  Icons.battery_charging_full,
                  size: 18,
                  color: colorBateria,
                ),
                const SizedBox(width: 6),
                Text('Batería ${v.bateria}%', style: t.titleSmall),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    '${v.autonomiaKm} km de autonomía',
                    textAlign: TextAlign.end,
                    overflow: TextOverflow.ellipsis,
                    style: t.bodySmall,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: v.bateria / 100,
                minHeight: 8,
                color: colorBateria,
                backgroundColor: Marca.borde,
              ),
            ),
            const SizedBox(height: 14),
            Text('Odómetro: ${v.odometroKm} km', style: t.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _Contacto extends StatelessWidget {
  const _Contacto({
    required this.v,
    required this.onLlave,
    required this.onBloqueo,
  });
  final VehiculoDemo v;
  final VoidCallback onLlave;
  final VoidCallback onBloqueo;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final leyendo = v.contacto == Contacto.leyendoLlave;
    final texto = switch (v.contacto) {
      Contacto.leyendoLlave => 'Leyendo llave... mantenla cerca del teléfono.',
      Contacto.encendido =>
        'Vehículo encendido. Acerca la llave para apagarlo.',
      Contacto.apagado => 'Acerca tu llave NFC al teléfono para dar contacto.',
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
        child: Column(
          children: [
            Semantics(
              button: true,
              label: v.encendido
                  ? 'Apagar con llave NFC'
                  : 'Encender con llave NFC',
              child: GestureDetector(
                key: const Key('llave-nfc'),
                onTap: leyendo ? null : onLlave,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: 132,
                  height: 132,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: v.encendido ? Marca.verde : Colors.white,
                    border: Border.all(
                      color: v.encendido ? Marca.verdeOscuro : Marca.verde,
                      width: 3,
                    ),
                    boxShadow: [
                      if (v.encendido || leyendo)
                        BoxShadow(
                          color: Marca.verde.withValues(alpha: 0.35),
                          blurRadius: leyendo ? 28 : 18,
                          spreadRadius: leyendo ? 6 : 2,
                        ),
                    ],
                  ),
                  child: leyendo
                      ? const Padding(
                          padding: EdgeInsets.all(44),
                          child: CircularProgressIndicator(strokeWidth: 3),
                        )
                      : Icon(
                          v.encendido ? Icons.power_settings_new : Icons.nfc,
                          size: 56,
                          color: v.encendido ? Colors.white : Marca.verde,
                        ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(texto, textAlign: TextAlign.center, style: t.bodyMedium),
            const SizedBox(height: 4),
            Text(
              'Demo: toca el círculo para simular la llave.',
              style: t.bodySmall,
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: leyendo ? null : onBloqueo,
                icon: Icon(v.bloqueado ? Icons.lock_open : Icons.lock_outline),
                label: Text(v.bloqueado ? 'Desbloquear' : 'Bloquear'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Gps extends StatelessWidget {
  const _Gps({required this.v, required this.onAviso});
  final VehiculoDemo v;
  final ValueChanged<String> onAviso;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final u = v.ubicacion;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 170,
            width: double.infinity,
            child: CustomPaint(painter: _MapaDemo(encendido: v.encendido)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
            child: Row(
              children: [
                const Icon(Icons.place, color: Marca.verde, size: 20),
                const SizedBox(width: 8),
                Expanded(child: Text(u.direccion, style: t.titleSmall)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(48, 0, 20, 8),
            child: Text(
              'Actualizado ${haceCuanto(u.actualizado, DateTime.now())}',
              style: t.bodySmall,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: OverflowBar(
              alignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton.icon(
                  onPressed: () {
                    v.actualizarUbicacion();
                    onAviso('Ubicación actualizada.');
                  },
                  icon: const Icon(Icons.refresh, size: 18),
                  label: const Text('Actualizar'),
                ),
                TextButton.icon(
                  onPressed: () =>
                      launchUrl(u.enMapa, mode: LaunchMode.externalApplication),
                  icon: const Icon(Icons.map_outlined, size: 18),
                  label: const Text('Abrir en Maps'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Mapa dibujado (sin SDK de mapas) para el mockup.
class _MapaDemo extends CustomPainter {
  const _MapaDemo({required this.encendido});
  final bool encendido;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFEEF2EC),
    );

    final manzana = Paint()..color = const Color(0xFFE2E8DF);
    const paso = 46.0;
    for (var x = 8.0; x < size.width; x += paso) {
      for (var y = 8.0; y < size.height; y += paso) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x, y, paso - 12, paso - 12),
            const Radius.circular(4),
          ),
          manzana,
        );
      }
    }

    final avenida = Paint()
      ..color = Colors.white
      ..strokeWidth = 10;
    canvas.drawLine(
      Offset(0, size.height * 0.62),
      Offset(size.width, size.height * 0.48),
      avenida,
    );
    canvas.drawLine(
      Offset(size.width * 0.38, 0),
      Offset(size.width * 0.44, size.height),
      avenida,
    );

    final parque = Paint()..color = const Color(0xFFCDE8C8);
    canvas.drawCircle(Offset(size.width * 0.82, size.height * 0.2), 26, parque);

    final centro = Offset(size.width * 0.42, size.height * 0.55);
    canvas.drawCircle(
      centro,
      26,
      Paint()..color = Marca.verde.withValues(alpha: 0.18),
    );
    canvas.drawCircle(centro, 11, Paint()..color = Colors.white);
    canvas.drawCircle(
      centro,
      8,
      Paint()..color = encendido ? Marca.verde : Marca.verdeOscuro,
    );
  }

  @override
  bool shouldRepaint(_MapaDemo old) => old.encendido != encendido;
}

class _Llave extends StatelessWidget {
  const _Llave({required this.v, required this.onAviso});
  final VehiculoDemo v;
  final ValueChanged<String> onAviso;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.key_outlined, color: Marca.verde),
            title: Text(
              'Llave NFC principal',
              style: t.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
            ),
            subtitle: Text('ID ${v.llaveId}', style: t.bodySmall),
          ),
          const Divider(indent: 60),
          ListTile(
            onTap: () =>
                onAviso('Vincular otra llave: disponible próximamente.'),
            leading: const Icon(Icons.add_link, color: Marca.verde),
            title: const Text('Vincular otra llave'),
            trailing: const Icon(Icons.chevron_right, color: Marca.texto2),
          ),
          const Divider(indent: 60),
          ListTile(
            onTap: () =>
                onAviso('Reporte de pérdida: disponible próximamente.'),
            leading: const Icon(
              Icons.report_outlined,
              color: Color(0xFFDC2626),
            ),
            title: const Text('Reportar llave perdida'),
            trailing: const Icon(Icons.chevron_right, color: Marca.texto2),
          ),
        ],
      ),
    );
  }
}
