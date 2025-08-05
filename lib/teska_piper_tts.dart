import 'dart:typed_data';
import 'teska_piper_tts_platform_interface.dart';

/// Simplified Piper TTS for single model per language
class TeskaPiperTts {
  static TeskaPiperTts? _instance;
  static TeskaPiperTts get instance => _instance ??= TeskaPiperTts._();
  TeskaPiperTts._();

  /// Initialize TTS with specific language model
  /// [languageCode] - 'tr' for Turkish, 'en' for English, etc.
  Future<bool> initialize({String languageCode = 'tr'}) async {
    final result = await TeskaPiperTtsPlatform.instance.initialize(
      languageCode,
    );
    return result ?? false;
  }

  /// Synthesize text to audio bytes
  /// [text] - Text to synthesize
  /// Returns audio data as Uint8List (WAV format)
  Future<Uint8List?> synthesize(String text) async {
    if (text.trim().isEmpty) return null;

    final result = await TeskaPiperTtsPlatform.instance.synthesize(text);
    return result;
  }

  /// Synthesize text and save to file
  /// [text] - Text to synthesize
  /// [outputPath] - Output file path
  Future<bool> synthesizeToFile(String text, String outputPath) async {
    final result = await TeskaPiperTtsPlatform.instance.synthesizeToFile(
      text,
      outputPath,
    );
    return result ?? false;
  }

  /// Set speech rate (0.5 - 2.0)
  Future<void> setSpeechRate(double rate) async {
    final clampedRate = rate.clamp(0.5, 2.0);
    await TeskaPiperTtsPlatform.instance.setSpeechRate(clampedRate);
  }

  /// Get current language
  Future<String?> getCurrentLanguage() async {
    return await TeskaPiperTtsPlatform.instance.getCurrentLanguage();
  }

  /// Check if TTS is initialized and ready
  Future<bool> isReady() async {
    final result = await TeskaPiperTtsPlatform.instance.isReady();
    return result ?? false;
  }

  /// Cleanup resources
  Future<void> dispose() async {
    await TeskaPiperTtsPlatform.instance.dispose();
  }

  /// Get platform version (for debugging)
  Future<String?> getPlatformVersion() {
    return TeskaPiperTtsPlatform.instance.getPlatformVersion();
  }
}
