import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'core/api_client.dart';
import 'features/catalogo/catalogo_page.dart';
import 'features/catalogo/producto_page.dart';
import 'features/citas/citas_page.dart';
import 'features/tiendas/tiendas_page.dart';
import 'shared/proximamente_page.dart';

const colorMarca = Color(0xFF009000);

final router = GoRouter(
  initialLocation: '/',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => _Shell(shell: shell),
      branches: [
        StatefulShellBranch(
          routes: [GoRoute(path: '/', builder: (_, _) => const CatalogoPage())],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/tiendas', builder: (_, _) => const TiendasPage()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/citas', builder: (_, _) => const CitasPage()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/vehiculo',
              builder: (_, _) => const ProximamentePage(
                titulo: 'Mi vehículo',
                detalle:
                    'Aquí verás tu moto, su llave NFC y el GPS. Próximamente.',
              ),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/producto/:slug',
      builder: (_, state) => ProductoPage(slug: state.pathParameters['slug']!),
    ),
  ],
);

class GreenlineApp extends StatelessWidget {
  const GreenlineApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'GreenLine',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: colorMarca, useMaterial3: true),
      routerConfig: router,
    );
  }
}

class _Shell extends StatelessWidget {
  const _Shell({required this.shell});
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          ValueListenableBuilder<bool>(
            valueListenable: despertandoServidor,
            builder: (_, despertando, _) => despertando
                ? MaterialBanner(
                    content: const Text(
                      'Conectando con el servidor, un momento...',
                    ),
                    actions: const [SizedBox.shrink()],
                  )
                : const SizedBox.shrink(),
          ),
          Expanded(child: shell),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: (i) =>
            shell.goBranch(i, initialLocation: i == shell.currentIndex),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            label: 'Inicio',
          ),
          NavigationDestination(
            icon: Icon(Icons.store_outlined),
            label: 'Tiendas',
          ),
          NavigationDestination(
            icon: Icon(Icons.event_outlined),
            label: 'Citas',
          ),
          NavigationDestination(
            icon: Icon(Icons.electric_moped_outlined),
            label: 'Mi vehículo',
          ),
        ],
      ),
    );
  }
}
