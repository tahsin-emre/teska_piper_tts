import 'dart:typed_data';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'teska_piper_tts_method_channel.dart';

abstract class TeskaPiperTtsPlatform extends PlatformInterface {
  /// Constructs a TeskaPiperTtsPlatform.
  TeskaPiperTtsPlatform() : super(token: _token);

  static final Object _token = Object();

  static TeskaPiperTtsPlatform _instance = MethodChannelTeskaPiperTts();

  /// The default instance of [TeskaPiperTtsPlatform] to use.
  ///
  /// Defaults to [MethodChannelTeskaPiperTts].
  static TeskaPiperTtsPlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends [TeskaPiperTtsPlatform] when
  /// they register themselves.
  static set instance(TeskaPiperTtsPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  /// Initialize TTS engine with language model
  Future<bool?> initialize(String languageCode) {
    throw UnimplementedError('initialize() has not been implemented.');
  }

  /// Synthesize text to audio data
  Future<Uint8List?> synthesize(String text) {
    throw UnimplementedError('synthesize() has not been implemented.');
  }

  /// Synthesize text and save to file
  Future<bool?> synthesizeToFile(String text, String outputPath) {
    throw UnimplementedError('synthesizeToFile() has not been implemented.');
  }

  /// Set speech rate
  Future<void> setSpeechRate(double rate) {
    throw UnimplementedError('setSpeechRate() has not been implemented.');
  }

  /// Get current language
  Future<String?> getCurrentLanguage() {
    throw UnimplementedError('getCurrentLanguage() has not been implemented.');
  }

  /// Check if engine is ready
  Future<bool?> isReady() {
    throw UnimplementedError('isReady() has not been implemented.');
  }

  /// Cleanup resources
  Future<void> dispose() {
    throw UnimplementedError('dispose() has not been implemented.');
  }

  /// Get platform version (legacy)
  Future<String?> getPlatformVersion() {
    throw UnimplementedError('platformVersion() has not been implemented.');
  }
}
