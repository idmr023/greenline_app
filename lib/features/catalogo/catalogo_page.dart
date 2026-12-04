import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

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
      appBar: AppBar(title: const Text('Catálogo')),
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
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                    child: TextField(
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.search),
                        hintText: 'Buscar modelo',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      onChanged: (v) => setState(() => _q = v),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 48,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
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
                  padding: const EdgeInsets.all(12),
                  sliver: SliverGrid.builder(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 0.72,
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
              child: img == null
                  ? const Center(child: Icon(Icons.electric_moped, size: 48))
                  : Image.network(
                      img,
                      fit: BoxFit.contain,
                      width: double.infinity,
                    ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    producto.nombre,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  if (producto.precioActual != null)
                    Text(
                      'S/ ${producto.precioActual}',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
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
