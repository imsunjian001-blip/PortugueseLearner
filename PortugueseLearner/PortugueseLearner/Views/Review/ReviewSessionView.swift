import SwiftUI

struct ReviewSessionView: View {
    let words: [Word]
    @ObservedObject var speechSynthesizer: PortugueseSpeechService
    @Environment(\.presentationMode) var presentationMode
    @State private var currentIndex = 0
    @State private var showAnswer = false
    @State private var sessionCompleted = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 30) {
                if !sessionCompleted && currentIndex < words.count {
                    let word = words[currentIndex]
                    
                    // 复习进度
                    HStack {
                        Text("\(currentIndex + 1)/\(words.count)")
                            .font(.headline)
                            .foregroundColor(.gray)
                        
                        Spacer()
                        
                        Text("复习中")
                            .font(.caption)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.orange.opacity(0.2))
                            .foregroundColor(.orange)
                            .cornerRadius(4)
                    }
                    .padding(.horizontal)
                    
                    // 单词卡片
                    WordCardView(
                        word: word,
                        showAnswer: $showAnswer,
                        onSpeak: {
                            speechSynthesizer.speak(word.portuguese)
                        }
                    )
                    
                    Spacer()
                    
                    // 复习操作按钮
                    VStack(spacing: 12) {
                        if showAnswer {
                            HStack(spacing: 12) {
                                Button("不熟悉") {
                                    // 标记为需要更多复习
                                    goToNextWord()
                                }
                                .buttonStyle(SecondaryButtonStyle())
                                
                                Button("掌握了") {
                                    goToNextWord()
                                }
                                .buttonStyle(PrimaryButtonStyle())
                            }
                        } else {
                            Button("显示答案") {
                                withAnimation {
                                    showAnswer = true
                                }
                            }
                            .buttonStyle(PrimaryButtonStyle())
                        }
                    }
                    .padding(.horizontal)
                } else {
                    // 复习完成
                    ReviewCompletionView(
                        wordsCount: words.count,
                        onComplete: {
                            presentationMode.wrappedValue.dismiss()
                        }
                    )
                }
            }
            .padding()
            .navigationTitle("复习会话")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("退出") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
            }
        }
    }
    
    private func goToNextWord() {
        if currentIndex < words.count - 1 {
            withAnimation {
                currentIndex += 1
                showAnswer = false
            }
        } else {
            sessionCompleted = true
        }
    }
}

// 复习完成视图
struct ReviewCompletionView: View {
    let wordsCount: Int
    let onComplete: () -> Void
    
    var body: some View {
        VStack(spacing: 30) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 80))
                .foregroundColor(.green)
            
            Text("复习完成！")
                .font(.title)
                .fontWeight(.bold)
            
            VStack(spacing: 8) {
                Text("你完成了本次复习")
                    .font(.title2)
                    .foregroundColor(.primary)
                
                Text("共复习了 \(wordsCount) 个单词")
                    .font(.body)
                    .foregroundColor(.secondary)
            }
            
            VStack(spacing: 16) {
                Text("继续保持每天复习的好习惯")
                    .font(.subheadline)
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
                
                Button("完成") {
                    onComplete()
                }
                .buttonStyle(PrimaryButtonStyle())
            }
        }
        .padding()
    }
}

// 复习统计视图
struct ReviewStatsView: View {
    let mastered: Int
    let needsReview: Int
    let total: Int
    
    var body: some View {
        VStack(spacing: 16) {
            Text("复习统计")
                .font(.headline)
            
            HStack(spacing: 20) {
                StatItem(
                    value: "\(mastered)",
                    label: "已掌握",
                    color: .green
                )
                
                StatItem(
                    value: "\(needsReview)",
                    label: "需复习",
                    color: .orange
                )
                
                StatItem(
                    value: "\(total)",
                    label: "总计",
                    color: .blue
                )
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
    }
}

// 统计项组件
struct StatItem: View {
    let value: String
    let label: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(color)
            
            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}



// 预览
struct ReviewSessionView_Previews: PreviewProvider {
    static var previews: some View {
        let sampleWords = [
            Word(portuguese: "Olá", chinese: "你好", pinyin: "奥拉"),
            Word(portuguese: "Obrigado", chinese: "谢谢", pinyin: "奥布里加多"),
            Word(portuguese: "Sim", chinese: "是", pinyin: "辛"),
            Word(portuguese: "Não", chinese: "不是", pinyin: "闹")
        ]
        
        ReviewSessionView(
            words: sampleWords,
            speechSynthesizer: PortugueseSpeechService()
        )
    }
}
