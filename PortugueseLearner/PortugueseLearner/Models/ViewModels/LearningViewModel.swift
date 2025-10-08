import Foundation
import Combine

@MainActor
class LearningViewModel: ObservableObject {
    @Published var lessons: [Lesson] = []
    @Published var currentLesson: Lesson?
    @Published var learningProgress: Double = 0.0
    @Published var completedLessons: Set<UUID> = []
    @Published var learnedWords: Set<UUID> = []
    @Published var dailyStreak: Int = 0
    @Published var lastLearningDate: Date?
    
    // 初始化时加载课程数据
    init() {
        loadLessons()
        loadUserProgress()
        updateDailyStreak()
    }
    
    func loadLessons() {
        // 硬编码的课程数据 - 以后可以移到JSON文件或数据库中
        lessons = [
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
            ),
            Lesson(
                title: "数字",
                description: "学习数字1-10",
                icon: "number",
                wordCount: 10,
                words: [
                    Word(portuguese: "Um", chinese: "一", pinyin: "乌姆"),
                    Word(portuguese: "Dois", chinese: "二", pinyin: "多伊斯"),
                    Word(portuguese: "Três", chinese: "三", pinyin: "特雷斯"),
                    Word(portuguese: "Quatro", chinese: "四", pinyin: "夸特鲁"),
                    Word(portuguese: "Cinco", chinese: "五", pinyin: "辛库"),
                    Word(portuguese: "Seis", chinese: "六", pinyin: "塞伊斯"),
                    Word(portuguese: "Sete", chinese: "七", pinyin: "塞特"),
                    Word(portuguese: "Oito", chinese: "八", pinyin: "奥伊图"),
                    Word(portuguese: "Nove", chinese: "九", pinyin: "诺维"),
                    Word(portuguese: "Dez", chinese: "十", pinyin: "德兹")
                ]
            ),
            Lesson(
                title: "颜色",
                description: "基本颜色词汇",
                icon: "paintpalette",
                wordCount: 8,
                words: [
                    Word(portuguese: "Vermelho", chinese: "红色", pinyin: "韦尔梅柳"),
                    Word(portuguese: "Azul", chinese: "蓝色", pinyin: "阿祖尔"),
                    Word(portuguese: "Verde", chinese: "绿色", pinyin: "韦尔德"),
                    Word(portuguese: "Amarelo", chinese: "黄色", pinyin: "阿马雷卢"),
                    Word(portuguese: "Preto", chinese: "黑色", pinyin: "普雷图"),
                    Word(portuguese: "Branco", chinese: "白色", pinyin: "布兰库"),
                    Word(portuguese: "Cinza", chinese: "灰色", pinyin: "辛扎"),
                    Word(portuguese: "Rosa", chinese: "粉色", pinyin: "霍扎")
                ]
            )
        ]
    }
    
    func loadUserProgress() {
        // 从UserDefaults加载用户进度
        let savedWords = UserDefaultsManager.shared.loadLearnedWords()
        learnedWords = savedWords
        
        // 加载连续学习天数
        dailyStreak = UserDefaultsManager.shared.loadDailyStreak()
        lastLearningDate = UserDefaultsManager.shared.loadLastLearningDate()
        
        // 计算学习进度
        updateProgress()
    }
    
    func startLesson(_ lesson: Lesson) {
        currentLesson = lesson
        recordLearningActivity()
    }
    
    func completeLesson(_ lesson: Lesson) {
        completedLessons.insert(lesson.id)
        updateProgress()
        saveProgress()
    }
    
    func markWordAsLearned(_ word: Word) {
        learnedWords.insert(word.id)
        updateProgress()
        saveProgress()
        recordLearningActivity()
    }
    
    func unmarkWordAsLearned(_ word: Word) {
        learnedWords.remove(word.id)
        updateProgress()
        saveProgress()
    }
    
    func saveProgress() {
        UserDefaultsManager.shared.saveLearnedWords(learnedWords)
        UserDefaultsManager.shared.saveDailyStreak(dailyStreak)
        UserDefaultsManager.shared.saveLastLearningDate(lastLearningDate)
    }
    
    func resetProgress() {
        learnedWords.removeAll()
        completedLessons.removeAll()
        learningProgress = 0.0
        dailyStreak = 0
        lastLearningDate = nil
        saveProgress()
    }
    
    func getWordsForReview() -> [Word] {
        var reviewWords: [Word] = []
        
        for lesson in lessons {
            for word in lesson.words {
                if learnedWords.contains(word.id) {
                    reviewWords.append(word)
                }
            }
        }
        
        // 随机选择最多5个单词复习
        return Array(reviewWords.shuffled().prefix(5))
    }
    
    func getAllWords() -> [Word] {
        return lessons.flatMap { $0.words }
    }
    
    func getRandomWordsForQuiz(count: Int) -> [Word] {
        let allWords = getAllWords()
        return Array(allWords.shuffled().prefix(count))
    }
    
    func getLessonProgress(_ lesson: Lesson) -> Double {
        let learnedCount = lesson.words.filter { learnedWords.contains($0.id) }.count
        return lesson.words.count > 0 ? Double(learnedCount) / Double(lesson.words.count) : 0.0
    }
    
    func getTodayNewWords() -> Int {
        // 简化实现 - 实际应该基于日期过滤
        // 这里返回一个估计值
        return min(5, getAllWords().count - learnedWords.count)
    }
    
    // 获取今日学习统计
    var todayStats: (newWords: Int, reviewWords: Int, totalWords: Int) {
        return (
            newWords: getTodayNewWords(),
            reviewWords: getWordsForReview().count,
            totalWords: getAllWords().count
        )
    }
    
    // 获取学习概览
    var learningOverview: (learned: Int, total: Int, percentage: Int) {
        let learned = learnedWords.count
        let total = getAllWords().count
        let percentage = total > 0 ? Int((Double(learned) / Double(total)) * 100) : 0
        return (learned: learned, total: total, percentage: percentage)
    }
    
    private func updateProgress() {
        let totalWords = getAllWords().count
        learningProgress = totalWords > 0 ? Double(learnedWords.count) / Double(totalWords) : 0.0
    }
    
    private func recordLearningActivity() {
        let today = Date()
        
        // 检查是否是连续学习
        if let lastDate = lastLearningDate {
            let calendar = Calendar.current
            if calendar.isDateInYesterday(lastDate) {
                // 昨天学习过，连续天数+1
                dailyStreak += 1
            } else if !calendar.isDateInToday(lastDate) {
                // 不是今天也不是昨天，重置连续天数
                dailyStreak = 1
            }
        } else {
            // 第一次学习
            dailyStreak = 1
        }
        
        lastLearningDate = today
        saveProgress()
    }
    
    private func updateDailyStreak() {
        guard let lastDate = lastLearningDate else { return }
        
        let calendar = Calendar.current
        _ = Date() 
        
        // 如果上次学习不是昨天或今天，重置连续天数
        if !calendar.isDateInYesterday(lastDate) && !calendar.isDateInToday(lastDate) {
            dailyStreak = 0
            saveProgress()
        }
    }
    
    // 搜索功能
    func searchWords(_ query: String) -> [Word] {
        guard !query.isEmpty else { return [] }
        
        return getAllWords().filter { word in
            word.portuguese.localizedCaseInsensitiveContains(query) ||
            word.chinese.contains(query) ||
            (word.pinyin?.contains(query) ?? false)
        }
    }
    
    // 按课程分组的学习进度
    var lessonsWithProgress: [(lesson: Lesson, progress: Double)] {
        lessons.map { lesson in
            (lesson: lesson, progress: getLessonProgress(lesson))
        }
    }
    
    // 获取需要重点复习的课程（进度低于50%）
    var weakLessons: [Lesson] {
        lessons.filter { getLessonProgress($0) < 0.5 }
    }
    
    // 获取已掌握的课程（进度100%）
    var masteredLessons: [Lesson] {
        lessons.filter { getLessonProgress($0) == 1.0 }
    }
}
