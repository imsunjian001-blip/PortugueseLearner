import SwiftUI

struct LessonDetailView: View {
    let lesson: Lesson
    @ObservedObject var speechSynthesizer: PortugueseSpeechService
    @EnvironmentObject var learningVM: LearningViewModel
    @State private var currentCard = 0
    @State private var showAnswer = false
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        VStack(spacing: 30) {
            if currentCard < lesson.words.count {
                let word = lesson.words[currentCard]
                
                // 单词卡片
                WordCardView(
                    word: word,
                    showAnswer: $showAnswer,
                    onSpeak: {
                        speechSynthesizer.speak(word.portuguese)
                    }
                )
                
                // 进度指示器
                HStack {
                    ForEach(0..<lesson.words.count, id: \.self) { index in
                        Circle()
                            .fill(index == currentCard ? (showAnswer ? Color.green : Color.blue) : Color.gray.opacity(0.3))
                            .frame(width: 10, height: 10)
                    }
                }
                
                Spacer()
                
                // 导航按钮
                HStack(spacing: 20) {
                    if currentCard > 0 {
                        Button("上一个") {
                            withAnimation {
                                currentCard -= 1
                                showAnswer = false
                            }
                        }
                        .buttonStyle(SecondaryButtonStyle())
                    }
                    
                    Spacer()
                    
                    if currentCard < lesson.words.count - 1 {
                        Button("下一个") {
                            withAnimation {
                                currentCard += 1
                                showAnswer = false
                                learningVM.markWordAsLearned(word)
                            }
                        }
                        .buttonStyle(PrimaryButtonStyle())
                    } else {
                        Button("完成课程") {
                            learningVM.markWordAsLearned(word)
                            presentationMode.wrappedValue.dismiss()
                        }
                        .buttonStyle(PrimaryButtonStyle())
                    }
                }
                .padding(.horizontal)
            }
        }
        .padding()
        .navigationTitle(lesson.title)
        .onAppear {
            // 进入页面时自动朗读第一个单词
            if !lesson.words.isEmpty {
                speechSynthesizer.speak(lesson.words[0].portuguese)
            }
        }
    }
}

// 按钮样式
struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.title2)
            .fontWeight(.semibold)
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 60)
            .background(Color.blue)
            .cornerRadius(15)
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
    }
}

struct SecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.title2)
            .fontWeight(.semibold)
            .foregroundColor(.blue)
            .frame(maxWidth: .infinity)
            .frame(height: 60)
            .background(Color.blue.opacity(0.1))
            .cornerRadius(15)
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
    }
}

// 预览
struct LessonDetailView_Previews: PreviewProvider {
    static var previews: some View {
        let sampleLesson = Lesson(
            title: "示例课程",
            description: "示例描述",
            icon: "book.fill",
            wordCount: 2,
            words: [
                Word(portuguese: "Olá", chinese: "你好", pinyin: "奥拉"),
                Word(portuguese: "Obrigado", chinese: "谢谢", pinyin: "奥布里加多")
            ]
        )
        
        NavigationView {
            LessonDetailView(
                lesson: sampleLesson,
                speechSynthesizer: PortugueseSpeechService()
            )
            .environmentObject(LearningViewModel())
        }
    }
}
