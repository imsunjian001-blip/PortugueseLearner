import SwiftUI

struct ProfileView: View {
    @StateObject private var learningVM = LearningViewModel()
    @StateObject private var speechService = PortugueseSpeechService()
    @State private var showingResetAlert = false
    @State private var showingSettings = false
    @State private var showingPronunciationSettings = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // 用户信息卡片
                    UserProfileCard(learningVM: learningVM)
                    
                    // 学习统计
                    LearningStatsGrid(learningVM: learningVM)
                    
                    // 成就系统
                    AchievementsSection()
                    
                    // 应用设置
                    SettingsSection(
                        showingResetAlert: $showingResetAlert,
                        showingSettings: $showingSettings,
                        showingPronunciationSettings: $showingPronunciationSettings
                    )
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("我的学习")
            .alert("重置学习进度", isPresented: $showingResetAlert) {
                Button("取消", role: .cancel) { }
                Button("重置", role: .destructive) {
                    learningVM.resetProgress()
                }
            } message: {
                Text("这将清除所有学习记录，包括已学单词和进度。此操作无法撤销。")
            }
            .sheet(isPresented: $showingSettings) {
                SettingsView()
            }
            .sheet(isPresented: $showingPronunciationSettings) {
                PronunciationSettingsView()
                    .environmentObject(speechService)
            }
        }
    }
}

// 用户信息卡片
struct UserProfileCard: View {
    @ObservedObject var learningVM: LearningViewModel
    
    var body: some View {
        VStack(spacing: 16) {
            HStack(spacing: 16) {
                // 用户头像
                Image(systemName: "person.circle.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.blue)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("葡萄牙语学习者")
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    Text("已学习 \(learningVM.dailyStreak) 天")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    Text("Level \(calculateLevel())")
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(Color.blue.opacity(0.2))
                        .foregroundColor(.blue)
                        .cornerRadius(4)
                }
                
                Spacer()
            }
            
            // 学习目标进度
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("月度目标")
                        .font(.headline)
                    
                    Spacer()
                    
                    Text("\(Int(learningVM.learningProgress * 100))%")
                        .font(.subheadline)
                        .fontWeight(.medium)
                }
                
                ProgressView(value: learningVM.learningProgress)
                    .progressViewStyle(LinearProgressViewStyle(tint: .blue))
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 3, x: 0, y: 1)
    }
    
    private func calculateLevel() -> Int {
        let learnedWords = learningVM.learnedWords.count
        return min(10, learnedWords / 10 + 1) // 简单等级计算
    }
}

// 学习统计网格
struct LearningStatsGrid: View {
    @ObservedObject var learningVM: LearningViewModel
    
    var body: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            StatCard(
                title: "已学单词",
                value: "\(learningVM.learnedWords.count)",
                subtitle: "总计 \(learningVM.getAllWords().count)",
                color: .green,
                icon: "checkmark.circle.fill"
            )
            
            StatCard(
                title: "完成课程",
                value: "\(learningVM.masteredLessons.count)",
                subtitle: "总计 \(learningVM.lessons.count)",
                color: .blue,
                icon: "book.fill"
            )
            
            StatCard(
                title: "学习天数",
                value: "\(learningVM.dailyStreak)",
                subtitle: "连续学习",
                color: .orange,
                icon: "flame.fill"
            )
            
            StatCard(
                title: "正确率",
                value: "85%",
                subtitle: "平均正确率",
                color: .purple,
                icon: "chart.pie.fill"
            )
        }
    }
}

// 成就系统
struct AchievementsSection: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("成就")
                    .font(.headline)
                
                Spacer()
                
                Text("2/8")
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.orange.opacity(0.2))
                    .foregroundColor(.orange)
                    .cornerRadius(8)
            }
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    AchievementBadge(
                        title: "初学乍练",
                        subtitle: "学习第一个单词",
                        icon: "star.fill",
                        color: .green,
                        unlocked: true
                    )
                    
                    AchievementBadge(
                        title: "持之以恒",
                        subtitle: "连续学习3天",
                        icon: "flame.fill",
                        color: .orange,
                        unlocked: true
                    )
                    
                    AchievementBadge(
                        title: "词汇达人",
                        subtitle: "掌握50个单词",
                        icon: "crown.fill",
                        color: .purple,
                        unlocked: false
                    )
                    
                    AchievementBadge(
                        title: "全科精通",
                        subtitle: "完成所有课程",
                        icon: "trophy.fill",
                        color: .yellow,
                        unlocked: false
                    )
                }
            }
        }
    }
}

// 设置部分
struct SettingsSection: View {
    @Binding var showingResetAlert: Bool
    @Binding var showingSettings: Bool
    @Binding var showingPronunciationSettings: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("设置")
                .font(.headline)
            
            LazyVStack(spacing: 1) {
                SettingsRow(
                    icon: "speaker.wave.2",
                    title: "发音设置",
                    subtitle: "巴葡/葡葡切换",
                    color: .green
                ) {
                    showingPronunciationSettings = true
                }
                
                SettingsRow(
                    icon: "gear",
                    title: "应用设置",
                    color: .blue
                ) {
                    showingSettings = true
                }
                
                SettingsRow(
                    icon: "bell",
                    title: "学习提醒",
                    color: .orange
                ) {
                    // 学习提醒
                }
                
                SettingsRow(
                    icon: "trash",
                    title: "重置进度",
                    color: .red
                ) {
                    showingResetAlert = true
                }
            }
            .background(Color(.systemBackground))
            .cornerRadius(12)
        }
    }
}

// 成就徽章组件
struct AchievementBadge: View {
    let title: String
    let subtitle: String
    let icon: String
    let color: Color
    let unlocked: Bool
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(unlocked ? color : .gray)
                .padding()
                .background(unlocked ? color.opacity(0.2) : Color(.systemGray5))
                .clipShape(Circle())
            
            Text(title)
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(unlocked ? .primary : .gray)
            
            Text(subtitle)
                .font(.caption2)
                .foregroundColor(unlocked ? .secondary : .gray.opacity(0.7))
                .multilineTextAlignment(.center)
        }
        .frame(width: 80)
        .padding(.vertical, 8)
    }
}

// 设置行组件
struct SettingsRow: View {
    let icon: String
    let title: String
    var subtitle: String? = nil
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: icon)
                    .font(.body)
                    .foregroundColor(color)
                    .frame(width: 24)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.body)
                        .foregroundColor(.primary)
                    
                    if let subtitle = subtitle {
                        Text(subtitle)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            .padding()
            .background(Color(.systemBackground))
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// 设置视图
struct SettingsView: View {
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        NavigationView {
            List {
                Section(header: Text("学习设置")) {
                    // 这里可以添加各种设置选项
                }
                
                Section(header: Text("关于")) {
                    HStack {
                        Text("版本")
                        Spacer()
                        Text("1.0.0")
                            .foregroundColor(.secondary)
                    }
                }
            }
            .navigationTitle("设置")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("完成") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
            }
        }
    }
}

// 预览
struct ProfileView_Previews: PreviewProvider {
    static var previews: some View {
        ProfileView()
    }
}
