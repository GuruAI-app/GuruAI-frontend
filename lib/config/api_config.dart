/// Centralized API configuration for the GuruAI app.
///
/// Set the `API_BASE_URL` environment variable at build time to switch
/// between environments:
/// ```sh
/// flutter run --dart-define=API_BASE_URL=http://10.0.2.2:5043   # local dev
/// flutter run --dart-define=API_BASE_URL=http://faridpens.my.id  # staging
/// ```
///
/// If the variable is not set, the default production URL is used.
class ApiConfig {
  ApiConfig._();

  /// Base URL of the GuruAI ASP.NET backend.
  ///
  /// Override at build time with `--dart-define=API_BASE_URL=<url>`.
  /// Defaults to the staging/production server.
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://faridpens.my.id/portofolio/guruai/api',
  );

  /// Per-request timeout. The HTTP client also enforces a 10 s connection
  /// timeout so a dead server never blocks the UI indefinitely.
  static const Duration timeout = Duration(seconds: 30);
}
