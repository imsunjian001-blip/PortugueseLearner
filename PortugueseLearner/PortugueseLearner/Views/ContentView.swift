import SwiftUI

struct ContentView: View {
    @StateObject private var learningVM = LearningViewModel()
    @StateObject private var speechService = PortugueseSpeechService()
    @State private var currentTab = 0
    
    var body: some View {
        TabView(selection: $currentTab) {
            // 主页
            HomeView(currentTab: $currentTab, learningVM: learningVM)
                .tabItem {
                    Image(systemName: "house.fill")
                    Text("主页")
                }
                .tag(0)
            
            // 课程页面
            CourseListView()
                .tabItem {
                    Image(systemName: "book.fill")
                    Text("课程")
                }
                .tag(1)
            
            // 复习页面
            ReviewView()
                .tabItem {
                    Image(systemName: "repeat")
                    Text("复习")
                }
                .tag(2)
            
            // 个人页面
            ProfileView()
                .tabItem {
                    Image(systemName: "person.fill")
                    Text("我的")
                }
                .tag(3)
        }
        .accentColor(.blue)
        .environmentObject(learningVM)
        .environmentObject(speechService)
    }
}

// 主页视图
struct HomeView: View {
    @Binding var currentTab: Int
    @ObservedObject var learningVM: LearningViewModel
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // 欢迎横幅
                    WelcomeBanner(learningVM: learningVM)
                    
                    // 今日学习目标
                    DailyGoalCard(learningVM: learningVM)
                    
                    // 快速操作
                    QuickActionsGrid(currentTab: $currentTab, learningVM: learningVM)
                    
                    // 学习统计
                    LearningStatsSection(learningVM: learningVM)
                    
                    // 推荐课程
                    RecommendedLessonsSection(learningVM: learningVM, currentTab: $currentTab)
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("葡萄牙语学习")
        }
    }
}

// 欢迎横幅
struct WelcomeBanner: View {
    @ObservedObject var learningVM: LearningViewModel
    
    var body: some View {
        VStack(spacing: 16) {
            HStack(spacing: 16) {
                Image(systemName: "globe.europe.portugal")
                    .font(.system(size: 50))
                    .foregroundColor(.white)
                    .frame(width: 60, height: 60)
                    .background(LinearGradient(
                        colors: [.blue, .purple],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ))
                    .clipShape(Circle())
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("欢迎回来！")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                    
                    Text("继续你的葡萄牙语之旅")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.8))
                    
                    if learningVM.dailyStreak > 0 {
                        Text("连续学习 \(learningVM.dailyStreak) 天")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.9))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(Color.white.opacity(0.2))
                            .cornerRadius(4)
                    }
                }
                
                Spacer()
            }
            
            // 整体进度
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("学习进度")
                        .font(.headline)
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    Text("\(Int(learningVM.learningProgress * 100))%")
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                }
                
                ProgressView(value: learningVM.learningProgress)
                    .progressViewStyle(LinearProgressViewStyle(tint: .white))
            }
        }
        .padding()
        .background(LinearGradient(
            colors: [.blue, .purple],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        ))
        .cornerRadius(16)
        .shadow(color: .blue.opacity(0.3), radius: 8, x: 0, y: 4)
    }
}

// 每日目标卡片
struct DailyGoalCard: View {
    @ObservedObject var learningVM: LearningViewModel
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("今日目标")
                        .font(.headline)
                        .foregroundColor(.primary)
                    
                    Text("完成今日学习任务")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Image(systemName: "target")
                    .font(.title2)
                    .foregroundColor(.orange)
            }
            
            HStack(spacing: 16) {
                GoalProgressItem(
                    title: "新单词",
                    target: 5,
                    completed: min(5, learningVM.getTodayNewWords()),
                    color: .green
                )
                
                GoalProgressItem(
                    title: "复习",
                    target: 10,
                    completed: min(10, learningVM.getWordsForReview().count),
                    color: .blue
                )
                
                GoalProgressItem(
                    title: "课程",
                    target: 1,
                    completed: learningVM.completedLessons.isEmpty ? 0 : 1,
                    color: .purple
                )
            }
            
            Button(action: {
                // 开始今日学习
            }) {
                Text("开始今日学习")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(LinearGradient(
                        colors: [.blue, .purple],
                        startPoint: .leading,
                        endPoint: .trailing
                    ))
                    .cornerRadius(12)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 3, x: 0, y: 2)
    }
}

// 目标进度项
struct GoalProgressItem: View {
    let title: String
    let target: Int
    let completed: Int
    let color: Color
    
    var progress: Double {
        Double(completed) / Double(target)
    }
    
    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .stroke(color.opacity(0.2), lineWidth: 6)
                    .frame(width: 50, height: 50)
                
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(color, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                    .frame(width: 50, height: 50)
                    .rotationEffect(.degrees(-90))
                
                Text("\(completed)")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(color)
            }
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

// 快速操作网格
struct QuickActionsGrid: View {
    @Binding var currentTab: Int
    @ObservedObject var learningVM: LearningViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("快速开始")
                .font(.headline)
                .padding(.horizontal, 4)
            
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                QuickActionButton(
                    title: "继续学习",
                    subtitle: "上次进度",
                    icon: "play.circle.fill",
                    color: .blue,
                    badge: nil
                ) {
                    // 继续上次学习
                    currentTab = 1
                }
                
