import SwiftUI

/// 主 Popover 视图
struct TaskPopoverView: View {
    @StateObject private var taskManager = TaskManager.shared
    
    var body: some View {
        VStack(spacing: 0) {
            // 头部
            headerView
            
            // 内容区
            contentView
        }
        .frame(width: 320)
        .background(
            VisualEffectView(
                material: .popover,
                blendingMode: .behindWindow
            )
        )
    }
    
    private var headerView: some View {
        HStack(spacing: 12) {
            Image(systemName: "brain.head.profile")
                .foregroundColor(.blue)
                .font(.title3)
            
            Text("注意力管理器")
                .font(.headline)
            
            Spacer()
            
            // 设置按钮（Phase 2）
            Button(action: {
                // TODO: 打开设置
            }) {
                Image(systemName: "gearshape")
                    .foregroundColor(.secondary)
                    .font(.body)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(Color(.systemGray6))
    }
    
    private var contentView: some View {
        VStack(spacing: 4) {
            // 当前任务头部
            CurrentTaskHeaderView()
                .padding(.horizontal, 16)
            
            // 任务列表
            TaskListView()
        }
        .padding(.top, 8)
    }
}

/// 视觉效果视图包装器（macOS）
struct VisualEffectView: NSViewRepresentable {
    let material: NSVisualEffectView.Material
    let blendingMode: NSVisualEffectView.BlendingMode
    
    func makeNSView(context: Context) -> NSVisualEffectView {
        let view = NSVisualEffectView()
        view.material = material
        view.blendingMode = blendingMode
        view.state = .active
        return view
    }
    
    func updateNSView(_ nsView: NSVisualEffectView, context: Context) {
        nsView.material = material
        nsView.blendingMode = blendingMode
    }
}
