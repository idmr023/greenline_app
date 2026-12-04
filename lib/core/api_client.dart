import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'config.dart';

// Mismo umbral que frontend/lib/api.js: pasado este tiempo se asume que
// Render está despertando y se muestra el aviso.
const coldStartUmbral = Duration(milliseconds: 1200);
const timeoutPeticion = Duration(seconds: 30);

final despertandoServidor = ValueNotifier<bool>(false);

class ApiError implements Exception {
  ApiError(this.status, this.mensaje);
  final int status;
  final String mensaje;
  @override
  String toString() => 'ApiError($status): $mensaje';
}

class ApiClient {
  ApiClient({http.Client? client}) : _client = client ?? http.Client();
  final http.Client _client;

  Future<dynamic> post(
    String path,
    Map<String, dynamic> body, {
    String? token,
  }) => _enviar('POST', path, body: body, token: token);

  Future<dynamic> get(String path, {String? token}) =>
      _enviar('GET', path, token: token);

  Future<dynamic> _enviar(
    String metodo,
    String path, {
    Map<String, dynamic>? body,
    String? token,
  }) async {
    final aviso = Timer(
      coldStartUmbral,
      () => despertandoServidor.value = true,
    );
    try {
      final req = http.Request(metodo, Uri.parse('${Config.apiUrl}$path'))
        ..headers['Content-Type'] = 'application/json';
      if (token != null) req.headers['Authorization'] = 'Bearer $token';
      if (body != null) req.body = jsonEncode(body);

      final res = await http.Response.fromStream(
        await _client.send(req).timeout(timeoutPeticion),
      );
      final datos = res.body.isEmpty ? null : jsonDecode(res.body);
      if (res.statusCode >= 400) {
        final msg = datos is Map && datos['error'] is String
            ? datos['error'] as String
            : 'Error ${res.statusCode}';
        throw ApiError(res.statusCode, msg);
      }
      return datos;
    } finally {
      aviso.cancel();
      despertandoServidor.value = false;
    }
  }
}
