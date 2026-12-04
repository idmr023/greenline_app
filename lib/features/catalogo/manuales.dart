import 'dart:convert';

import 'package:flutter/services.dart';

import '../../core/config.dart';

// Port de manualUrl() de frontend/lib/manuales.js. El índice slug -> PDF
// es una copia de frontend/data/manuales_db.json (npm run sync:mobile).
Map<String, String>? _porSlug;

Map<String, String> indiceManuales(List<dynamic> db) => {
      for (final m in db.cast<Map<String, dynamic>>())
        for (final slug in (m['productos'] as List? ?? const []).cast<String>())
          slug: m['file'] as String,
    };

Future<Uri?> manualDe({required String slug, String? manualPdf}) async {
  if (manualPdf != null && manualPdf.isNotEmpty) {
    return Uri.parse(Config.manualesBase + manualPdf);
  }
  _porSlug ??= indiceManuales(
    jsonDecode(await rootBundle.loadString('assets/manuales_db.json')) as List,
  );
  final archivo = _porSlug![slug];
  return archivo == null ? null : Uri.parse(Config.manualesBase + archivo);
}
