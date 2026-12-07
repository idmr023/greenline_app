import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/config.dart';
import '../juego/juego_page.dart';
import 'catalogo_repo.dart';
import 'manuales.dart';
import 'producto.dart';

class ProductoPage extends StatelessWidget {
  const ProductoPage({super.key, required this.slug});
  final String slug;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Producto?>(
      future: CatalogoRepo.porSlug(slug),
      builder: (context, snap) {
        final p = snap.data;
        return Scaffold(
          appBar: AppBar(title: Text(p?.nombre ?? '')),
          body: snap.connectionState != ConnectionState.done
              ? const Center(child: CircularProgressIndicator())
              : p == null
              ? const Center(child: Text('Modelo no encontrado.'))
              : _Detalle(p),
        );
      },
    );
  }
}

class _Detalle extends StatelessWidget {
  const _Detalle(this.p);
  final Producto p;

  @override
  Widget build(BuildContext context) {
    final f = p.ficha;
    final filas = <(String, String?)>[
      ('Motor', f['potencia_motor']?.toString()),
      ('Batería', f['tipo_bateria']?.toString()),
      ('Capacidad de batería', f['capacidad_bateria']?.toString()),
      ('Batería extraíble', siNoConsultar(f['bateria_extraible'])),
      ('Autonomía', f['autonomia_km']?.toString()),
      ('Velocidad máxima', f['velocidad_max_kmh']?.toString()),
      ('Tiempo de carga', f['tiempo_carga_min']?.toString()),
      ('Requiere placa/SOAT', siNoConsultar(f['requiere_placa_soat'])),
    ].where((r) => r.$2 != null && r.$2!.isNotEmpty).toList();

    return ListView(
      children: [
        if (p.imagenes.isNotEmpty)
          SizedBox(
            height: 260,
            child: PageView(
              children: p.imagenes
                  .map((i) => Image.network(i.src, fit: BoxFit.contain))
                  .toList(),
            ),
          ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (p.precioActual != null)
                Text(
                  'S/ ${p.precioActual}',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              if (p.colores.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text('Colores: ${p.colores.join(', ')}'),
              ],
              if (modelosJuego.contains(p.slug)) ...[
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  icon: const Icon(Icons.sports_esports_outlined, size: 20),
                  label: const Text('Ármalo en el juego'),
                  onPressed: () => context.push('/juego?modelo=${p.slug}'),
                ),
              ],
              if (p.descripcion != null) ...[
                const SizedBox(height: 12),
                Text(p.descripcion!),
              ],
              const SizedBox(height: 16),
              FilledButton.icon(
                icon: const Icon(Icons.chat),
                label: const Text('Cotizar por WhatsApp'),
                onPressed: () => launchUrl(
                  Config.whatsapp(
                    '¡Hola! Vi la ${p.nombre} en su app y me interesa. ¿Me pasan precio y disponibilidad?',
                  ),
                  mode: LaunchMode.externalApplication,
                ),
              ),
              FutureBuilder<Uri?>(
                future: manualDe(slug: p.slug, manualPdf: p.manualPdf),
                builder: (_, snap) => snap.data == null
                    ? const SizedBox.shrink()
                    : OutlinedButton.icon(
                        icon: const Icon(Icons.picture_as_pdf),
                        label: const Text('Manual de uso'),
                        onPressed: () => launchUrl(
                          snap.data!,
                          mode: LaunchMode.externalApplication,
                        ),
                      ),
              ),
              const SizedBox(height: 16),
              Text(
                'Ficha técnica',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              ...filas.map(
                (r) => ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(r.$1),
                  trailing: Text(r.$2!),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
