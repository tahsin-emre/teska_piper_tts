import Flutter
import UIKit

public class TeskaPiperTtsPlugin: NSObject, FlutterPlugin {
    
    // MARK: - Properties
    private let ttsEngine = TeskaPiperOnnxEngine()
    
    // MARK: - Plugin Registration
    public static func register(with registrar: FlutterPluginRegistrar) {
        let channel = FlutterMethodChannel(name: "teska_piper_tts", binaryMessenger: registrar.messenger())
        let instance = TeskaPiperTtsPlugin()
        registrar.addMethodCallDelegate(instance, channel: channel)
    }
    
    // MARK: - Method Channel Handler
    public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "initialize":
            handleInitialize(call, result: result)
            
        case "synthesize":
            handleSynthesize(call, result: result)
            
        case "synthesizeToFile":
            handleSynthesizeToFile(call, result: result)
            
        case "setSpeechRate":
            handleSetSpeechRate(call, result: result)
            
        case "getCurrentLanguage":
            handleGetCurrentLanguage(result: result)
            
        case "isReady":
            handleIsReady(result: result)
            
        case "dispose":
            handleDispose(result: result)
            
        case "getPlatformVersion":
            result("iOS " + UIDevice.current.systemVersion)
            
        default:
            result(FlutterMethodNotImplemented)
        }
    }
    
    // MARK: - Method Implementations
    
    private func handleInitialize(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let args = call.arguments as? [String: Any],
              let languageCode = args["languageCode"] as? String else {
            result(FlutterError(code: "INVALID_ARGUMENTS", 
                              message: "Language code is required", 
                              details: nil))
            return
        }
        
        print("🚀 Initializing TTS for language: \(languageCode)")
        
        DispatchQueue.global(qos: .userInitiated).async {
            let success = self.ttsEngine.loadModel(for: languageCode)
            
            DispatchQueue.main.async {
                if success {
                    print("✅ TTS initialized successfully")
                    result(true)
                } else {
                    print("❌ TTS initialization failed")
                    result(FlutterError(code: "INITIALIZATION_FAILED",
                                      message: "Failed to load model for language: \(languageCode)",
                                      details: nil))
                }
            }
        }
    }
    
    private func handleSynthesize(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let args = call.arguments as? [String: Any],
              let text = args["text"] as? String else {
            result(FlutterError(code: "INVALID_ARGUMENTS",
                              message: "Text is required",
                              details: nil))
            return
        }
        
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            result(FlutterError(code: "EMPTY_TEXT",
                              message: "Text cannot be empty",
                              details: nil))
            return
        }
        
        print("🎤 Synthesizing text: \(text)")
        
        DispatchQueue.global(qos: .userInitiated).async {
            guard let audioData = self.ttsEngine.synthesize(text) else {
                DispatchQueue.main.async {
                    result(FlutterError(code: "SYNTHESIS_FAILED",
                                      message: "Failed to synthesize text",
                                      details: nil))
                }
                return
            }
            
            DispatchQueue.main.async {
                print("✅ Synthesis completed, audio size: \(audioData.count) bytes")
                
                // Convert Data to FlutterStandardTypedData for Dart
                let flutterData = FlutterStandardTypedData(bytes: audioData)
                result(flutterData)
            }
        }
    }
    
    private func handleSynthesizeToFile(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let args = call.arguments as? [String: Any],
              let text = args["text"] as? String,
              let outputPath = args["outputPath"] as? String else {
            result(FlutterError(code: "INVALID_ARGUMENTS",
                              message: "Text and output path are required",
                              details: nil))
            return
        }
        
        print("📁 Synthesizing to file: \(outputPath)")
        
        DispatchQueue.global(qos: .userInitiated).async {
            guard let audioData = self.ttsEngine.synthesize(text) else {
                DispatchQueue.main.async {
                    result(FlutterError(code: "SYNTHESIS_FAILED",
                                      message: "Failed to synthesize text",
                                      details: nil))
                }
                return
            }
            
            do {
                let url = URL(fileURLWithPath: outputPath)
                
                // Create directory if needed
                let directory = url.deletingLastPathComponent()
                try FileManager.default.createDirectory(at: directory, 
                                                      withIntermediateDirectories: true, 
                                                      attributes: nil)
                
                // Write audio data to file
                try audioData.write(to: url)
                
                DispatchQueue.main.async {
                    print("✅ Audio saved to: \(outputPath)")
                    result(true)
                }
                
            } catch {
                DispatchQueue.main.async {
                    print("❌ Failed to save audio: \(error)")
                    result(FlutterError(code: "FILE_WRITE_ERROR",
                                      message: "Failed to write audio file: \(error.localizedDescription)",
                                      details: nil))
                }
            }
        }
    }
    
    private func handleSetSpeechRate(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let args = call.arguments as? [String: Any],
              let rate = args["rate"] as? Double else {
            result(FlutterError(code: "INVALID_ARGUMENTS",
                              message: "Speech rate is required",
                              details: nil))
            return
        }
        
        ttsEngine.setSpeechRate(rate)
        result(nil)
    }
    
    private func handleGetCurrentLanguage(result: @escaping FlutterResult) {
        let language = ttsEngine.getCurrentLanguage()
        result(language.isEmpty ? nil : language)
    }
    
    private func handleIsReady(result: @escaping FlutterResult) {
        result(ttsEngine.isReady())
    }
    
    private func handleDispose(result: @escaping FlutterResult) {
        // TTS engine will be deallocated automatically
        print("🧹 TTS Plugin disposed")
        result(nil)
    }
}
