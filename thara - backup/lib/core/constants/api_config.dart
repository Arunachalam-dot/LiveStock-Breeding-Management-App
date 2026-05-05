import 'package:flutter/foundation.dart';

class ApiConfig {
  static const String _devUrl = 'http://localhost:3000/api';
  static const String _prodUrl = 'http://13.232.43.127:3000/api';

  static String get baseUrl {
    if (kReleaseMode) {
      return _prodUrl;
    } else {
      return _prodUrl ;
    }
  }

  static String get imageBaseUrl {
    return baseUrl.replaceAll('/api', '');
  }
}
