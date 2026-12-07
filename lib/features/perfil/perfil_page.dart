import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/config.dart';
import '../../core/tema.dart';

class PerfilPage extends StatelessWidget {
  const PerfilPage({super.key});

  void _web(String ruta) => launchUrl(
    Uri.parse('${Config.siteUrl}$ruta'),
    mode: LaunchMode.externalApplication,
  );

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Scaffold(
      backgroundColor: Marca.fondo,
      appBar: AppBar(
        title: const Text('Mi perfil'),
        backgroundColor: Marca.fondo,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: const BoxDecoration(
                      color: Marca.verde,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.person_outline,
                      color: Colors.white,
                      size: 30,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Hola', style: t.titleMedium),
                        const SizedBox(height: 2),
                        Text(
                          'Tus citas y servicios GreenLine en un solo lugar.',
                          style: t.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const _Titulo('Servicios'),
          _Grupo(
            children: [
              _Opcion(
                icono: Icons.event_note_outlined,
                texto: 'Mis citas',
                onTap: () => context.push('/perfil/citas'),
              ),
              _Opcion(
                icono: Icons.add_circle_outline,
                texto: 'Agendar cita',
                onTap: () => context.push('/perfil/citas/nueva'),
              ),
              _Opcion(
                icono: Icons.electric_moped_outlined,
                texto: 'Mi vehículo',
                detalle: 'Llave NFC y GPS (demo)',
                onTap: () => context.go('/vehiculo'),
              ),
              _Opcion(
                icono: Icons.sports_esports_outlined,
                texto: 'Arma tu GreenLine',
                detalle: 'Juego',
                onTap: () => context.push('/juego'),
              ),
            ],
          ),
          const _Titulo('Ayuda'),
          _Grupo(
            children: [
              _Opcion(
                icono: Icons.chat_outlined,
                texto: 'Escríbenos por WhatsApp',
                onTap: () => launchUrl(
                  Config.whatsapp('Hola GreenLine, tengo una consulta.'),
                  mode: LaunchMode.externalApplication,
                ),
              ),
              _Opcion(
                icono: Icons.battery_charging_full_outlined,
                texto: 'Guía de carga',
                externo: true,
                onTap: () => _web('/guia/carga'),
              ),
              _Opcion(
                icono: Icons.menu_book_outlined,
                texto: 'Libro de Reclamaciones',
                externo: true,
                onTap: () => _web('/libro-reclamaciones'),
              ),
              _Opcion(
                icono: Icons.shield_outlined,
                texto: 'Política de privacidad',
                externo: true,
                onTap: () => _web('/politica-privacidad'),
              ),
            ],
          ),
          const SizedBox(height: 28),
          Center(child: Text('GreenLine Perú', style: t.bodySmall)),
        ],
      ),
    );
  }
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

class _Grupo extends StatelessWidget {
  const _Grupo({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: Column(
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const Divider(indent: 60),
          children[i],
        ],
      ],
    ),
  );
}

class _Opcion extends StatelessWidget {
  const _Opcion({
    required this.icono,
    required this.texto,
    required this.onTap,
    this.detalle,
    this.externo = false,
  });
  final IconData icono;
  final String texto;
  final String? detalle;
  final bool externo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    onTap: onTap,
    leading: Icon(icono, color: Marca.verde),
    title: Text(
      texto,
      style: Theme.of(
        context,
      ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
    ),
    subtitle: detalle == null
        ? null
        : Text(detalle!, style: Theme.of(context).textTheme.bodySmall),
    trailing: Icon(
      externo ? Icons.open_in_new : Icons.chevron_right,
      size: 20,
      color: Marca.texto2,
    ),
  );
}
