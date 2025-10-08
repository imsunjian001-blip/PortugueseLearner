import Foundation
import AVFoundation
import Combine

@MainActor
class PortugueseSpeechService: NSObject, ObservableObject, AVSpeechSynthesizerDelegate {
    private let synthesizer: AVSpeechSynthesizer
    
    @Published var isSpeaking = false
    @Published var selectedDialect: PortugueseDialect = .brazilian
    @Published var speechRate: Double = 0.4
    @Published var speechPitch: Double = 1.0
    @Published var selectedVoice: String = "default"
    @Published var voiceGender: VoiceGender = .female
    
    enum PortugueseDialect: String, CaseIterable {
        case brazilian = "pt-BR"
        case european = "pt-PT"
        
        var displayName: String {
            switch self {
            case .brazilian:
                return "巴西葡萄牙语"
            case .european:
                return "欧洲葡萄牙语"
            }
        }
        
        var voiceIdentifier: String {
            switch self {
            case .brazilian:
                return "pt-BR"
            case .european:
                return "pt-PT"
            }
        }
        
        var description: String {
            switch self {
            case .brazilian:
                return "巴西口音 - 更柔和，元音更开放"
            case .european:
                return "葡萄牙口音 - 更清晰，辅音更突出"
            }
        }
    }
    
    enum VoiceGender: String, CaseIterable {
        case female = "female"
        case male = "male"
        case `default` = "default"
        
        var displayName: String {
            switch self {
            case .female:
                return "女声"
            case .male:
                return "男声"
            case .default:
                return "默认"
            }
        }
        
        var description: String {
            switch self {
            case .female:
                return "较高音调，更清晰"
            case .male:
                return "较低音调，更沉稳"
            case .default:
                return "系统推荐语音"
            }
        }
    }
    
    // 可用的语音列表
    var availableVoices: [AVSpeechSynthesisVoice] {
        return getAvailableVoices()
    }
    
    // 根据设置筛选的语音 - 修复筛选逻辑
    var filteredVoices: [AVSpeechSynthesisVoice] {
        let voices = availableVoices.filter { voice in
            voice.language.hasPrefix(selectedDialect.voiceIdentifier)
        }
        
        // 如果有特定性别需求，进一步筛选
        if voiceGender != .default {
            return voices.filter { voice in
                if voiceGender == .female {
                    // 优先选择明确标记为女性的语音，如果没有则选择高质量语音
                    return voice.gender == .female || (voice.gender == .unspecified && voice.quality == .enhanced)
                } else {
                    // 优先选择明确标记为男性的语音，如果没有则选择高质量语音
                    return voice.gender == .male || (voice.gender == .unspecified && voice.quality == .enhanced)
                }
            }
        }
        
        return voices
    }
    
    // 获取最佳匹配的语音
    private func getBestMatchingVoice() -> AVSpeechSynthesisVoice? {
        // 如果用户选择了特定语音
        if selectedVoice != "default",
           let voice = availableVoices.first(where: { $0.identifier == selectedVoice }) {
            return voice
        }
        
        // 根据方言和性别筛选
        let matchingVoices = filteredVoices
        
        // 优先选择高质量语音
        if let enhancedVoice = matchingVoices.first(where: { $0.quality == .enhanced }) {
            return enhancedVoice
        }
        
        // 返回第一个匹配的语音
        return matchingVoices.first
    }
    
    override init() {
        self.synthesizer = AVSpeechSynthesizer()
        super.init()
        synthesizer.delegate = self
        loadSpeechPreferences()
    }
    
    func speak(_ text: String, dialect: PortugueseDialect? = nil) {
        synthesizer.stopSpeaking(at: .immediate)
        
        let selectedDialect = dialect ?? self.selectedDialect
        let utterance = AVSpeechUtterance(string: text)
        
        // 设置语音 - 使用修复后的逻辑
        if let voice = getBestMatchingVoice() {
            utterance.voice = voice
        } else if let voice = AVSpeechSynthesisVoice(language: selectedDialect.voiceIdentifier) {
            // 回退到系统默认语音
            utterance.voice = voice
        }
        
        // 设置语音参数
        utterance.rate = Float(speechRate)
        utterance.pitchMultiplier = Float(speechPitch)
        utterance.volume = 1.0
        
        // 根据不同口音微调参数
        switch selectedDialect {
        case .brazilian:
            // 巴西葡萄牙语通常语速稍快
            utterance.rate = Float(speechRate) * 1.1
        case .european:
            // 欧洲葡萄牙语保持原速
            utterance.rate = Float(speechRate)
        }
        
        synthesizer.speak(utterance)
    }
    
