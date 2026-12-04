// Valores de build: flutter run --dart-define-from-file=env/dev.json
// env/*.json no va a git (ver env/ejemplo.json).
class Config {
  static const apiUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'https://greenline-723h.onrender.com/api',
  );
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
  static const siteUrl = String.fromEnvironment(
    'SITE_URL',
    defaultValue: 'https://www.glperu.com',
  );

  // Igual que frontend/lib/manuales.js: Storage público de Supabase.
  static String get manualesBase =>
      const String.fromEnvironment('MANUALES_BASE').isNotEmpty
      ? const String.fromEnvironment('MANUALES_BASE')
      : '$supabaseUrl/storage/v1/object/public/Greenline_database/assets/manuales_uso/';

  // CONTACT de frontend/lib/config.ts.
  static const whatsappNumero = '51919445661';

  static Uri whatsapp(String mensaje) => Uri.parse(
    'https://wa.me/$whatsappNumero?text=${Uri.encodeComponent(mensaje)}',
  );

  static bool get supabaseConfigurado =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;

  // Las imágenes del sitio son rutas relativas (/assets/...): en la app se
  // les antepone el dominio público.
  static String urlAbsoluta(String src) =>
      src.startsWith('/') ? '$siteUrl$src' : src;
}
