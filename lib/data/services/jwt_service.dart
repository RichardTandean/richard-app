import 'package:jwt_decoder/jwt_decoder.dart';
import '../models/role_enum.dart';

class JwtService {
  static bool isTokenExpired(String token) {
    try {
      return JwtDecoder.isExpired(token);
    } catch (e) {
      return true;
    }
  }

  static DateTime? getTokenExpirationDate(String token) {
    try {
      return JwtDecoder.getExpirationDate(token);
    } catch (e) {
      return null;
    }
  }

  static Map<String, dynamic>? getTokenPayload(String token) {
    try {
      return JwtDecoder.decode(token);
    } catch (e) {
      return null;
    }
  }

  static Role? getRoleFromToken(String token) {
    try {
      final payload = getTokenPayload(token);
      if (payload != null && payload.containsKey('role')) {
        return Role.fromString(payload['role'].toString());
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  static String? getUserIdFromToken(String token) {
    try {
      final payload = getTokenPayload(token);
      if (payload != null && payload.containsKey('sub')) {
        return payload['sub'].toString();
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}
