import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'core/api_client.dart';
import 'core/tema.dart';
import 'features/catalogo/catalogo_page.dart';
import 'features/catalogo/producto_page.dart';
import 'features/citas/citas_page.dart';
import 'features/citas/mis_citas_page.dart';
import 'features/juego/juego_page.dart';
import 'features/perfil/perfil_page.dart';
import 'features/tiendas/tiendas_page.dart';
import 'shared/proximamente_page.dart';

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
            GoRoute(
              path: '/vehiculo',
              builder: (_, _) => const ProximamentePage(
                titulo: 'Mi vehículo',
                icono: Icons.electric_moped_outlined,
                detalle:
                    'Aquí verás tu vehículo, su llave NFC y el GPS. Próximamente.',
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/perfil',
              builder: (_, _) => const PerfilPage(),
              routes: [
                GoRoute(
                  path: 'citas',
                  builder: (_, _) => const MisCitasPage(),
                  routes: [
                    GoRoute(
                      path: 'nueva',
                      builder: (_, _) => const CitasPage(),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/juego',
      builder: (_, state) =>
          JuegoPage(modelo: state.uri.queryParameters['modelo']),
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
      theme: temaGreenline(),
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
      body: shell,
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ValueListenableBuilder<bool>(
            valueListenable: despertandoServidor,
            builder: (_, despertando, _) => despertando
                ? Container(
                    width: double.infinity,
                    color: Marca.verdeSuave,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                    child: const Row(
                      children: [
                        SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Conectando con el servidor, un momento...',
                            style: TextStyle(
                              fontSize: 13,
                              color: Marca.verdeOscuro,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                : const SizedBox.shrink(),
          ),
          DecoratedBox(
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: Marca.borde)),
            ),
            child: NavigationBar(
              selectedIndex: shell.currentIndex,
              onDestinationSelected: (i) =>
                  shell.goBranch(i, initialLocation: i == shell.currentIndex),
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home),
                  label: 'Inicio',
                ),
                NavigationDestination(
                  icon: Icon(Icons.storefront_outlined),
                  selectedIcon: Icon(Icons.storefront),
                  label: 'Tiendas',
                ),
                NavigationDestination(
                  icon: Icon(Icons.electric_moped_outlined),
                  selectedIcon: Icon(Icons.electric_moped),
                  label: 'Mi vehículo',
                ),
                NavigationDestination(
                  icon: Icon(Icons.person_outline),
                  selectedIcon: Icon(Icons.person),
                  label: 'Perfil',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
