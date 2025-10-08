import SwiftUI
import AVFoundation

struct PronunciationSettingsView: View {
    @EnvironmentObject var speechService: PortugueseSpeechService
    @Environment(\.presentationMode) var presentationMode
    @State private var testText = "Olá, como você está?"
    @State private var showingTestAlert = false
    @State private var showingResetConfirmation = false
    
    var body: some View {
        NavigationView {
            Form {
                dialectSection
                genderSection
                speedSection
                pitchSection
                voiceSelectionSection
                testSection
                infoSection
                pronunciationTipsSection
                resetSection
            }
            .navigationTitle("发音设置")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("完成") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
            }
        }
    }
    
    // MARK: - 方言选择部分 - 添加自动测试音
    private var dialectSection: some View {
        Section(
            header: Text("选择葡萄牙语方言"),
            footer: Text(speechService.selectedDialect.description)
        ) {
            ForEach(PortugueseSpeechService.PortugueseDialect.allCases, id: \.self) { dialect in
                dialectRow(dialect)
            }
        }
    }
    
    private func dialectRow(_ dialect: PortugueseSpeechService.PortugueseDialect) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(dialect.displayName)
                    .font(.headline)
                Text(dialect.description)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            Spacer()
            if speechService.selectedDialect == dialect {
                Image(systemName: "checkmark")
                    .foregroundColor(.blue)
                    .font(.headline)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture {
            speechService.changeDialect(dialect)
        }
    }
    
    // MARK: - 语音性别选择 - 添加自动测试音
    private var genderSection: some View {
        Section(
            header: Text("语音性别"),
            footer: Text(speechService.voiceGender.description)
        ) {
            ForEach(PortugueseSpeechService.VoiceGender.allCases, id: \.self) { gender in
                genderRow(gender)
            }
        }
    }
    
    private func genderRow(_ gender: PortugueseSpeechService.VoiceGender) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(gender.displayName)
                    .font(.headline)
                Text(gender.description)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            Spacer()
            if speechService.voiceGender == gender {
                Image(systemName: "checkmark")
                    .foregroundColor(.blue)
                    .font(.headline)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture {
            speechService.changeVoiceGender(gender)
        }
    }
    
    // MARK: - 语速调节
    private var speedSection: some View {
        Section(
            header: Text("语速调节"),
            footer: Text("当前语速: \(Int(speechService.speechRate * 100))%")
        ) {
            VStack(spacing: 16) {
                HStack {
                    Image(systemName: "tortoise")
                        .foregroundColor(.gray)
                    speedSlider
                    Image(systemName: "hare")
                        .foregroundColor(.gray)
                }
                speedLabels
            }
            .padding(.vertical, 8)
        }
    }
    
    private var speedSlider: some View {
        Slider(
            value: $speechService.speechRate,
            in: 0.2...0.8,
            step: 0.05
        ) {
            Text("语速")
        }
    }
    
    private var speedLabels: some View {
        HStack {
            Text("慢")
                .font(.caption)
                .foregroundColor(.secondary)
            Spacer()
            Text("正常")
                .font(.caption)
                .foregroundColor(.secondary)
            Spacer()
            Text("快")
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }
    
    // MARK: - 音调调节
    private var pitchSection: some View {
        Section(
            header: Text("音调调节"),
            footer: Text("当前音调: \(Int(speechService.speechPitch * 100))%")
        ) {
            VStack(spacing: 16) {
                HStack {
                    Image(systemName: "speaker.wave.1")
                        .foregroundColor(.gray)
                    pitchSlider
                    Image(systemName: "speaker.wave.3")
                        .foregroundColor(.gray)
                }
                pitchLabels
            }
            .padding(.vertical, 8)
        }
    }
    
    private var pitchSlider: some View {
        Slider(
            value: $speechService.speechPitch,
            in: 0.5...1.5,
            step: 0.1
        ) {
            Text("音调")
        }
    }
    
    private var pitchLabels: some View {
        HStack {
            Text("低沉")
                .font(.caption)
                .foregroundColor(.secondary)
            Spacer()
            Text("正常")
                .font(.caption)
                .foregroundColor(.secondary)
            Spacer()
            Text("清脆")
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }
    
    // MARK: - 语音选择 - 添加自动测试音
    private var voiceSelectionSection: some View {
        Group {
            if !speechService.filteredVoices.isEmpty {
                Section(
                    header: Text("选择语音"),
                    footer: Text("选择您喜欢的特定语音")
                ) {
                    ForEach(speechService.filteredVoices, id: \.identifier) { voice in
                        voiceRow(voice)
                    }
                    defaultVoiceRow
                }
            }
        }
    }
    
    private func voiceRow(_ voice: AVSpeechSynthesisVoice) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(speechService.getVoiceDisplayName(voice))
                    .font(.headline)
                Text("性别: \(speechService.getVoiceGenderDescription(voice))")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            Spacer()
            if speechService.selectedVoice == voice.identifier {
                Image(systemName: "checkmark")
                    .foregroundColor(.blue)
                    .font(.headline)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture {
            speechService.selectVoice(voice.identifier)
        }
    }
    
    private var defaultVoiceRow: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("系统推荐语音")
                    .font(.headline)
                Text("自动选择最适合的语音")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            Spacer()
            if speechService.selectedVoice == "default" {
                Image(systemName: "checkmark")
                    .foregroundColor(.blue)
                    .font(.headline)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture {
            speechService.selectVoice("default")
            // 自动播放测试音
            speechService.playTestSound()
        }
    }
    
    // MARK: - 语音测试
    private var testSection: some View {
        Section(header: Text("语音测试")) {
            VStack(alignment: .leading, spacing: 12) {
                Text("测试当前发音设置")
                    .font(.headline)
                testTextField
                testButtons
            }
            .padding(.vertical, 8)
        }
    }
    
    private var testTextField: some View {
        TextField("输入要测试的葡萄牙语文本", text: $testText)
            .textFieldStyle(RoundedBorderTextFieldStyle())
    }
    
    private var testButtons: some View {
        HStack {
            Button("播放测试") {
                testPronunciation()
            }
            .buttonStyle(PrimaryButtonStyle())
            
            Button("随机测试") {
                speechService.playTestSound()
            }
            .buttonStyle(SecondaryButtonStyle())
            
            if speechService.isSpeaking {
                Button("停止") {
                    speechService.stop()
                }
                .foregroundColor(.red)
                .padding(8)
                .background(Color.red.opacity(0.1))
                .cornerRadius(8)
            }
        }
    }
    
    // MARK: - 语音信息
    private var infoSection: some View {
        Section(header: Text("语音信息")) {
            VStack(alignment: .leading, spacing: 8) {
                Text("当前语音: \(getCurrentVoiceName())")
                    .font(.subheadline)
                Text("语言: \(speechService.selectedDialect.displayName)")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                Text("性别: \(speechService.voiceGender.displayName)")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                Text("语速: \(Int(speechService.speechRate * 100))%")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                Text("音调: \(Int(speechService.speechPitch * 100))%")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                // 显示可用的语音信息
                if !speechService.availableVoices.isEmpty {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("设备语音支持:")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text("找到 \(speechService.availableVoices.count) 种葡萄牙语语音")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                        Text("当前筛选到 \(speechService.filteredVoices.count) 种匹配语音")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }
            }
            .padding(.vertical, 4)
        }
    }
    
    // MARK: - 发音提示
    private var pronunciationTipsSection: some View {
        Section(header: Text("发音差异提示")) {
            VStack(alignment: .leading, spacing: 12) {
                PronunciationDifferenceRow(
                    word: "你",
                    brazilian: "você",
                    european: "tu",
                    brazilianPronunciation: "沃塞",
                    europeanPronunciation: "图"
                )
                PronunciationDifferenceRow(
                    word: "是",
                    brazilian: "é",
                    european: "és",
                    brazilianPronunciation: "埃",
                    europeanPronunciation: "埃什"
                )
                PronunciationDifferenceRow(
                    word: "谢谢",
                    brazilian: "obrigado",
                    european: "obrigado",
                    brazilianPronunciation: "奥布里加多",
                    europeanPronunciation: "奥布里加杜"
                )
            }
            .padding(.vertical, 4)
        }
    }
    
    // MARK: - 重置设置
    private var resetSection: some View {
        Section {
            Button("恢复默认设置") {
                showingResetConfirmation = true
            }
            .foregroundColor(.red)
            .frame(maxWidth: .infinity, alignment: .center)
        }
        .alert("恢复默认设置", isPresented: $showingResetConfirmation) {
            Button("取消", role: .cancel) { }
            Button("恢复", role: .destructive) {
                speechService.resetToDefaults()
            }
        } message: {
            Text("这将恢复所有发音设置为默认值，包括方言、语速、音调等。")
        }
    }
    
    // MARK: - 辅助方法
    private func testPronunciation() {
        guard !testText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return
        }
        speechService.speak(testText)
    }
    
    private func getCurrentVoiceName() -> String {
        if speechService.selectedVoice != "default",
           let currentVoice = speechService.availableVoices.first(where: { $0.identifier == speechService.selectedVoice }) {
            return speechService.getVoiceDisplayName(currentVoice)
        }
        return "系统推荐语音"
    }
}

// 发音差异行组件
struct PronunciationDifferenceRow: View {
    let word: String
    let brazilian: String
    let european: String
    let brazilianPronunciation: String
    let europeanPronunciation: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(word)
                .font(.headline)
                .foregroundColor(.primary)
            
            HStack(alignment: .top, spacing: 20) {
                brazilianColumn
                europeanColumn
            }
        }
        .padding(.vertical, 4)
    }
    
    private var brazilianColumn: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("巴葡")
                .font(.caption)
                .foregroundColor(.green)
            Text(brazilian)
                .font(.body)
            Text("[\(brazilianPronunciation)]")
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }
    
    private var europeanColumn: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("葡葡")
                .font(.caption)
                .foregroundColor(.blue)
            Text(european)
                .font(.body)
            Text("[\(europeanPronunciation)]")
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }
}

// 预览
struct PronunciationSettingsView_Previews: PreviewProvider {
    static var previews: some View {
        PronunciationSettingsView()
            .environmentObject(PortugueseSpeechService())
    }
}
