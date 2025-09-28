import 'package:flutter/material.dart';
import 'dart:convert';

class SafeAvatar extends StatelessWidget {
  final String? avatarBase64;
  final double radius;
  final String fallbackText;
  final Color backgroundColor;
  final Color textColor;
  final Widget? fallbackWidget;

  const SafeAvatar({
    super.key,
    this.avatarBase64,
    required this.radius,
    required this.fallbackText,
    this.backgroundColor = Colors.grey,
    this.textColor = Colors.white,
    this.fallbackWidget,
  });

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: radius,
      backgroundColor: backgroundColor,
      backgroundImage: _getSafeImageProvider(),
      child: _getSafeChild(),
    );
  }

  ImageProvider? _getSafeImageProvider() {
    if (avatarBase64 == null || avatarBase64!.isEmpty) {
      return null;
    }

    try {
      // Check if it's a valid base64 string
      if (_isValidBase64(avatarBase64!)) {
        return MemoryImage(base64Decode(avatarBase64!));
      }
      return null;
    } catch (e) {
      // If any error occurs during decoding, return null to show fallback
      debugPrint('Error decoding base64 avatar: $e');
      return null;
    }
  }

  Widget? _getSafeChild() {
    // If we have a fallback widget, use it
    if (fallbackWidget != null) {
      return fallbackWidget;
    }

    // If no valid image, show text fallback
    if (avatarBase64 == null || avatarBase64!.isEmpty || !_isValidBase64(avatarBase64!)) {
      return Text(
        fallbackText.isNotEmpty ? fallbackText[0].toUpperCase() : 'U',
        style: TextStyle(
          fontSize: radius * 0.6,
          fontWeight: FontWeight.bold,
          color: textColor,
        ),
      );
    }

    // If we have a valid image, don't show child
    return null;
  }

  bool _isValidBase64(String str) {
    // Check if string is a valid base64 format
    if (str.length % 4 != 0) return false;
    
    // Check if it contains only valid base64 characters
    final validChars = RegExp(r'^[A-Za-z0-9+/]*={0,2}$');
    if (!validChars.hasMatch(str)) return false;

    try {
      base64Decode(str);
      return true;
    } catch (e) {
      return false;
    }
  }
}
