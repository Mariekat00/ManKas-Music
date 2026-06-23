import 'dart:developer' as developer;

import 'package:flutter/services.dart';

class MediaDeleteService {
  static const _channel = MethodChannel('com.mankas.mankas_music/media');

  static Future<bool> deleteByPath(String path) async {
    try {
      final result = await _channel.invokeMethod<bool>('deleteMedia', {'path': path});
      return result ?? false;
    } catch (e) {
      developer.log('Media deletion error: $e', name: 'MediaDelete');
      return false;
    }
  }
}
