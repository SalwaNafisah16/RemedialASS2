class ApiConfig {
  static const String ip = '192.168.1.4';
  static const String port = '8000';

  static const String baseUrl = 'http://$ip:$port/api';

  static const Duration timeout = Duration(seconds: 10);
}
