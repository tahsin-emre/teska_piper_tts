import Foundation
import onnxruntime_c
import AVFoundation

/// ONNX Runtime TTS Engine for Piper models
class TeskaPiperOnnxEngine {
    
    // MARK: - Properties
    private var ortEnv: OrtEnv?
    private var ortSession: OrtSession?
    private var ortMemoryInfo: OrtMemoryInfo?
    private var ortAllocator: OrtAllocator?
    
    private var modelConfig: [String: Any]?
    private var phonemeMap: [String: [Int]] = [:]
    private var currentLanguage: String = ""
    private var speechRate: Double = 1.0
    
    private let sampleRate: Int = 22050  // Default from model
    private let channels: Int = 1
    
    // MARK: - Initialization
    init() {
        setupOnnxRuntime()
    }
    
    deinit {
        cleanup()
    }
    
    private func setupOnnxRuntime() {
        var status: OrtStatus?
        
        // Create ONNX Runtime environment
        status = OrtCreateEnv(ORT_LOGGING_LEVEL_WARNING, "TeskaPiperTts", &ortEnv)
        guard status == nil else {
            print("❌ Failed to create ORT environment")
            return
        }
        
        // Create memory info
        status = OrtCreateCpuMemoryInfo(ORT_ARENA_ALLOCATOR, ORT_MEMTYPE_DEFAULT, &ortMemoryInfo)
        guard status == nil else {
            print("❌ Failed to create memory info")
            return
        }
        
        // Get allocator
        status = OrtCreateAllocator(ortSession, ortMemoryInfo, &ortAllocator)
        if status != nil {
            print("⚠️ Warning: Could not create custom allocator, using default")
        }
        
        print("✅ ONNX Runtime initialized successfully")
    }
    
    // MARK: - Model Loading
    func loadModel(for languageCode: String) -> Bool {
        print("🔄 Loading model for language: \(languageCode)")
        
        guard let modelPath = getModelPath(for: languageCode),
              let configPath = getConfigPath(for: languageCode) else {
            print("❌ Model files not found for language: \(languageCode)")
            return false
        }
        
        // Load model config
        guard loadModelConfig(from: configPath) else {
            print("❌ Failed to load model config")
            return false
        }
        
        // Create session options
        var sessionOptions: OrtSessionOptions?
        var status = OrtCreateSessionOptions(&sessionOptions)
        guard status == nil else {
            print("❌ Failed to create session options")
            return false
        }
        
        // Set session options for optimization
        OrtSetIntraOpNumThreads(sessionOptions, 1)
        OrtSetSessionGraphOptimizationLevel(sessionOptions, ORT_ENABLE_BASIC)
        
        // Create session
        status = OrtCreateSession(ortEnv, modelPath.cString(using: .utf8), sessionOptions, &ortSession)
        OrtReleaseSessionOptions(sessionOptions)
        
        guard status == nil else {
            print("❌ Failed to create ONNX session")
            return false
        }
        
        currentLanguage = languageCode
        print("✅ Model loaded successfully for \(languageCode)")
        return true
    }
    
    private func loadModelConfig(from configPath: String) -> Bool {
        guard let data = NSData(contentsOfFile: configPath),
              let config = try? JSONSerialization.jsonObject(with: data as Data) as? [String: Any] else {
            return false
        }
        
        modelConfig = config
        
        // Extract phoneme mapping
        if let phonemeIdMap = config["phoneme_id_map"] as? [String: [Int]] {
            phonemeMap = phonemeIdMap
        }
        
        // Update sample rate if available
        if let audioConfig = config["audio"] as? [String: Any],
           let modelSampleRate = audioConfig["sample_rate"] as? Int {
            print("📊 Model sample rate: \(modelSampleRate) Hz")
        }
        
        return true
    }
    
    // MARK: - Text to Speech Synthesis
    func synthesize(_ text: String) -> Data? {
        guard ortSession != nil, !text.isEmpty else {
            print("❌ Session not initialized or empty text")
            return nil
        }
        
        print("🎤 Synthesizing: \(text)")
        
        // 1. Tokenize text to phoneme IDs
        guard let tokenIds = tokenizeText(text) else {
            print("❌ Failed to tokenize text")
            return nil
        }
        
        // 2. Run ONNX inference
        guard let melSpectrogram = runInference(with: tokenIds) else {
            print("❌ ONNX inference failed")
            return nil
        }
        
        // 3. Convert mel-spectrogram to audio
        guard let audioData = melToAudio(melSpectrogram) else {
            print("❌ Failed to convert mel to audio")
            return nil
        }
        
        // 4. Apply speech rate if needed
        let finalAudio = applySpeechRate(audioData, rate: speechRate)
        
        // 5. Convert to WAV format
        return convertToWav(finalAudio)
    }
    
