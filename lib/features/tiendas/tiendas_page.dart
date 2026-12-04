import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/config.dart';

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
            itemCount: tiendas.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final t = tiendas[i];
              final maps = t['maps_url'] as String?;
              return ListTile(
                leading: const Icon(Icons.store),
                title: Text('${t['name'] ?? ''}'),
                subtitle: Text(
                  [
                    t['address'],
                    t['district'],
                    t['schedule'],
                  ].whereType<String>().join('\n'),
                ),
                isThreeLine: true,
                trailing: maps == null
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.map),
                        tooltip: 'Ver en el mapa',
                        onPressed: () => launchUrl(
                          Uri.parse(maps),
                          mode: LaunchMode.externalApplication,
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
