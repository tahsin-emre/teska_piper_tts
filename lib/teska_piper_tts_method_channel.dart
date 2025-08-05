import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'teska_piper_tts_platform_interface.dart';

/// An implementation of [TeskaPiperTtsPlatform] that uses method channels.
class MethodChannelTeskaPiperTts extends TeskaPiperTtsPlatform {
  /// The method channel used to interact with the native platform.
  @visibleForTesting
  final methodChannel = const MethodChannel('teska_piper_tts');

  @override
  Future<bool?> initialize(String languageCode) async {
    try {
      final result = await methodChannel.invokeMethod<bool>('initialize', {
        'languageCode': languageCode,
      });
      return result;
    } on PlatformException catch (e) {
      debugPrint('TeskaPiperTts.initialize error: ${e.message}');
      return false;
    }
  }

  @override
  Future<Uint8List?> synthesize(String text) async {
    try {
      final result = await methodChannel.invokeMethod<Uint8List>('synthesize', {
        'text': text,
      });
      return result;
    } on PlatformException catch (e) {
      debugPrint('TeskaPiperTts.synthesize error: ${e.message}');
      return null;
    }
  }

  @override
  Future<bool?> synthesizeToFile(String text, String outputPath) async {
    try {
      final result = await methodChannel.invokeMethod<bool>(
        'synthesizeToFile',
        {'text': text, 'outputPath': outputPath},
      );
      return result;
    } on PlatformException catch (e) {
      debugPrint('TeskaPiperTts.synthesizeToFile error: ${e.message}');
      return false;
    }
  }

  @override
  Future<void> setSpeechRate(double rate) async {
    try {
      await methodChannel.invokeMethod('setSpeechRate', {'rate': rate});
    } on PlatformException catch (e) {
      debugPrint('TeskaPiperTts.setSpeechRate error: ${e.message}');
    }
  }

  @override
  Future<String?> getCurrentLanguage() async {
    try {
      final result = await methodChannel.invokeMethod<String>(
        'getCurrentLanguage',
      );
      return result;
    } on PlatformException catch (e) {
      debugPrint('TeskaPiperTts.getCurrentLanguage error: ${e.message}');
      return null;
    }
  }

  @override
  Future<bool?> isReady() async {
    try {
      final result = await methodChannel.invokeMethod<bool>('isReady');
      return result;
    } on PlatformException catch (e) {
      debugPrint('TeskaPiperTts.isReady error: ${e.message}');
      return false;
    }
  }

  @override
  Future<void> dispose() async {
    try {
      await methodChannel.invokeMethod('dispose');
    } on PlatformException catch (e) {
      debugPrint('TeskaPiperTts.dispose error: ${e.message}');
    }
  }

  @override
  Future<String?> getPlatformVersion() async {
    try {
      final version = await methodChannel.invokeMethod<String>(
        'getPlatformVersion',
      );
      return version;
    } on PlatformException catch (e) {
      debugPrint('TeskaPiperTts.getPlatformVersion error: ${e.message}');
      return null;
    }
  }
}
