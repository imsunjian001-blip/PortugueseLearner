import Foundation
import Combine  // 添加这行来修复错误

struct Lesson: Identifiable {
    let id = UUID()
    let title: String
    let description: String
    let icon: String
    let wordCount: Int
    let words: [Word]
}

struct Word: Identifiable {
    let id = UUID()
    let portuguese: String
    let chinese: String
    let pinyin: String? // 发音提示
}

class LearningData: ObservableObject {
    @Published var lessons: [Lesson] = [
        Lesson(
            title: "发音基础",
            description: "学习葡萄牙语基本发音",
            icon: "waveform.path.ecg",
            wordCount: 4,
            words: [
                Word(portuguese: "A", chinese: "字母A", pinyin: "阿"),
                Word(portuguese: "B", chinese: "字母B", pinyin: "贝"),
                Word(portuguese: "C", chinese: "字母C", pinyin: "色"),
                Word(portuguese: "Olá", chinese: "你好", pinyin: "奥拉")
            ]
        ),
        Lesson(
            title: "日常问候",
            description: "基本问候用语",
            icon: "hand.wave",
            wordCount: 6,
            words: [
                Word(portuguese: "Bom dia", chinese: "早上好", pinyin: "蹦迪亚"),
                Word(portuguese: "Boa tarde", chinese: "下午好", pinyin: "博阿踏了得"),
                Word(portuguese: "Boa noite", chinese: "晚上好", pinyin: "博阿诺伊特"),
                Word(portuguese: "Obrigado", chinese: "谢谢（男性说）", pinyin: "奥布里加多"),
                Word(portuguese: "Obrigada", chinese: "谢谢（女性说）", pinyin: "奥布里加达"),
                Word(portuguese: "De nada", chinese: "不客气", pinyin: "得那达")
            ]
        ),
        Lesson(
            title: "自我介绍",
            description: "学习介绍自己",
            icon: "person.fill",
            wordCount: 5,
            words: [
                Word(portuguese: "Eu sou", chinese: "我是", pinyin: "埃乌搜"),
                Word(portuguese: "Meu nome é", chinese: "我的名字是", pinyin: "没乌弄梅埃"),
                Word(portuguese: "Prazer", chinese: "很高兴认识你", pinyin: "普拉泽了"),
                Word(portuguese: "China", chinese: "中国", pinyin: "希那"),
                Word(portuguese: "Brasil", chinese: "巴西", pinyin: "布拉西欧")
            ]
        )
    ]
    
    @Published var learnedWords: Set<UUID> = []
    
    func markWordAsLearned(_ word: Word) {
        learnedWords.insert(word.id)
    }
    
    // 获取学习进度百分比
    var progressPercentage: Double {
        let totalWords = lessons.reduce(0) { $0 + $1.words.count }
        guard totalWords > 0 else { return 0 }
        return Double(learnedWords.count) / Double(totalWords)
    }
    
    // 获取需要复习的单词
    func getWordsForReview() -> [Word] {
        // 简单的复习逻辑：随机选择一些已学单词
        var allLearnedWords: [Word] = []
        for lesson in lessons {
            for word in lesson.words {
                if learnedWords.contains(word.id) {
                    allLearnedWords.append(word)
                }
            }
        }
        
        // 如果已学单词少于5个，返回所有已学单词
        // 否则随机选择5个
        if allLearnedWords.count <= 5 {
            return allLearnedWords.shuffled()
        } else {
            return Array(allLearnedWords.shuffled().prefix(5))
        }
    }
}
