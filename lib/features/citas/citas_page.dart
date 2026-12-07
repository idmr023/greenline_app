import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/api_client.dart';
import '../../core/config.dart';
import 'citas_api.dart';
import 'mis_citas_store.dart';

const _diasSemana = ['lun', 'mar', 'mié', 'jue', 'vie', 'sáb', 'dom'];

class CitasPage extends StatefulWidget {
  const CitasPage({super.key, this.api});
  final CitasApi? api;

  @override
  State<CitasPage> createState() => _CitasPageState();
}

class _CitasPageState extends State<CitasPage> {
  late final CitasApi _api = widget.api ?? CitasApi();
  final _form = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _email = TextEditingController();
  final _telefono = TextEditingController();
  final _vehiculo = TextEditingController();
  final _notas = TextEditingController();

  List<TiendaCita>? _tiendas;
  TiendaCita? _tienda;
  List<DiaCita>? _dias;
  String? _dia;
  String _motivo = motivosCita.first;
  DateTime? _fechaCompra;
  String? _error;
  bool _enviando = false;

  @override
  void initState() {
    super.initState();
    _cargarTiendas();
  }

  @override
  void dispose() {
    for (final c in [_nombre, _email, _telefono, _vehiculo, _notas]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _cargarTiendas() async {
    try {
      final t = await _api.tiendas();
      setState(() => _tiendas = t);
      if (t.length == 1) _elegirTienda(t.first);
    } catch (e) {
      setState(() => _error = _mensaje(e));
    }
  }

  Future<void> _elegirTienda(TiendaCita t) async {
    setState(() {
      _tienda = t;
      _dias = null;
      _dia = null;
    });
    try {
      final d = await _api.disponibilidad(t.id, DateTime.now());
      setState(() => _dias = d);
    } catch (e) {
      setState(() => _error = _mensaje(e));
    }
  }

  String _mensaje(Object e) =>
      e is ApiError ? e.mensaje : 'No se pudo conectar. Revisa tu conexión.';

  Future<void> _enviar() async {
    if (!_form.currentState!.validate()) return;
    if (_tienda == null || _dia == null) {
      setState(() => _error = 'Elige la tienda y el día.');
      return;
    }
    if (_motivo == motivoRevisionGratuita && _fechaCompra == null) {
      setState(() => _error = 'Indica la fecha de compra de tu boleta.');
      return;
    }
    setState(() {
      _enviando = true;
      _error = null;
    });
    try {
      final token = await _api.crear({
        'clienteNombre': _nombre.text.trim(),
        'clienteEmail': _email.text.trim(),
        'clienteTelefono': _telefono.text.trim(),
        'vehiculo': _vehiculo.text.trim(),
        'servicio': _motivo,
        'notas': _notas.text.trim(),
        'tiendaId': _tienda!.id,
        'fecha': _dia,
        if (_fechaCompra != null) 'fechaCompra': fechaIso(_fechaCompra!),
      });
      await MisCitasStore.agregar(token);
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Cita registrada'),
          content: Text(
            'Tu cita para el $_dia en ${_tienda!.nombre} quedó pendiente. '
            'La tienda la confirmará por correo. La verás en Mis citas.',
          ),
          actions: [
            TextButton(
              onPressed: () => launchUrl(
                Uri.parse('${Config.siteUrl}/citas/gestion/$token'),
                mode: LaunchMode.externalApplication,
              ),
              child: const Text('Ver mi cita'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Listo'),
            ),
          ],
        ),
      );
      if (!mounted) return;
      if (context.canPop()) {
        context.pop();
        return;
      }
      _form.currentState!.reset();
      setState(() => _dia = null);
      if (_tienda != null) _elegirTienda(_tienda!);
    } catch (e) {
      setState(() => _error = _mensaje(e));
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  String? _requerido(String? v, int min, String msg) =>
      (v == null || v.trim().length < min) ? msg : null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Agendar cita')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            if (_tiendas == null && _error == null)
              const LinearProgressIndicator()
            else if (_tiendas != null && _tiendas!.isEmpty)
              const Text('No hay tiendas con agenda en línea por ahora.')
            else if (_tiendas != null)
              DropdownButtonFormField<String>(
                initialValue: _tienda?.id,
                decoration: const InputDecoration(labelText: 'Tienda'),
                items: _tiendas!
                    .map(
                      (t) =>
                          DropdownMenuItem(value: t.id, child: Text(t.nombre)),
                    )
                    .toList(),
                onChanged: (id) =>
                    _elegirTienda(_tiendas!.firstWhere((t) => t.id == id)),
              ),
            if (_tienda != null) ...[
              const SizedBox(height: 16),
              Text('Día', style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 8),
              if (_dias == null)
                const LinearProgressIndicator()
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _dias!.map((d) {
                    final f = DateTime.parse(d.fecha);
                    final etiqueta =
                        '${_diasSemana[f.weekday - 1]} ${f.day}/${f.month}';
                    return ChoiceChip(
                      label: Text(
                        d.libres > 0 ? etiqueta : '$etiqueta · lleno',
                      ),
                      selected: _dia == d.fecha,
                      onSelected: d.libres > 0
                          ? (_) => setState(() => _dia = d.fecha)
                          : null,
                    );
                  }).toList(),
                ),
            ],
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _motivo,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: 'Motivo',
                helperText: costoMotivo(_motivo),
                helperMaxLines: 2,
              ),
              items: motivosCita
                  .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                  .toList(),
              onChanged: (m) => setState(() => _motivo = m!),
            ),
            if (_motivo == motivoRevisionGratuita) ...[
              const SizedBox(height: 8),
              OutlinedButton.icon(
                icon: const Icon(Icons.receipt_long),
                label: Text(
                  _fechaCompra == null
                      ? 'Fecha de compra (boleta)'
                      : 'Compra: ${fechaIso(_fechaCompra!)}',
                ),
                onPressed: () async {
                  final hoy = DateTime.now();
                  final f = await showDatePicker(
                    context: context,
                    firstDate: DateTime(hoy.year - 5),
                    lastDate: hoy,
                    initialDate: _fechaCompra ?? hoy,
                  );
                  if (f != null) setState(() => _fechaCompra = f);
                },
              ),
            ],
            const SizedBox(height: 12),
            TextFormField(
              controller: _nombre,
              decoration: const InputDecoration(labelText: 'Nombre'),
              textCapitalization: TextCapitalization.words,
              validator: (v) => _requerido(v, 2, 'Ingresa tu nombre.'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _email,
              decoration: const InputDecoration(labelText: 'Correo'),
              keyboardType: TextInputType.emailAddress,
              validator: (v) =>
                  RegExp(
                    r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                  ).hasMatch(v?.trim() ?? '')
                  ? null
                  : 'Ingresa un correo electrónico válido.',
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _telefono,
              decoration: const InputDecoration(labelText: 'Teléfono'),
              keyboardType: TextInputType.phone,
              validator: (v) => _requerido(v, 7, 'Ingresa tu teléfono.'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _vehiculo,
              decoration: const InputDecoration(labelText: 'Vehículo (modelo)'),
              validator: (v) => _requerido(v, 2, 'Indica el vehículo.'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notas,
              decoration: const InputDecoration(labelText: 'Notas (opcional)'),
              maxLines: 3,
              maxLength: 2000,
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _enviando ? null : _enviar,
              child: Text(_enviando ? 'Enviando...' : 'Agendar'),
            ),
          ],
        ),
      ),
    );
  }
}
