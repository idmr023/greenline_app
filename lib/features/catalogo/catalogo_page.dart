import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/tema.dart';
import '../juego/juego_page.dart';
import 'catalogo_repo.dart';
import 'producto.dart';

class CatalogoPage extends StatefulWidget {
  const CatalogoPage({super.key});

  @override
  State<CatalogoPage> createState() => _CatalogoPageState();
}

class _CatalogoPageState extends State<CatalogoPage> {
  late Future<List<Producto>> _carga = CatalogoRepo.productos();
  String _q = '';
  String? _categoria;

  List<Producto> _filtrar(List<Producto> todos) {
    final porCategoria = _categoria == null
        ? todos
        : todos.where((p) => p.categoria == _categoria).toList();
    return buscarLocal(porCategoria, _q);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 64,
        title: const Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: 'Green',
                style: TextStyle(color: Marca.verde),
              ),
              TextSpan(text: 'Line'),
            ],
          ),
        ),
        titleTextStyle: Theme.of(context).appBarTheme.titleTextStyle?.copyWith(
          fontSize: 24,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.6,
        ),
      ),
      body: FutureBuilder<List<Producto>>(
        future: _carga,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return _Reintentar(
              onTap: () =>
                  setState(() => _carga = CatalogoRepo.productos(forzar: true)),
            );
          }
          final visibles = _filtrar(snap.data ?? const []);
          return RefreshIndicator(
            onRefresh: () async {
              final f = CatalogoRepo.productos(forzar: true);
              setState(() => _carga = f);
              await f;
            },
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                    child: Column(
                      children: [
                        const BannerJuego(),
                        const SizedBox(height: 16),
                        TextField(
                          decoration: const InputDecoration(
                            prefixIcon: Icon(Icons.search, color: Marca.texto2),
                            hintText: 'Buscar modelo',
                          ),
                          onChanged: (v) => setState(() => _q = v),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 44,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      children: [null, ...categorias].map((c) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: ChoiceChip(
                            label: Text(c ?? 'Todas'),
                            selected: _categoria == c,
                            onSelected: (_) => setState(() => _categoria = c),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                  sliver: SliverGrid.builder(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 14,
                          crossAxisSpacing: 14,
                          childAspectRatio: 0.70,
                        ),
                    itemCount: visibles.length,
                    itemBuilder: (context, i) =>
                        _TarjetaProducto(producto: visibles[i]),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _TarjetaProducto extends StatelessWidget {
  const _TarjetaProducto({required this.producto});
  final Producto producto;

  @override
  Widget build(BuildContext context) {
    final img = producto.imagenPrincipal;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/producto/${producto.slug}'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                color: Marca.fondo,
                padding: const EdgeInsets.all(12),
                child: img == null
                    ? const Icon(
                        Icons.electric_moped_outlined,
                        size: 48,
                        color: Marca.texto2,
                      )
                    : Image.network(img, fit: BoxFit.contain),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    producto.nombre,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(
                      context,
                    ).textTheme.titleSmall?.copyWith(height: 1.25),
                  ),
                  if (producto.precioActual != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      'S/ ${producto.precioActual}',
                      style: const TextStyle(
                        color: Marca.verde,
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Reintentar extends StatelessWidget {
  const _Reintentar({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('No se pudo cargar el catálogo.'),
          TextButton(onPressed: onTap, child: const Text('Reintentar')),
        ],
      ),
    );
  }
}
