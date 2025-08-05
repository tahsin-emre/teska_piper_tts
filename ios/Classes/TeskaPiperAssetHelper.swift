import Foundation

/// Helper class for accessing Piper TTS model assets in iOS
class TeskaPiperAssetHelper {
    
    static func getAssetPath(for fileName: String, in directory: String) -> String? {
        // Try Flutter's asset bundle first
        if let flutterPath = getFlutterAssetPath(for: fileName, in: directory) {
            return flutterPath
        }
        
        // Fallback to main bundle
        return getMainBundlePath(for: fileName, in: directory)
    }
    
    private static func getFlutterAssetPath(for fileName: String, in directory: String) -> String? {
        // Flutter assets are usually in the main bundle under flutter_assets
        let flutterAssetPath = "flutter_assets/\(directory)/\(fileName)"
        
        if let bundlePath = Bundle.main.path(forResource: nil, ofType: nil),
           FileManager.default.fileExists(atPath: "\(bundlePath)/\(flutterAssetPath)") {
            return "\(bundlePath)/\(flutterAssetPath)"
        }
        
        return nil
    }
    
    private static func getMainBundlePath(for fileName: String, in directory: String) -> String? {
        // Extract file name and extension
        let url = URL(fileURLWithPath: fileName)
        let name = url.deletingPathExtension().lastPathComponent
        let ext = url.pathExtension.isEmpty ? nil : url.pathExtension
        
        return Bundle.main.path(forResource: name, ofType: ext, inDirectory: directory)
    }
    
    static func getModelPath(for languageCode: String) -> String? {
        let modelName = "model.onnx"
        let directory = "assets/models/\(languageCode)"
        
        return getAssetPath(for: modelName, in: directory)
    }
    
    static func getConfigPath(for languageCode: String) -> String? {
        let configName = "model.onnx.json"
        let directory = "assets/models/\(languageCode)"
        
        return getAssetPath(for: configName, in: directory)
    }
    
    static func getPhonemeMapPath(for languageCode: String) -> String? {
        let phonemeName = "phonemes.txt"
        let directory = "assets/models/\(languageCode)"
        
        return getAssetPath(for: phonemeName, in: directory)
    }
    
    static func listAvailableLanguages() -> [String] {
        var languages: [String] = []
        
        // Check for available model directories
        let modelLanguages = ["turkish", "english"] // Known languages
        
        for language in modelLanguages {
            if getModelPath(for: language) != nil {
                languages.append(language)
            }
        }
        
        return languages
    }
    
    static func validateModelFiles(for languageCode: String) -> Bool {
        guard let modelPath = getModelPath(for: languageCode),
              let configPath = getConfigPath(for: languageCode) else {
            print("❌ Model or config file not found for \(languageCode)")
            return false
        }
        
        let modelExists = FileManager.default.fileExists(atPath: modelPath)
        let configExists = FileManager.default.fileExists(atPath: configPath)
        
        if modelExists && configExists {
            print("✅ Model files validated for \(languageCode)")
            print("  Model: \(modelPath)")
            print("  Config: \(configPath)")
            return true
        } else {
            print("❌ Model validation failed for \(languageCode)")
            print("  Model exists: \(modelExists)")
            print("  Config exists: \(configExists)")
            return false
        }
    }
}