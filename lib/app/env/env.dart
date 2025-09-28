import 'package:flutter_dotenv/flutter_dotenv.dart';

class Env {
  static String get apiBaseUrl => dotenv.env['API_BASE_URL'] ?? 'http://localhost:3000';
  static int get apiTimeout => int.tryParse(dotenv.env['API_TIMEOUT'] ?? '30000') ?? 30000;
  static String get appName => dotenv.env['APP_NAME'] ?? 'Richard App';
  static String get appVersion => dotenv.env['APP_VERSION'] ?? '1.0.0';
  static String get maxImageSize => dotenv.env['MAX_IMAGE_SIZE'] ?? '5MB';
  static int get imageQuality => int.tryParse(dotenv.env['IMAGE_QUALITY'] ?? '85') ?? 85;
}
