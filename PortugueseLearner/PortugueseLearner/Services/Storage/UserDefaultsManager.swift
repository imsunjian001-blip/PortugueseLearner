import Foundation

class UserDefaultsManager {
    static let shared = UserDefaultsManager()
    private let userDefaults = UserDefaults.standard
    
    private enum Keys {
        static let learnedWords = "learnedWords"
        static let dailyStreak = "dailyStreak"
        static let lastLearningDate = "lastLearningDate"
    }
    
    // 保存已学单词
    func saveLearnedWords(_ wordIds: Set<UUID>) {
        let stringArray = wordIds.map { $0.uuidString }
        userDefaults.set(stringArray, forKey: Keys.learnedWords)
    }
    
    func loadLearnedWords() -> Set<UUID> {
        guard let stringArray = userDefaults.stringArray(forKey: Keys.learnedWords) else {
            return []
        }
        return Set(stringArray.compactMap { UUID(uuidString: $0) })
    }
    
    // 连续学习天数
    func saveDailyStreak(_ streak: Int) {
        userDefaults.set(streak, forKey: Keys.dailyStreak)
    }
    
    func loadDailyStreak() -> Int {
        return userDefaults.integer(forKey: Keys.dailyStreak)
    }
    
    // 最后学习日期
    func saveLastLearningDate(_ date: Date?) {
        userDefaults.set(date, forKey: Keys.lastLearningDate)
    }
    
    func loadLastLearningDate() -> Date? {
        return userDefaults.object(forKey: Keys.lastLearningDate) as? Date
    }
    
    // 清除所有数据
    func clearAllData() {
        userDefaults.removeObject(forKey: Keys.learnedWords)
        userDefaults.removeObject(forKey: Keys.dailyStreak)
        userDefaults.removeObject(forKey: Keys.lastLearningDate)
    }
}
