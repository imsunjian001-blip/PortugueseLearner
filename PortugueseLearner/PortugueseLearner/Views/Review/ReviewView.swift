import SwiftUI

struct ReviewView: View {
    @StateObject private var learningVM = LearningViewModel()
    @StateObject private var speechService = PortugueseSpeechService()
    @State private var showingReviewSession = false
    @State private var reviewWords: [Word] = []
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // 复习概览
                    ReviewOverviewCard(learningVM: learningVM)
                    
                    // 快速复习选项
                    QuickReviewOptions(learningVM: learningVM, showingReviewSession: $showingReviewSession)
                    
                    // 弱项课程
                    WeakLessonsSection(learningVM: learningVM)
                    
                    // 复习历史
                    ReviewHistorySection()
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("复习")
            .sheet(isPresented: $showingReviewSession) {
                ReviewSessionView(words: reviewWords, speechSynthesizer: speechService)
            }
            .onAppear {
                reviewWords = learningVM.getWordsForReview()
            }
        }
    }
}

// 复习概览卡片
struct ReviewOverviewCard: View {
    @ObservedObject var learningVM: LearningViewModel
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                VStack(alignment: .leading) {
                    Text("今日复习")
                        .font(.headline)
                    
                    Text("保持连续学习 \(learningVM.dailyStreak) 天")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Image(systemName: "repeat.circle.fill")
                    .font(.title)
                    .foregroundColor(.purple)
            }
            
            // 复习统计
            HStack(spacing: 16) {
                ReviewStatItem(
                    title: "待复习",
                    value: "\(learningVM.getWordsForReview().count)",
                    color: .orange,
                    icon: "clock.fill"
                )
                
                ReviewStatItem(
                    title: "已掌握",
                    value: "\(learningVM.learnedWords.count)",
                    color: .green,
                    icon: "checkmark.circle.fill"
                )
                
                ReviewStatItem(
                    title: "弱项",
                    value: "\(learningVM.weakLessons.count)",
                    color: .red,
                    icon: "exclamationmark.triangle.fill"
                )
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 3, x: 0, y: 1)
    }
}

// 快速复习选项
struct QuickReviewOptions: View {
    @ObservedObject var learningVM: LearningViewModel
    @Binding var showingReviewSession: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("快速复习")
                .font(.headline)
                .padding(.horizontal, 4)
            
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ReviewOptionCard(
                    title: "智能复习",
                    subtitle: "\(learningVM.getWordsForReview().count)个单词",
                    icon: "brain.head.profile",
                    color: .purple,
                    disabled: learningVM.getWordsForReview().isEmpty
                ) {
                    // 智能复习逻辑
                }
                
                ReviewOptionCard(
                    title: "词汇测验",
                    subtitle: "10个随机单词",
                    icon: "questionmark.circle.fill",
                    color: .blue,
                    disabled: false
                ) {
                    showingReviewSession = true
                }
                
                ReviewOptionCard(
                    title: "弱项练习",
                    subtitle: "\(learningVM.weakLessons.count)个课程",
                    icon: "exclamationmark.triangle.fill",
                    color: .orange,
                    disabled: learningVM.weakLessons.isEmpty
                ) {
                    // 弱项练习逻辑
                }
                
                ReviewOptionCard(
                    title: "全面复习",
                    subtitle: "所有已学单词",
                    icon: "arrow.clockwise.circle.fill",
                    color: .green,
                    disabled: learningVM.learnedWords.isEmpty
                ) {
                    // 全面复习逻辑
                }
            }
        }
    }
}

// 弱项课程部分
struct WeakLessonsSection: View {
    @ObservedObject var learningVM: LearningViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("需要加强的课程")
                    .font(.headline)
                
                Spacer()
                
                if !learningVM.weakLessons.isEmpty {
                    Text("\(learningVM.weakLessons.count)个")
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.orange.opacity(0.2))
                        .foregroundColor(.orange)
                        .cornerRadius(8)
                }
            }
            .padding(.horizontal, 4)
            
            if learningVM.weakLessons.isEmpty {
                EmptyStateView(
                    icon: "checkmark.circle.fill",
                    title: "很棒！",
                    message: "目前没有需要特别加强的课程"
                )
            } else {
                LazyVStack(spacing: 8) {
                    ForEach(learningVM.weakLessons.prefix(3)) { lesson in
                        WeakLessonRow(lesson: lesson, learningVM: learningVM)
                    }
                }
            }
        }
    }
}

// 复习历史部分
struct ReviewHistorySection: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("最近活动")
                .font(.headline)
                .padding(.horizontal, 4)
            
            EmptyStateView(
                icon: "chart.line.uptrend.xyaxis",
                title: "学习统计",
                message: "复习历史功能开发中"
            )
        }
    }
}

// 复习统计项组件
struct ReviewStatItem: View {
    let title: String
    let value: String
    let color: Color
    let icon: String
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(color)
            
            Text(value)
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.primary)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(color.opacity(0.1))
        .cornerRadius(12)
    }
}

// 复习选项卡片
struct ReviewOptionCard: View {
    let title: String
    let subtitle: String
    let icon: String
    let color: Color
    let disabled: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 8) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(disabled ? .gray : color)
                
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(disabled ? .gray : .primary)
                
                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(disabled ? .gray : .secondary)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            .background(disabled ? Color(.systemGray5) : Color(.systemBackground))
            .cornerRadius(12)
            .shadow(color: .black.opacity(disabled ? 0 : 0.1), radius: 3, x: 0, y: 1)
        }
        .disabled(disabled)
        .buttonStyle(PlainButtonStyle())
    }
}

// 弱项课程行
struct WeakLessonRow: View {
    let lesson: Lesson
    @ObservedObject var learningVM: LearningViewModel
    
    private var progress: Double {
        learningVM.getLessonProgress(lesson)
    }
    
    var body: some View {
        HStack {
            Image(systemName: lesson.icon)
                .font(.callout)
                .foregroundColor(.orange)
                .frame(width: 32)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(lesson.title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Text("掌握度: \(Int(progress * 100))%")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            ProgressView(value: progress)
                .progressViewStyle(LinearProgressViewStyle(tint: progressColor))
                .frame(width: 60)
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
    }
    
    private var progressColor: Color {
        switch progress {
        case 0..<0.3: return .red
        case 0.3..<0.6: return .orange
        default: return .green
        }
    }
}



// 预览
struct ReviewView_Previews: PreviewProvider {
    static var previews: some View {
        ReviewView()
    }
}
