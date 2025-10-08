import SwiftUI

struct CourseListView: View {
    @StateObject private var learningVM = LearningViewModel()
    @State private var searchText = ""
    @State private var showingQuiz = false
    @State private var showingResetAlert = false
    
    var filteredLessons: [Lesson] {
        if searchText.isEmpty {
            return learningVM.lessons
        } else {
            return learningVM.lessons.filter { lesson in
                lesson.title.localizedCaseInsensitiveContains(searchText) ||
                lesson.description.localizedCaseInsensitiveContains(searchText)
            }
        }
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // 学习概览卡片
                    LearningOverviewCard(learningVM: learningVM)
                    
                    // 课程列表
                    LazyVStack(spacing: 12) {
                        ForEach(filteredLessons) { lesson in
                            NavigationLink(
                                destination: LessonDetailViewWrapper(lesson: lesson)
                            ) {
                                LessonCardView(lesson: lesson, learningVM: learningVM)
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.vertical)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("课程")
            .searchable(text: $searchText, prompt: "搜索课程...")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button(action: {
                            showingQuiz = true
                        }) {
                            Label("开始测验", systemImage: "questionmark.circle")
                        }
                        
                        Button(role: .destructive, action: {
                            showingResetAlert = true
                        }) {
                            Label("重置进度", systemImage: "trash")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                }
            }
            .sheet(isPresented: $showingQuiz) {
                QuizView(words: learningVM.getRandomWordsForQuiz(count: 10))
            }
            .alert("重置进度", isPresented: $showingResetAlert) {
                Button("取消", role: .cancel) { }
                Button("重置", role: .destructive) {
                    learningVM.resetProgress()
                }
            } message: {
                Text("这将清除所有学习记录")
            }
        }
    }
}

// 包装器组件，用于处理依赖注入
struct LessonDetailViewWrapper: View {
    let lesson: Lesson
    @StateObject private var speechService = PortugueseSpeechService()
    
    var body: some View {
        LessonDetailView(lesson: lesson, speechSynthesizer: speechService)
            .environmentObject(LearningViewModel()) // 确保传递环境对象
    }
}

// 学习概览卡片
struct LearningOverviewCard: View {
    @ObservedObject var learningVM: LearningViewModel
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                VStack(alignment: .leading) {
                    Text("学习概览")
                        .font(.headline)
                    
                    Text("连续学习 \(learningVM.dailyStreak) 天")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                // 进度环
                ZStack {
                    Circle()
                        .stroke(Color(.systemGray5), lineWidth: 8)
                    
                    Circle()
                        .trim(from: 0, to: learningVM.learningProgress)
                        .stroke(Color.blue, lineWidth: 8)
                        .rotationEffect(.degrees(-90))
                    
                    Text("\(Int(learningVM.learningProgress * 100))%")
                        .font(.system(size: 14, weight: .bold))
                }
                .frame(width: 50, height: 50)
            }
            
            // 学习统计
            HStack {
                StatItemView(title: "已学", value: "\(learningVM.learnedWords.count)", color: .green)
                StatItemView(title: "总计", value: "\(learningVM.getAllWords().count)", color: .blue)
                StatItemView(title: "课程", value: "\(learningVM.lessons.count)", color: .orange)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .padding(.horizontal)
    }
}

// 课程卡片
struct LessonCardView: View {
    let lesson: Lesson
    @ObservedObject var learningVM: LearningViewModel
    
    private var progress: Double {
        learningVM.getLessonProgress(lesson)
    }
    
    var body: some View {
        HStack(spacing: 16) {
            // 图标
            Image(systemName: lesson.icon)
                .font(.title2)
                .foregroundColor(.blue)
                .frame(width: 40)
            
            // 课程信息
            VStack(alignment: .leading, spacing: 4) {
                Text(lesson.title)
                    .font(.headline)
                
                Text(lesson.description)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                ProgressView(value: progress)
                    .padding(.top, 4)
            }
            
            Spacer()
            
            // 单词数量
            Text("\(lesson.words.count)词")
                .font(.caption)
                .padding(6)
                .background(Color.blue.opacity(0.1))
                .cornerRadius(6)
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
    }
}

// 统计项
struct StatItemView: View {
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(size: 16, weight: .bold))
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

// 预览
struct CourseListView_Previews: PreviewProvider {
    static var previews: some View {
        CourseListView()
    }
}
