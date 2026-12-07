import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/api_client.dart';
import '../../core/config.dart';
import '../../core/tema.dart';
import 'citas_api.dart';
import 'mis_citas_store.dart';

const _meses = [
  'ene',
  'feb',
  'mar',
  'abr',
  'may',
  'jun',
  'jul',
  'ago',
  'set',
  'oct',
  'nov',
  'dic',
];
const _diasSemana = ['Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb', 'Dom'];

const _estados = {
  'pendiente': ('Pendiente', Color(0xFFB45309), Color(0xFFFEF3C7)),
  'confirmada': ('Confirmada', Marca.verdeOscuro, Marca.verdeSuave),
  'completada': ('Completada', Marca.texto2, Marca.fondo),
  'cancelada': ('Cancelada', Color(0xFFB91C1C), Color(0xFFFEE2E2)),
  'rechazada': ('Rechazada', Color(0xFFB91C1C), Color(0xFFFEE2E2)),
};

class MisCitasPage extends StatefulWidget {
  const MisCitasPage({super.key});

  @override
  State<MisCitasPage> createState() => _MisCitasPageState();
}

class _MisCitasPageState extends State<MisCitasPage> {
  final _api = CitasApi();
  late Future<List<MiCita>> _carga = _cargar();

  Future<List<MiCita>> _cargar() async {
    final citas = <MiCita>[];
    for (final token in await MisCitasStore.tokens()) {
      try {
        citas.add(await _api.detalle(token));
      } on ApiError catch (e) {
        if (e.status == 404) await MisCitasStore.quitar(token);
      }
    }
    citas.sort((a, b) => b.fecha.compareTo(a.fecha));
    return citas;
  }

  Future<void> _recargar() async {
    final f = _cargar();
    setState(() => _carga = f);
    await f;
  }

  Future<void> _agendar() async {
    await context.push('/perfil/citas/nueva');
    if (mounted) _recargar();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mis citas')),
      body: FutureBuilder<List<MiCita>>(
        future: _carga,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final citas = snap.data ?? const [];
          if (citas.isEmpty) return _Vacio(onAgendar: _agendar);
          return RefreshIndicator(
            color: Marca.verde,
            onRefresh: _recargar,
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              itemCount: citas.length + 1,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, i) => i == citas.length
                  ? Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: OutlinedButton.icon(
                        onPressed: _agendar,
                        icon: const Icon(Icons.add, size: 20),
                        label: const Text('Agendar otra cita'),
                      ),
                    )
                  : _TarjetaCita(cita: citas[i]),
            ),
          );
        },
      ),
    );
  }
}

class _TarjetaCita extends StatelessWidget {
  const _TarjetaCita({required this.cita});
  final MiCita cita;

  @override
  Widget build(BuildContext context) {
    final f = DateTime.parse(cita.fecha);
    final (etiqueta, color, fondo) =
        _estados[cita.estado] ?? (cita.estado, Marca.texto2, Marca.fondo);
    final t = Theme.of(context).textTheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => launchUrl(
          Uri.parse('${Config.siteUrl}/citas/gestion/${cita.token}'),
          mode: LaunchMode.externalApplication,
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 56,
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: Marca.verdeSuave,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Text(
                      _diasSemana[f.weekday - 1],
                      style: t.labelSmall?.copyWith(color: Marca.verdeOscuro),
                    ),
                    Text(
                      '${f.day}',
                      style: t.titleLarge?.copyWith(
                        color: Marca.verdeOscuro,
                        height: 1.1,
                      ),
                    ),
                    Text(
                      _meses[f.month - 1],
                      style: t.labelSmall?.copyWith(color: Marca.verdeOscuro),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: fondo,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        etiqueta,
                        style: t.labelSmall?.copyWith(
                          color: color,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      cita.servicio ?? 'Servicio técnico',
                      style: t.titleSmall,
                    ),
                    if (cita.tienda != null) ...[
                      const SizedBox(height: 2),
                      Text(cita.tienda!, style: t.bodySmall),
                    ],
                    if (cita.vehiculo != null && cita.vehiculo!.isNotEmpty)
                      Text(cita.vehiculo!, style: t.bodySmall),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Marca.texto2),
            ],
          ),
        ),
      ),
    );
  }
}

class _Vacio extends StatelessWidget {
  const _Vacio({required this.onAgendar});
  final VoidCallback onAgendar;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Marca.verdeSuave,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.event_available_outlined,
                size: 36,
                color: Marca.verde,
              ),
            ),
            const SizedBox(height: 20),
            Text('Aún no tienes citas', style: t.titleMedium),
            const SizedBox(height: 6),
            Text(
              'Agenda el servicio técnico de tu vehículo en la tienda que prefieras.',
              textAlign: TextAlign.center,
              style: t.bodySmall,
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: onAgendar,
              child: const Text('Agendar cita'),
            ),
          ],
        ),
      ),
    );
  }
}