                QuickActionButton(
                    title: "今日复习",
                    subtitle: "\(learningVM.getWordsForReview().count)个单词",
                    icon: "repeat.circle.fill",
                    color: .green,
                    badge: learningVM.getWordsForReview().count > 0 ? "\(learningVM.getWordsForReview().count)" : nil
                ) {
                    currentTab = 2
                }
                
                QuickActionButton(
                    title: "词汇测验",
                    subtitle: "测试知识",
                    icon: "questionmark.circle.fill",
                    color: .orange,
                    badge: nil
                ) {
                    // 开始测验
                }
                
                QuickActionButton(
                    title: "我的进度",
                    subtitle: "查看统计",
                    icon: "chart.bar.fill",
                    color: .purple,
                    badge: nil
                ) {
                    currentTab = 3
                }
            }
        }
    }
}

// 快速操作按钮
struct QuickActionButton: View {
    let title: String
    let subtitle: String
    let icon: String
    let color: Color
    let badge: String?
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: icon)
                        .font(.title2)
                        .foregroundColor(color)
                    
                    Spacer()
                    
                    if let badge = badge {
                        Text(badge)
                            .font(.caption2)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(color)
                            .clipShape(Capsule())
                    }
                }
                
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                
                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(1)
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(.systemBackground))
            .cornerRadius(12)
            .shadow(color: .black.opacity(0.1), radius: 3, x: 0, y: 1)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// 学习统计部分
struct LearningStatsSection: View {
    @ObservedObject var learningVM: LearningViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("学习统计")
                .font(.headline)
                .padding(.horizontal, 4)
            
            HStack(spacing: 12) {
                StatCard(
                    title: "已学单词",
                    value: "\(learningVM.learnedWords.count)",
                    subtitle: "总计 \(learningVM.getAllWords().count)",
                    color: .green,
                    icon: "checkmark.circle.fill"
                )
                
                StatCard(
                    title: "学习天数",
                    value: "\(learningVM.dailyStreak)",
                    subtitle: "连续学习",
                    color: .orange,
                    icon: "flame.fill"
                )
            }
            
            HStack(spacing: 12) {
                StatCard(
                    title: "完成课程",
                    value: "\(learningVM.masteredLessons.count)",
                    subtitle: "总计 \(learningVM.lessons.count)",
                    color: .blue,
                    icon: "book.fill"
                )
                
                StatCard(
                    title: "弱项课程",
                    value: "\(learningVM.weakLessons.count)",
                    subtitle: "需要加强",
                    color: .red,
                    icon: "exclamationmark.triangle.fill"
                )
            }
        }
    }
}

// 推荐课程部分
struct RecommendedLessonsSection: View {
    @ObservedObject var learningVM: LearningViewModel
    @Binding var currentTab: Int
    
    var recommendedLessons: [Lesson] {
        // 推荐未完成或进度较低的课程
        return learningVM.lessons
            .filter { learningVM.getLessonProgress($0) < 0.8 }
            .sorted { learningVM.getLessonProgress($0) < learningVM.getLessonProgress($1) }
            .prefix(2)
            .map { $0 }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("推荐课程")
                    .font(.headline)
                
                Spacer()
                
                if !recommendedLessons.isEmpty {
                    Button("查看全部") {
                        currentTab = 1
                    }
                    .font(.subheadline)
                    .foregroundColor(.blue)
                }
            }
            .padding(.horizontal, 4)
            
            if recommendedLessons.isEmpty {
                EmptyStateView(
                    icon: "checkmark.circle.fill",
                    title: "很棒！",
                    message: "你已经完成了所有推荐课程"
                )
            } else {
                LazyVStack(spacing: 8) {
                    ForEach(recommendedLessons) { lesson in
                        RecommendedLessonRow(lesson: lesson, learningVM: learningVM)
                    }
                }
            }
        }
    }
}

// 推荐课程行
struct RecommendedLessonRow: View {
    let lesson: Lesson
    @ObservedObject var learningVM: LearningViewModel
    
    private var progress: Double {
        learningVM.getLessonProgress(lesson)
    }
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: lesson.icon)
                .font(.title3)
                .foregroundColor(.blue)
                .frame(width: 40)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(lesson.title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Text("进度: \(Int(progress * 100))%")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                ProgressView(value: progress)
                    .progressViewStyle(LinearProgressViewStyle(tint: progressColor))
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(.gray)
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
    }
    
    private var progressColor: Color {
        switch progress {
        case 0..<0.3: return .red
        case 0.3..<0.6: return .orange
        case 0.6..<0.8: return .yellow
        default: return .green
        }
    }
}

// 预览代码
struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
