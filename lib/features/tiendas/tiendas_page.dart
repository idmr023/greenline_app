import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/config.dart';
import '../../core/tema.dart';

// Misma consulta que fetchStores() de frontend/lib/locations.js.
Future<List<Map<String, dynamic>>> _tiendas() async {
  if (!Config.supabaseConfigurado) return const [];
  return Supabase.instance.client
      .from('greenline_stores')
      .select()
      .eq('active', true)
      .order('sort_order', ascending: true);
}

class TiendasPage extends StatelessWidget {
  const TiendasPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tiendas')),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _tiendas(),
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return const Center(
              child: Text('No se pudieron cargar las tiendas.'),
            );
          }
          final tiendas = snap.data ?? const [];
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            itemCount: tiendas.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, i) {
              final t = tiendas[i];
              final maps = t['maps_url'] as String?;
              final txt = Theme.of(context).textTheme;
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Marca.verdeSuave,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.storefront_outlined,
                          color: Marca.verde,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${t['name'] ?? ''}', style: txt.titleSmall),
                            for (final v in [
                              t['address'],
                              t['district'],
                              t['schedule'],
                            ].whereType<String>())
                              Padding(
                                padding: const EdgeInsets.only(top: 2),
                                child: Text(v, style: txt.bodySmall),
                              ),
                          ],
                        ),
                      ),
                      if (maps != null)
                        IconButton(
                          icon: const Icon(
                            Icons.near_me_outlined,
                            color: Marca.verde,
                          ),
                          tooltip: 'Ver en el mapa',
                          onPressed: () => launchUrl(
                            Uri.parse(maps),
                            mode: LaunchMode.externalApplication,
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
