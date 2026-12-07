import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../core/config.dart';
import '../../core/tema.dart';

// "Arma tu GreenLine" (frontend/pages/ArmaTuP01.jsx) dentro de la app: es la
// misma página del sitio, no una copia. Con ?desde=app arranca a pantalla
// completa y el embudo del juego lo cuenta como origen "app".
const rutaJuego = '/arma-tu-p01';

// Copia de los slugs de CATALOGO_JUEGO (backend/src/domain/juego.js).
const modelosJuego = {
  'greenline-vmp-p01',
  'greenline-vmp-s6-pro',
  'scooter-xiaomi-6-pro',
  'scooter-xiaomi-s6',
  'greenline-v9-pro',
  'greenline-x6',
  'trimoto-greenline-tm6-pro',
  'trimoto-greenline-tm9',
  'carguero-greenline-tc2-110a',
  'greenline-tc2-160-con-techo',
  'greenline-m-car-1',
  'greenline-m-car-5',
};

Uri urlJuego({String? modelo}) => Uri.parse(
  '${Config.siteUrl}$rutaJuego',
).replace(queryParameters: {'desde': 'app', 'modelo': ?modelo});

class JuegoPage extends StatefulWidget {
  const JuegoPage({super.key, this.modelo});
  final String? modelo;

  @override
  State<JuegoPage> createState() => _JuegoPageState();
}

class _JuegoPageState extends State<JuegoPage> {
  late final WebViewController _web;
  int _progreso = 0;
  bool _error = false;

  @override
  void initState() {
    super.initState();
    _web = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.white)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (p) => setState(() => _progreso = p),
          onWebResourceError: (e) {
            if (e.isForMainFrame ?? false) setState(() => _error = true);
          },
          onNavigationRequest: _navegar,
        ),
      )
      ..loadRequest(urlJuego(modelo: widget.modelo));
  }

  // Solo el juego se queda en el WebView: la ficha abre la pantalla nativa
  // y todo lo demás (WhatsApp, otras páginas) sale al navegador.
  NavigationDecision _navegar(NavigationRequest r) {
    final uri = Uri.parse(r.url);
    final sitio = Uri.parse(Config.siteUrl).host;
    if (uri.host == sitio && uri.path.startsWith(rutaJuego)) {
      return NavigationDecision.navigate;
    }
    final ficha = RegExp(r'^/producto/([^/]+)').firstMatch(uri.path);
    if (uri.host == sitio && ficha != null) {
      context.push('/producto/${ficha.group(1)}');
    } else {
      launchUrl(uri, mode: LaunchMode.externalApplication);
    }
    return NavigationDecision.prevent;
  }

  void _reintentar() {
    setState(() => _error = false);
    _web.reload();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await _web.canGoBack()) {
          await _web.goBack();
        } else if (context.mounted) {
          context.pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Arma tu GreenLine'),
          bottom: _progreso < 100 && !_error
              ? PreferredSize(
                  preferredSize: const Size.fromHeight(2),
                  child: LinearProgressIndicator(
                    value: _progreso / 100,
                    minHeight: 2,
                    backgroundColor: Marca.verdeSuave,
                  ),
                )
              : null,
        ),
        body: _error
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.wifi_off_outlined,
                        size: 40,
                        color: Marca.texto2,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'No se pudo abrir el juego.',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      OutlinedButton(
                        onPressed: _reintentar,
                        child: const Text('Reintentar'),
                      ),
                    ],
                  ),
                ),
              )
            : SafeArea(top: false, child: WebViewWidget(controller: _web)),
      ),
    );
  }
}

/// Banner de acceso al juego (Inicio).
class BannerJuego extends StatelessWidget {
  const BannerJuego({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Material(
      color: Marca.verde,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/juego'),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 14, 16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Arma tu GreenLine',
                      style: t.titleMedium?.copyWith(color: Colors.white),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Arma tu vehículo pieza por pieza y sal a rodar.',
                      style: t.bodySmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.sports_esports_outlined,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
