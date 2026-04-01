import SwiftUI

struct TaskListView: View {
    @EnvironmentObject var taskManager: TaskManager
    @State private var showingAddSheet = false
    
    private var sortedTasks: [Task] {
        taskManager.getSortedTasks()
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // 列表标题
            if !sortedTasks.isEmpty {
                HStack {
                    Text("其他任务")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .bold()
                    Text("(\(sortedTasks.count))")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Spacer()
                }
                .padding(.horizontal, 16)
                .padding(.top, 4)
            }
            
            // 任务列表或空状态
            if sortedTasks.isEmpty {
                emptyStateView
            } else {
                taskListView
            }
            
            Divider()
                .padding(.horizontal, 16)
            
            // 添加按钮
            HStack {
                Spacer()
                Button(action: {
                    showingAddSheet = true
                }) {
                    Label("添加任务", systemImage: "plus.circle.fill")
                        .font(.body)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.small)
                .padding(.trailing, 12)
                .padding(.bottom, 6)
            }
        }
        .sheet(isPresented: $showingAddSheet) {
            AddTaskView()
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 12) {
            Image(systemName: "list.bullet.clipboard")
                .font(.largeTitle)
                .foregroundColor(.secondary.opacity(0.3))
            
            Text("暂无任务")
                .font(.body)
                .foregroundColor(.secondary)
            
            Text("点击下方 + 按钮添加任务")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 150)
        .padding()
    }
    
    private var taskListView: some View {
        ScrollView {
            LazyVStack(spacing: 6) {
                ForEach(sortedTasks) { task in
                    let opacity = taskManager.getOpacity(for: task)
                    let isCurrent = task.isCurrent
                    
                    TaskRowView(
                        task: task,
                        isCurrent: isCurrent,
                        opacity: opacity
                    ) {
                        do {
                            try taskManager.toggleTask(task)
                        } catch {
                            // TODO: 显示错误提示
                            print("Toggle task failed: \(error)")
                        }
                    }
                }
            }
            .padding(.horizontal, 8)
            .padding(.bottom, 4)
        }
        .frame(maxHeight: 300)
    }
}
