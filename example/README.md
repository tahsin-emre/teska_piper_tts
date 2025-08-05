# Teska Piper TTS Example App

Bu example app, Teska Piper TTS Flutter plugin'inin nasıl kullanılacağını gösterir.

## 🎯 Özellikler

- **Basit Metin Okuma**: TextField'a yazılan metni TTS ile seslendirme
- **Türkçe Karakter Desteği**: ç, ğ, ı, ö, ş, ü karakterleri desteklenir
- **Konuşma Hızı Kontrolü**: 0.5x - 2.0x arası ayarlanabilir
- **Gerçek Zamanlı Durum**: TTS motoru durumu ve işlem ilerlemesi
- **Hata Yönetimi**: Detaylı hata mesajları ve kullanıcı bildirimleri

## 📱 Kullanım

1. **Başlatma**: Uygulama açıldığında TTS motoru otomatik olarak Türkçe model ile başlar
2. **Metin Girişi**: Text field'a okutmak istediğiniz Türkçe metni yazın
3. **Hız Ayarı**: Slider ile konuşma hızını ayarlayın
4. **Okutma**: "Okut" butonuna tıklayarak metni seslendir

## 🔧 Test Etme

```bash
# Example app'i çalıştırın
cd example
flutter run
```

### iOS Test:
```bash
flutter run -d ios
```

### Android Test:
```bash
flutter run -d android
```

## 🎤 TTS API Kullanımı

```dart
// TTS instance
final tts = TeskaPiperTts.instance;

// Türkçe model ile başlat
await tts.initialize(languageCode: 'tr');

// Metni seslendir
final audioData = await tts.synthesize('Merhaba dünya!');

// Konuşma hızını ayarla
await tts.setSpeechRate(1.2);

// Durumu kontrol et
final isReady = await tts.isReady();
```

## 📊 Beklenen Sonuçlar

- **Başarılı başlatma**: "✅ Hazır" durumu
- **Sentez sonucu**: Audio verisi boyutu (bytes)
- **Platform**: iOS/Android versiyonu
- **TTS Durumu**: Gerçek zamanlı durum güncellemeleri

## 🐛 Sorun Giderme

### Model yüklenemiyor:
- Model dosyalarının `assets/models/turkish/` dizininde olduğunu kontrol edin
- `pubspec.yaml`'da assets bölümünün doğru olduğundan emin olun

### iOS build hatası:
- Xcode'da ONNX Runtime dependency'sinin yüklendiğini kontrol edin
- `pod install` komutunu çalıştırın

### Android build hatası:
- Android SDK ve NDK'nın doğru versiyonlarda olduğunu kontrol edin
- Gradle sync yapın

## 📝 Notlar

- Bu example sadece iOS tarafı implement edilmiştir
- Android implementasyonu için ayrı geliştirme gereklidir
- Model dosyaları uygulama ile birlikte paketlenir (60MB+)
- İlk başlatma biraz zaman alabilir