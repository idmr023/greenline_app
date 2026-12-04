import 'package:flutter/material.dart';

class ProximamentePage extends StatelessWidget {
  const ProximamentePage({
    super.key,
    required this.titulo,
    required this.detalle,
  });
  final String titulo;
  final String detalle;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(titulo)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(detalle, textAlign: TextAlign.center),
        ),
      ),
    );
  }
}
