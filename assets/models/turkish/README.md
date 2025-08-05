# Türkçe Piper TTS Model Dizini

## Model Dosyaları

Bu dizine aşağıdaki dosyaları eklemeniz gerekiyor:

### ✅ Gerekli Dosyalar:

1. **`model.onnx`** (Sizin ONNX modeliniz)
   - Piper TTS için eğitilmiş Türkçe ONNX model dosyası
   - Boyut: Genellikle 5-50 MB arası

2. **`model.onnx.json`** ✅ (Hazır)
   - Model konfigürasyon dosyası
   - Ses örnekleme hızı, inference parametreleri

3. **`phonemes.txt`** ✅ (Hazır)
   - Türkçe fonem haritası
   - Karakterden foneme dönüşüm tablosu

### 📋 Model Yerleştirme:

```bash
# Modelinizi bu dizine kopyalayın:
assets/models/turkish/model.onnx
```

### 🔧 Model Gereksinimleri:

- **Format:** ONNX
- **Input:** INT64 tensor (text tokens)
- **Output:** FLOAT32 tensor (mel-spectrogram)
- **Sample Rate:** 16000 Hz (önerilen)
- **Language:** Turkish (tr-TR)

### 📝 Test Etme:

Model yerleştirildikten sonra:

```dart
// Türkçe model test
final tts = TeskaPiperTts.instance;
await tts.initialize(languageCode: 'tr');
final audio = await tts.synthesize('Merhaba dünya!');
```