    private func tokenizeText(_ text: String) -> [Int32]? {
        // Simple tokenization - in real implementation, this would use espeak or custom tokenizer
        // For now, convert characters to phoneme IDs based on phoneme map
        
        var tokenIds: [Int32] = []
        
        // Add start token
        if let startId = phonemeMap["^"]?.first {
            tokenIds.append(Int32(startId))
        }
        
        // Convert text to lowercase and process each character
        let normalizedText = text.lowercased()
        
        for char in normalizedText {
            let charStr = String(char)
            
            if let phoneId = phonemeMap[charStr]?.first {
                tokenIds.append(Int32(phoneId))
            } else if charStr == " " {
                // Add space/pause
                if let spaceId = phonemeMap[" "]?.first {
                    tokenIds.append(Int32(spaceId))
                }
            } else {
                // Unknown character - add silence or skip
                print("⚠️ Unknown character: \(charStr)")
            }
        }
        
        // Add end token
        if let endId = phonemeMap["$"]?.first {
            tokenIds.append(Int32(endId))
        }
        
        print("📝 Tokenized to \(tokenIds.count) tokens")
        return tokenIds
    }
    
    private func runInference(with tokenIds: [Int32]) -> [Float]? {
        guard let session = ortSession else { return nil }
        
        var status: OrtStatus?
        
        // Create input tensor
        let inputShape: [Int64] = [1, Int64(tokenIds.count)]  // [batch_size, sequence_length]
        let inputData = UnsafeMutablePointer<Int32>.allocate(capacity: tokenIds.count)
        defer { inputData.deallocate() }
        
        for (i, tokenId) in tokenIds.enumerated() {
            inputData[i] = tokenId
        }
        
        var inputTensor: OrtValue?
        status = OrtCreateTensorWithDataAsOrtValue(
            ortMemoryInfo,
            inputData,
            MemoryLayout<Int32>.size * tokenIds.count,
            inputShape,
            inputShape.count,
            ONNX_TENSOR_ELEMENT_DATA_TYPE_INT32,
            &inputTensor
        )
        
        guard status == nil, let tensor = inputTensor else {
            print("❌ Failed to create input tensor")
            return nil
        }
        
        // Prepare input and output names
        let inputNames = ["input".cString(using: .utf8)]
        let outputNames = ["output".cString(using: .utf8)]
        
        var inputNamePtrs = inputNames.map { UnsafePointer<CChar>($0!) }
        var outputNamePtrs = outputNames.map { UnsafePointer<CChar>($0!) }
        
        // Run inference
        var outputTensors: UnsafeMutablePointer<OrtValue?>?
        status = OrtRun(
            session,
            nil,  // run options
            &inputNamePtrs,
            &tensor,
            1,  // input count
            &outputNamePtrs,
            1,  // output count
            &outputTensors
        )
        
        defer { 
            OrtReleaseValue(tensor)
            if let outputs = outputTensors {
                OrtReleaseValue(outputs.pointee)
                outputs.deallocate()
            }
        }
        
        guard status == nil, let outputs = outputTensors, let outputTensor = outputs.pointee else {
            print("❌ ONNX inference failed")
            return nil
        }
        
        // Extract output data
        var outputData: UnsafeMutableRawPointer?
        status = OrtGetTensorMutableData(outputTensor, &outputData)
        guard status == nil, let data = outputData else {
            print("❌ Failed to get output data")
            return nil
        }
        
        // Get output shape to calculate size
        var typeAndShapeInfo: OrtTensorTypeAndShapeInfo?
        status = OrtGetTensorTypeAndShape(outputTensor, &typeAndShapeInfo)
        guard status == nil else {
            print("❌ Failed to get tensor shape")
            return nil
        }
        
        var dimCount: Int = 0
        OrtGetDimensionsCount(typeAndShapeInfo, &dimCount)
        
        var outputCount: Int = 1
        for i in 0..<dimCount {
            var dimValue: Int64 = 0
            OrtGetDimensions(typeAndShapeInfo, &dimValue, 1)
            outputCount *= Int(dimValue)
        }
        
        OrtReleaseTensorTypeAndShapeInfo(typeAndShapeInfo)
        
        // Copy output data
        let floatData = data.assumingMemoryBound(to: Float.self)
        let result = Array(UnsafeBufferPointer(start: floatData, count: outputCount))
        
        print("📊 Generated \(result.count) mel-spectrogram values")
        return result
    }
    
