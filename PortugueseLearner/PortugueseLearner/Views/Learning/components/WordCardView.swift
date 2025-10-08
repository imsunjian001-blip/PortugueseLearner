import SwiftUI

struct WordCardView: View {
    let word: Word
    @Binding var showAnswer: Bool
    let onSpeak: () -> Void
    
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20)
                .fill(showAnswer ? Color.green : Color.blue)
                .frame(height: 250)
                .shadow(radius: 5)
            
            VStack(spacing: 25) {
                Text(word.portuguese)
                    .font(.system(size: 50, weight: .bold))
                    .foregroundColor(.white)
                
                if showAnswer {
                    VStack(spacing: 15) {
                        Text(word.chinese)
                            .font(.title2)
                            .foregroundColor(.white)
                        
                        if let pinyin = word.pinyin {
                            Text("[\(pinyin)]")
                                .font(.title3)
                                .foregroundColor(.white.opacity(0.8))
                        }
                    }
                    .transition(.scale.combined(with: .opacity))
                } else {
                    Text("点击显示答案")
                        .font(.title2)
                        .foregroundColor(.white.opacity(0.7))
                        .transition(.opacity)
                }
                
                HStack(spacing: 30) {
                    Button(action: onSpeak) {
                        Image(systemName: "speaker.wave.2.fill")
                            .font(.title)
                            .foregroundColor(.white)
                            .padding()
                            .background(Circle().fill(Color.white.opacity(0.2)))
                    }
                    
                    Button(action: {
                        withAnimation(.spring()) {
                            showAnswer.toggle()
                        }
                    }) {
                        Image(systemName: showAnswer ? "eye.slash.fill" : "eye.fill")
                            .font(.title)
                            .foregroundColor(.white)
                            .padding()
                            .background(Circle().fill(Color.white.opacity(0.2)))
                    }
                }
            }
        }
        .padding(.horizontal)
        .onTapGesture {
            withAnimation(.spring()) {
                showAnswer.toggle()
            }
        }
    }
}

// 预览
struct WordCardView_Previews: PreviewProvider {
    static var previews: some View {
        WordCardView(
            word: Word(portuguese: "Olá", chinese: "你好", pinyin: "奥拉"),
            showAnswer: .constant(false),
            onSpeak: {}
        )
    }
}
