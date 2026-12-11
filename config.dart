class AppConfig {
  // Android emulator: http://10.0.2.2:3000
  // Physical device: replace with your computer's LAN IP for local testing.
  // Production: use your Render HTTPS URL.
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:3000',
  );
}
