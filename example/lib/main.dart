import 'package:flutter/material.dart';
import 'dart:async';
import 'package:teska_piper_tts/teska_piper_tts.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Teska Piper TTS Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const TtsHomePage(title: 'Teska Piper TTS'),
    );
  }
}

class TtsHomePage extends StatefulWidget {
  const TtsHomePage({super.key, required this.title});

  final String title;

  @override
  State<TtsHomePage> createState() => _TtsHomePageState();
}

class _TtsHomePageState extends State<TtsHomePage> {
  final TextEditingController _textController = TextEditingController();
  final TeskaPiperTts _tts = TeskaPiperTts.instance;

  bool _isInitialized = false;
  bool _isLoading = false;
  bool _isSpeaking = false;
  String _statusMessage = 'Başlatılmadı';
  String _platformVersion = 'Bilinmiyor';
  double _speechRate = 1.0;

  @override
  void initState() {
    super.initState();
    _textController.text = 'Merhaba dünya! Bu bir Türkçe metin okuma testidir.';
    _initializeTts();
    _getPlatformVersion();
  }

  @override
  void dispose() {
    _textController.dispose();
    _tts.dispose();
    super.dispose();
  }

  Future<void> _getPlatformVersion() async {
    try {
      final version = await _tts.getPlatformVersion();
      setState(() {
        _platformVersion = version ?? 'Bilinmiyor';
      });
    } catch (e) {
      setState(() {
        _platformVersion = 'Hata: $e';
      });
    }
  }

  Future<void> _initializeTts() async {
    setState(() {
      _isLoading = true;
      _statusMessage = 'TTS motoru başlatılıyor...';
    });

    try {
      // Türkçe model ile başlat
      final success = await _tts.initialize(languageCode: 'tr');

      if (success) {
        final isReady = await _tts.isReady();
        setState(() {
          _isInitialized = isReady;
          _statusMessage = isReady ? '✅ Hazır' : '❌ Başlatma başarısız';
        });
      } else {
        setState(() {
          _isInitialized = false;
          _statusMessage = '❌ Model yüklenemedi';
        });
      }
    } catch (e) {
      setState(() {
        _isInitialized = false;
        _statusMessage = '❌ Hata: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _speakText() async {
    final text = _textController.text.trim();
    if (text.isEmpty) {
      _showSnackBar('❌ Lütfen bir metin girin!');
      return;
    }

    if (!_isInitialized) {
      _showSnackBar('❌ TTS motoru hazır değil!');
      return;
    }

    setState(() {
      _isSpeaking = true;
      _statusMessage = '🎤 Konuşuyor...';
    });

    try {
      // Konuşma hızını ayarla
      await _tts.setSpeechRate(_speechRate);

      // Metni seslendir
      final audioData = await _tts.synthesize(text);

      if (audioData != null) {
        setState(() {
          _statusMessage = '✅ Sentez tamamlandı (${audioData.length} bytes)';
        });
        _showSnackBar(
          '✅ Sentez başarılı! Audio verisi: ${audioData.length} bytes',
        );
      } else {
        setState(() {
          _statusMessage = '❌ Sentez başarısız';
        });
        _showSnackBar('❌ Audio sentez edilemedi!');
      }
    } catch (e) {
      setState(() {
        _statusMessage = '❌ Hata: $e';
      });
      _showSnackBar('❌ Hata: $e');
    } finally {
      setState(() {
        _isSpeaking = false;
      });
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 3)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Status Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Durum',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Text('Platform: $_platformVersion'),
                    Text('TTS Durumu: $_statusMessage'),
                    if (_isInitialized) ...[
                      const SizedBox(height: 8),
                      Text('Dil: Türkçe (tr)'),
                      Text('Konuşma Hızı: ${_speechRate.toStringAsFixed(1)}x'),
                    ],
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Text Input
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Okunacak Metin',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _textController,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        hintText: 'Okutmak istediğiniz metni buraya yazın...',
                        helperText:
                            'Türkçe karakter desteği (ç, ğ, ı, ö, ş, ü)',
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Speech Rate Control
            if (_isInitialized) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Konuşma Hızı: ${_speechRate.toStringAsFixed(1)}x',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Slider(
                        value: _speechRate,
                        min: 0.5,
                        max: 2.0,
                        divisions: 15,
                        label: '${_speechRate.toStringAsFixed(1)}x',
                        onChanged: (value) {
                          setState(() {
                            _speechRate = value;
                          });
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: (_isLoading || _isSpeaking)
                        ? null
                        : _initializeTts,
                    icon: _isLoading
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.refresh),
                    label: Text(
                      _isLoading ? 'Başlatılıyor...' : 'TTS\'i Yeniden Başlat',
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: (_isLoading || _isSpeaking || !_isInitialized)
                        ? null
                        : _speakText,
                    icon: _isSpeaking
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.play_arrow),
                    label: Text(_isSpeaking ? 'Okutuyor...' : 'Okut'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _isInitialized
                          ? Theme.of(context).colorScheme.primary
                          : null,
                      foregroundColor: _isInitialized
                          ? Theme.of(context).colorScheme.onPrimary
                          : null,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Help Text
            Card(
              color: Theme.of(context).colorScheme.surfaceVariant,
              child: const Padding(
                padding: EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '💡 Kullanım Talimatları:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 8),
                    Text('1. Uygulama açıldığında TTS motoru otomatik başlar'),
                    Text('2. Yukarıdaki alana Türkçe metin yazın'),
                    Text('3. Konuşma hızını ayarlayın (0.5x - 2.0x)'),
                    Text('4. "Okut" butonuna tıklayın'),
                    Text(
                      '5. Audio verisi oluşturulacak ve boyutu gösterilecek',
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
