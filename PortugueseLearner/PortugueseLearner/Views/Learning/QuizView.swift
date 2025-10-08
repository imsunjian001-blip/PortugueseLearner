import SwiftUI

struct QuizView: View {
    let words: [Word]
    @Environment(\.presentationMode) var presentationMode
    @State private var currentIndex = 0
    @State private var score = 0
    @State private var showResult = false
    @State private var selectedAnswer: String?
    
    var body: some View {
        NavigationView {
            VStack(spacing: 30) {
                if currentIndex < words.count && !showResult {
                    let word = words[currentIndex]
                    
                    // 进度指示器
                    HStack {
                        Text("\(currentIndex + 1)/\(words.count)")
                            .font(.headline)
                            .foregroundColor(.gray)
                        
                        Spacer()
                        
                        Text("得分: \(score)")
                            .font(.headline)
                            .foregroundColor(.blue)
                    }
                    .padding(.horizontal)
                    
                    // 问题卡片
                    VStack(spacing: 20) {
                        Text("这个葡萄牙语单词的意思是？")
                            .font(.title2)
                            .foregroundColor(.primary)
                        
                        Text(word.portuguese)
                            .font(.system(size: 40, weight: .bold))
                            .foregroundColor(.blue)
                            .padding()
                            .background(Color.blue.opacity(0.1))
                            .cornerRadius(15)
                    }
                    .padding()
                    
                    // 选项
                    VStack(spacing: 15) {
                        let options = generateOptions(for: word)
                        
                        ForEach(options, id: \.self) { option in
                            Button(action: {
                                selectedAnswer = option
                                checkAnswer(selected: option, correct: word.chinese)
                            }) {
                                HStack {
                                    Text(option)
                                        .font(.title3)
                                        .foregroundColor(selectedAnswer == option ? .white : .primary)
                                    
                                    Spacer()
                                    
                                    if selectedAnswer == option {
                                        Image(systemName: option == word.chinese ? "checkmark.circle.fill" : "xmark.circle.fill")
                                            .foregroundColor(.white)
                                    }
                                }
                                .padding()
                                .background(
                                    selectedAnswer == option ?
                                    (option == word.chinese ? Color.green : Color.red) :
                                    Color(.systemGray6)
                                )
                                .cornerRadius(10)
                            }
                            .disabled(selectedAnswer != nil)
                        }
                    }
                    .padding(.horizontal)
                    
                    Spacer()
                    
                    // 下一题按钮
                    if selectedAnswer != nil {
                        Button(action: {
                            goToNextQuestion()
                        }) {
                            Text(currentIndex < words.count - 1 ? "下一题" : "查看结果")
                                .font(.title2)
                                .fontWeight(.semibold)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 60)
                                .background(Color.blue)
                                .cornerRadius(15)
                        }
                        .padding(.horizontal)
                    }
                } else {
                    // 测验结果
                    QuizResultView(score: score, total: words.count) {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
            }
            .navigationTitle("词汇测验")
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
    
    private func generateOptions(for word: Word) -> [String] {
        var options = [word.chinese]
        let otherWords = words.filter { $0.id != word.id }.shuffled()
        
        // 添加3个错误选项
        for i in 0..<min(3, otherWords.count) {
            options.append(otherWords[i].chinese)
        }
        
        return options.shuffled()
    }
    
    private func checkAnswer(selected: String, correct: String) {
        if selected == correct {
            score += 1
        }
    }
    
    private func goToNextQuestion() {
        if currentIndex < words.count - 1 {
            currentIndex += 1
            selectedAnswer = nil
        } else {
            showResult = true
        }
    }
}

struct QuizResultView: View {
    let score: Int
    let total: Int
    let onDismiss: () -> Void
    
    var percentage: Double {
        Double(score) / Double(total)
    }
    
    var performanceText: String {
        switch percentage {
        case 0.8...1.0: return "优秀！"
        case 0.6..<0.8: return "很好！"
        case 0.4..<0.6: return "不错"
        default: return "继续加油"
        }
    }
    
    var body: some View {
        VStack(spacing: 30) {
            Image(systemName: percentage >= 0.6 ? "trophy.fill" : "book.fill")
                .font(.system(size: 80))
                .foregroundColor(percentage >= 0.6 ? .orange : .blue)
            
            Text(performanceText)
                .font(.title)
                .fontWeight(.bold)
            
            VStack(spacing: 10) {
                Text("得分: \(score)/\(total)")
                    .font(.title2)
                
                Text("正确率: \(Int(percentage * 100))%")
                    .font(.title3)
                    .foregroundColor(.gray)
            }
            
            Button("完成") {
                onDismiss()
            }
            .buttonStyle(PrimaryButtonStyle())
        }
        .padding()
    }
}

// 预览
struct QuizView_Previews: PreviewProvider {
    static var previews: some View {
        let sampleWords = [
            Word(portuguese: "Olá", chinese: "你好", pinyin: "奥拉"),
            Word(portuguese: "Obrigado", chinese: "谢谢", pinyin: "奥布里加多"),
            Word(portuguese: "Sim", chinese: "是", pinyin: "辛"),
            Word(portuguese: "Não", chinese: "不是", pinyin: "闹")
        ]
        
        QuizView(words: sampleWords)
    }
}
