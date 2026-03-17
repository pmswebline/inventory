class AppConfig {
  // change only this when moving online
  static const bool isOnline = false;

  static String get baseUrl {
    if (isOnline) {
      return 'https://your-cloud-domain.com';
    }
    return 'http://127.0.0.1:3000';
  }
}
