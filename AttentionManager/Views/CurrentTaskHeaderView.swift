import SwiftUI

struct CurrentTaskHeaderView: View {
    @EnvironmentObject var taskManager: TaskManager
    
    private var currentTask: Task? {
        taskManager.getCurrentTask()
    }
    
    var body: some View {
        if let task = currentTask {
            VStack(alignment: .leading, spacing: 8) {
                // 图标 + 标题
                HStack(spacing: 12) {
                    Image(systemName: "circle.fill")
                        .foregroundColor(.blue)
                        .font(.title3)
                    
                    Text(task.title)
                        .font(.headline)
                        .lineLimit(2)
                        .foregroundColor(.primary)
                    
                    Spacer()
                    
                    // 活跃时间标签
                    Text(relativeTimeString(from: task.lastActiveAt))
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.blue.opacity(0.1))
                        .cornerRadius(4)
                }
                
                // 元信息行
                metaInfoView(for: task)
                
                // 描述预览（如果有）
                if let desc = task.description, !desc.isEmpty {
                    Text(desc.prefix(100) + (desc.count > 100 ? "…" : ""))
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                }
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color.blue.opacity(0.08),
                                Color.blue.opacity(0.02)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .shadow(color: .blue.opacity(0.12), radius: 6, y: 2)
            )
            .padding(.bottom, 8)
            .transition(.opacity.combined(with: .move(edge: .top)))
        } else {
            // 无当前任务
            Text("暂无当前任务")
                .font(.headline)
                .foregroundColor(.secondary)
                .frame(maxWidth: .infinity)
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(.systemGray6))
                )
                .padding(.bottom, 8)
        }
    }
    
    @ViewBuilder
    private func metaInfoView(for task: Task) -> some View {
        HStack(spacing: 8) {
            if let project = task.project, !project.isEmpty {
                Text(project)
                    .font(.caption)
                    .foregroundColor(.blue)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Color.blue.opacity(0.15))
                    .cornerRadius(3)
            }
            
            if let priority = task.priority {
                Text(priority.displayName)
                    .font(.caption2)
                    .foregroundColor(.white)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Color(hex: priority.color))
                    .cornerRadius(3)
            }
            
            Spacer()
        }
    }
}
