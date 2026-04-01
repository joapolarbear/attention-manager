import SwiftUI

struct TaskRowView: View {
    let task: Task
    let isCurrent: Bool
    let opacity: Double
    let onTap: () -> Void
    
    private var backgroundGradient: LinearGradient {
        if isCurrent {
            return LinearGradient(
                colors: [
                    Color.blue.opacity(0.12),
                    Color.blue.opacity(0.04)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        } else {
            return LinearGradient(
                colors: [
                    Color(.systemBackground).opacity(opacity),
                    Color(.systemGray6).opacity(opacity * 0.3)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        }
    }
    
    private var borderColor: Color {
        isCurrent ? .blue.opacity(0.4) : .clear
    }
    
    var body: some View {
        HStack(spacing: 12) {
            // 选择指示器
            ZStack {
                Circle()
                    .fill(isCurrent ? Color.blue : Color.gray.opacity(opacity * 0.6))
                    .frame(width: 18, height: 18)
                    .overlay(
                        Circle()
                            .stroke(Color(.systemBackground), width: 3)
                    )
                
                if isCurrent {
                    Image(systemName: "checkmark")
                        .font(.caption2)
                        .foregroundColor(.white)
                }
            }
            .transition(.scale)
            
            // 任务信息
            VStack(alignment: .leading, spacing: 4) {
                Text(task.title)
                    .font(.body)
                    .foregroundColor(isCurrent ? .primary : .primary.opacity(opacity))
                    .lineLimit(1)
                
                HStack(spacing: 8) {
                    if let project = task.project, !project.isEmpty {
                        Text(project)
                            .font(.caption)
                            .foregroundColor(.blue.opacity(isCurrent ? 1.0 : opacity * 0.7))
                    }
                    
                    if let priority = task.priority {
                        Text(priority.displayName.prefix(1))
                            .font(.caption2)
                            .foregroundColor(.white)
                            .padding(.horizontal, 4)
                            .padding(.vertical, 2)
                            .background(Color(hex: priority.color).opacity(isCurrent ? 1.0 : opacity))
                            .cornerRadius(2)
                    }
                    
                    Text(relativeTimeString(from: task.lastActiveAt))
                        .font(.caption2)
                        .foregroundColor(.secondary.opacity(opacity))
                }
            }
            
            Spacer()
            
            // 右侧指示器
            if isCurrent {
                Image(systemName: "arrow.up.circle.fill")
                    .foregroundColor(.blue)
                    .font(.title3)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(backgroundGradient)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(borderColor, lineWidth: isCurrent ? 1.5 : 0)
                )
        )
        .opacity(opacity)
        .contentShape(Rectangle())
        .onTapGesture {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                onTap()
            }
        }
        .contextMenu {
            Button(action: {
                // TODO: 编辑
            }) {
                Label("编辑", systemImage: "pencil")
            }
            
            Button(role: .destructive, action: {
                // TODO: 删除
            }) {
                Label("删除", systemImage: "trash")
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(task.title)")
        .accessibilityValue(isCurrent ? "当前任务" : "非当前任务")
        .accessibilityHint("点击切换为当前任务")
    }
}
