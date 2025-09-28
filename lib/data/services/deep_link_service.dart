import 'package:app_links/app_links.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

class DeepLinkService {
  static final DeepLinkService _instance = DeepLinkService._internal();
  factory DeepLinkService() => _instance;
  DeepLinkService._internal();

  final AppLinks _appLinks = AppLinks();
  String? _initialLink;
  String? _latestLink;

  /// Initialize deep link service
  Future<void> initialize() async {
    try {
      // Get the initial link if the app was opened via deep link
      final initialLink = await _appLinks.getInitialLink();
      if (initialLink != null) {
        _initialLink = initialLink.toString();
        _handleDeepLink(_initialLink!);
      }

      // Listen for incoming links while the app is running
      _appLinks.uriLinkStream.listen(
        (Uri uri) {
          _latestLink = uri.toString();
          _handleDeepLink(_latestLink!);
        },
        onError: (err) {
          if (kDebugMode) {
            print('Deep link error: $err');
          }
        },
      );
    } catch (e) {
      if (kDebugMode) {
        print('Deep link initialization error: $e');
      }
    }
  }

  /// Handle incoming deep links
  void _handleDeepLink(String link) {
    if (kDebugMode) {
      print('Deep link received: $link');
    }

    final uri = Uri.parse(link);
    
    // Handle password reset links
    if (uri.scheme == 'richardapp' && uri.host == 'reset-password') {
      final token = uri.queryParameters['token'];
      if (token != null) {
        _handlePasswordReset(token);
      }
    }
  }

  /// Handle password reset token
  void _handlePasswordReset(String token) {
    if (kDebugMode) {
      print('Password reset token received: $token');
    }
    
    // Navigate to password reset page with token
    // For now, we'll navigate to forgot password page
    // You can create a dedicated reset password page later
    Get.toNamed('/forgot', arguments: {'token': token});
  }

  /// Get the initial deep link (if app was opened via deep link)
  String? get initialLink => _initialLink;

  /// Get the latest deep link
  String? get latestLink => _latestLink;

  /// Check if there's a pending password reset
  bool get hasPasswordResetToken {
    if (_initialLink != null) {
      final uri = Uri.parse(_initialLink!);
      return uri.scheme == 'richardapp' && 
             uri.host == 'reset-password' && 
             uri.queryParameters.containsKey('token');
    }
    return false;
  }

  /// Get password reset token from initial link
  String? get passwordResetToken {
    if (_initialLink != null) {
      final uri = Uri.parse(_initialLink!);
      if (uri.scheme == 'richardapp' && uri.host == 'reset-password') {
        return uri.queryParameters['token'];
      }
    }
    return null;
  }
}
