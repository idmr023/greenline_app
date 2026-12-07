import 'package:flutter/material.dart';

import '../core/tema.dart';

class ProximamentePage extends StatelessWidget {
  const ProximamentePage({
    super.key,
    required this.titulo,
    required this.detalle,
    this.icono = Icons.schedule_outlined,
  });
  final String titulo;
  final String detalle;
  final IconData icono;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(titulo)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(22),
                decoration: const BoxDecoration(
                  color: Marca.verdeSuave,
                  shape: BoxShape.circle,
                ),
                child: Icon(icono, size: 40, color: Marca.verde),
              ),
              const SizedBox(height: 20),
              Text('Próximamente', style: t.titleMedium),
              const SizedBox(height: 6),
              Text(detalle, textAlign: TextAlign.center, style: t.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}