    // 播放测试音
    func playTestSound() {
        let testPhrases = [
            "Olá, como você está?",
            "Bom dia!",
            "Obrigado pela ajuda.",
            "Eu falo português.",
            "Até logo!"
        ]
        
        let randomPhrase = testPhrases.randomElement() ?? "Olá"
        speak(randomPhrase)
    }
    
    func stop() {
        synthesizer.stopSpeaking(at: .immediate)
    }
    
    func changeDialect(_ dialect: PortugueseDialect) {
        selectedDialect = dialect
        // 当方言改变时，重置语音选择
        selectedVoice = "default"
        saveSpeechPreferences()
        // 自动播放测试音
        playTestSound()
    }
    
    func changeVoiceGender(_ gender: VoiceGender) {
        voiceGender = gender
        // 当性别改变时，重置语音选择
        selectedVoice = "default"
        saveSpeechPreferences()
        // 自动播放测试音
        playTestSound()
    }
    
    func changeSpeechRate(_ rate: Double) {
        speechRate = rate
        saveSpeechPreferences()
    }
    
    func changeSpeechPitch(_ pitch: Double) {
        speechPitch = pitch
        saveSpeechPreferences()
    }
    
    func selectVoice(_ voiceIdentifier: String) {
        selectedVoice = voiceIdentifier
        saveSpeechPreferences()
        // 自动播放测试音
        playTestSound()
    }
    
    func resetToDefaults() {
        selectedDialect = .brazilian
        speechRate = 0.4
        speechPitch = 1.0
        voiceGender = .female
        selectedVoice = "default"
        saveSpeechPreferences()
    }
    
    // 获取当前设备可用的葡萄牙语语音
    func getAvailableVoices() -> [AVSpeechSynthesisVoice] {
        return AVSpeechSynthesisVoice.speechVoices().filter { voice in
            voice.language.hasPrefix("pt")
        }
    }
    
    // 获取语音的显示名称
    func getVoiceDisplayName(_ voice: AVSpeechSynthesisVoice) -> String {
        var components: [String] = []
        
        // 语音名称
        components.append(voice.name)
        
        // 语音质量
        if voice.quality == .enhanced {
            components.append("高质量")
        }
        
        // 语音性别
        switch voice.gender {
        case .female:
            components.append("女声")
        case .male:
            components.append("男声")
        case .unspecified:
            components.append("未指定")
        @unknown default:
            break
        }
        
        return components.joined(separator: " · ")
    }
    
    // 获取语音的性别描述
    func getVoiceGenderDescription(_ voice: AVSpeechSynthesisVoice) -> String {
        switch voice.gender {
        case .female:
            return "女声"
        case .male:
            return "男声"
        case .unspecified:
            return "未指定"
        @unknown default:
            return "未知"
        }
    }
    
    // 保存用户偏好
    func saveSpeechPreferences() {
        let preferences: [String: Any] = [
            "dialect": selectedDialect.rawValue,
            "speechRate": speechRate,
            "speechPitch": speechPitch,
            "voiceGender": voiceGender.rawValue,
            "selectedVoice": selectedVoice
        ]
        UserDefaults.standard.set(preferences, forKey: "speechPreferences")
    }
    
    // 加载用户偏好
    private func loadSpeechPreferences() {
        if let preferences = UserDefaults.standard.dictionary(forKey: "speechPreferences") {
            if let dialectRaw = preferences["dialect"] as? String,
               let dialect = PortugueseDialect(rawValue: dialectRaw) {
                selectedDialect = dialect
            }
            
            if let rate = preferences["speechRate"] as? Double {
                speechRate = rate
            }
            
            if let pitch = preferences["speechPitch"] as? Double {
                speechPitch = pitch
            }
            
            if let genderRaw = preferences["voiceGender"] as? String,
               let gender = VoiceGender(rawValue: genderRaw) {
                voiceGender = gender
            }
            
            if let voice = preferences["selectedVoice"] as? String {
                selectedVoice = voice
            }
        }
    }
    
    // MARK: - AVSpeechSynthesizerDelegate
    
    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didStart utterance: AVSpeechUtterance) {
        Task { @MainActor in
            self.isSpeaking = true
        }
    }
    
    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        Task { @MainActor in
            self.isSpeaking = false
        }
    }
    
    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        Task { @MainActor in
            self.isSpeaking = false
        }
    }
}