    private func melToAudio(_ melSpectrogram: [Float]) -> [Float] {
        // Simplified mel-to-audio conversion
        // In a real implementation, this would use a vocoder like Griffin-Lim or HiFiGAN
        
        // For now, we'll do a basic conversion that treats mel values as audio samples
        // This is a placeholder - proper implementation requires vocoder
        
        let audioLength = melSpectrogram.count / 80  // Assuming 80 mel bins
        var audioSamples: [Float] = []
        
        for i in 0..<audioLength {
            let melIndex = i * 80
            if melIndex < melSpectrogram.count {
                // Simple averaging of mel bins as audio sample
                let sample = melSpectrogram[melIndex..<min(melIndex + 80, melSpectrogram.count)].reduce(0, +) / 80.0
                audioSamples.append(sample)
            }
        }
        
        print("🎵 Generated \(audioSamples.count) audio samples")
        return audioSamples
    }
    
    private func applySpeechRate(_ audioSamples: [Float], rate: Double) -> [Float] {
        if rate == 1.0 { return audioSamples }
        
        // Simple time-stretching by resampling
        let newLength = Int(Double(audioSamples.count) / rate)
        var stretchedAudio: [Float] = []
        
        for i in 0..<newLength {
            let originalIndex = Double(i) * rate
            let lowerIndex = Int(originalIndex)
            let upperIndex = min(lowerIndex + 1, audioSamples.count - 1)
            let fraction = originalIndex - Double(lowerIndex)
            
            if upperIndex < audioSamples.count {
                let interpolated = audioSamples[lowerIndex] * Float(1.0 - fraction) + 
                                 audioSamples[upperIndex] * Float(fraction)
                stretchedAudio.append(interpolated)
            }
        }
        
        return stretchedAudio
    }
    
    private func convertToWav(_ audioSamples: [Float]) -> Data? {
        // Convert float samples to 16-bit PCM and create WAV file
        let sampleRate = self.sampleRate
        let numChannels = self.channels
        let bitsPerSample = 16
        let bytesPerSample = bitsPerSample / 8
        let blockAlign = numChannels * bytesPerSample
        let byteRate = sampleRate * blockAlign
        
        var data = Data()
        
        // WAV header
        data.append("RIFF".data(using: .utf8)!)
        
        let dataSize = audioSamples.count * bytesPerSample
        let fileSize = dataSize + 44 - 8
        data.append(withUnsafeBytes(of: UInt32(fileSize).littleEndian) { Data($0) })
        
        data.append("WAVE".data(using: .utf8)!)
        data.append("fmt ".data(using: .utf8)!)
        data.append(withUnsafeBytes(of: UInt32(16).littleEndian) { Data($0) })  // fmt chunk size
        data.append(withUnsafeBytes(of: UInt16(1).littleEndian) { Data($0) })   // PCM format
        data.append(withUnsafeBytes(of: UInt16(numChannels).littleEndian) { Data($0) })
        data.append(withUnsafeBytes(of: UInt32(sampleRate).littleEndian) { Data($0) })
        data.append(withUnsafeBytes(of: UInt32(byteRate).littleEndian) { Data($0) })
        data.append(withUnsafeBytes(of: UInt16(blockAlign).littleEndian) { Data($0) })
        data.append(withUnsafeBytes(of: UInt16(bitsPerSample).littleEndian) { Data($0) })
        
        data.append("data".data(using: .utf8)!)
        data.append(withUnsafeBytes(of: UInt32(dataSize).littleEndian) { Data($0) })
        
        // Convert float samples to 16-bit PCM
        for sample in audioSamples {
            let clampedSample = max(-1.0, min(1.0, sample))
            let intSample = Int16(clampedSample * Float(Int16.max))
            data.append(withUnsafeBytes(of: intSample.littleEndian) { Data($0) })
        }
        
        return data
    }
    
    // MARK: - Configuration
    func setSpeechRate(_ rate: Double) {
        speechRate = max(0.5, min(2.0, rate))
        print("🎚️ Speech rate set to: \(speechRate)")
    }
    
    func getCurrentLanguage() -> String {
        return currentLanguage
    }
    
    func isReady() -> Bool {
        return ortSession != nil && !currentLanguage.isEmpty
    }
    
    // MARK: - Helper Methods
    private func getModelPath(for languageCode: String) -> String? {
        return TeskaPiperAssetHelper.getModelPath(for: languageCode)
    }
    
    private func getConfigPath(for languageCode: String) -> String? {
        return TeskaPiperAssetHelper.getConfigPath(for: languageCode)
    }
    
    // MARK: - Cleanup
    private func cleanup() {
        if let session = ortSession {
            OrtReleaseSession(session)
            ortSession = nil
        }
        
        if let memInfo = ortMemoryInfo {
            OrtReleaseMemoryInfo(memInfo)
            ortMemoryInfo = nil
        }
        
        if let allocator = ortAllocator {
            OrtReleaseAllocator(allocator)
            ortAllocator = nil
        }
        
        if let env = ortEnv {
            OrtReleaseEnv(env)
            ortEnv = nil
        }
        
        print("🧹 ONNX Runtime resources cleaned up")
    }
}