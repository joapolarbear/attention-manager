# 前端显示方案设计 (UI_DESIGN.md)

> 本文档描述 Attention Manager 的视觉设计、交互细节和 SwiftUI 实现方案。

---

## 1. 设计原则

1. **清晰性优先** - 当前任务必须一眼识别
2. **极简主义** - 菜单栏空间宝贵，只显示必要信息
3. **一致性** - 符合 macOS Human Interface Guidelines
4. **性能** - 列表平滑滚动，透明度实时计算

---

## 2. 组件结构

```
AttentionManager/
└── Views/
    ├── TaskPopoverView.swift          // 根视图 (Popover 内容)
    │   ├── CurrentTaskHeaderView      // 当前任务区域
    │   └── TaskListView              // 任务列表
    │       └── TaskRowView           // 单条任务行
    └── SettingsView.swift            // 设置页面（Phase 2）
```

---

## 3. CurrentTaskHeaderView（当前任务头部）

### 3.1 布局

```swift
struct CurrentTaskHeaderView: View {
    let task: Task?
    
    var body: some View {
        if let task = task {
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
                
                // 元信息行（项目、优先级、描述）
                if let project = task.project, !project.isEmpty {
                    HStack(spacing: 12) {
                        Text(project)
                            .font(.caption)
                            .foregroundColor(.blue)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.blue.opacity(0.15))
                            .cornerRadius(3)
                        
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
                
                // 描述预览（如果有）
                if let desc = task.description, !desc.isEmpty {
                    Text(desc.prefix(100) + (desc.count > 100 ? "..." : ""))
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                }
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(.systemBackground))
                    .shadow(color: .blue.opacity(0.15), radius: 8, y: 2)
            )
            .padding(.bottom, 8)
        } else {
            // 无当前任务时的占位符
            Text("暂无当前任务")
                .font(.headline)
                .foregroundColor(.secondary)
                .padding()
                .frame(maxWidth: .infinity)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(.systemGray6))
                )
                .padding(.bottom, 8)
        }
    }
}
```

### 3.2 视觉规范

| 属性 | 值 |
|------|-----|
| 背景色 | 浅蓝色渐变：`LinearGradient(colors: [Color.blue.opacity(0.05), Color.blue.opacity(0.15)], ...)` |
| 圆角 | 12pt |
| 阴影 | `shadow(color: .blue.opacity(0.15), radius: 8, y: 2)` |
| 内边距 | 上下 12，左右 16 |

---

## 4. TaskRowView（任务行）

### 4.1 布局

```swift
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
                    Color.blue.opacity(0.06)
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
            // 选择指示器（圆形）
            Circle()
                .fill(isCurrent ? Color.blue : Color.gray.opacity(opacity * 0.6))
                .frame(width: 18, height: 18)
                .overlay(
                    Circle()
                        .stroke(Color(.systemBackground), width: 3)
                )
                .overlay(
                    Image(systemName: isCurrent ? "checkmark" : "")
                        .font(.caption)
                        .foregroundColor(.white)
                )
            
            // 任务信息
            VStack(alignment: .leading, spacing: 4) {
                Text(task.title)
                    .font(.body)
                    .foregroundColor(isCurrent ? .primary : .primary.opacity(opacity))
                    .lineLimit(1)
                
                HStack(spacing: 8) {
                    if let project = task.project {
                        Text(project)
                            .font(.caption)
                            .foregroundColor(.blue.opacity(isCurrent ? 1.0 : opacity * 0.7))
                    }
                    
                    if let priority = task.priority {
                        Text(priority.displayName.prefix(1)) // "高/中/低"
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
            
            // 右侧指示器（可选）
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
        .opacity(opacity) // 全局透明度
        .contentShape(Rectangle()) // 可点击区域覆盖整个行
        .onTapGesture {
            withAnimation(.easeInOut(duration: 0.25)) {
                onTap()
            }
        }
        .contextMenu {
            Button(action: { /* edit */ }) {
                Label("编辑", systemImage: "pencil")
            }
            Button(role: .destructive, action: { /* delete */ }) {
                Label("删除", systemImage: "trash")
            }
        }
    }
}
```

### 4.2 视觉属性表

| 属性 | 当前任务 | 其他任务（衰减） |
|------|----------|------------------|
| 背景 | 浅蓝色渐变 + 边框 | 浅灰色渐变（按 opacity） |
| 圆形指示器 | 蓝色填充 + 对勾 | 灰色（随 opacity 变浅） |
| 标题颜色 | Primary (100%) | Primary (opacity) |
| 项目标签 | 蓝色实心 | 蓝色半透明 |
| 优先级标签 | 彩色实心 | 彩色半透明 |
| 时间文字 | Secondary (100%) | Secondary (opacity) |

---

## 5. TaskListView（任务列表）

```swift
struct TaskListView: View {
    @ObservedObject var taskManager: TaskManager
    @State private var showingAddSheet = false
    
    private var sortedTasks: [Task] {
        taskManager.getSortedTasks()
    }
    
    var body: some View {
        VStack(spacing: 8) {
            // 列表标题
            if !sortedTasks.isEmpty {
                HStack {
                    Text("任务列表")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .bold()
                    Text("(\(sortedTasks.count))")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Spacer()
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
            }
            
            // 任务列表
            if sortedTasks.isEmpty {
                // 空状态
                VStack(spacing: 12) {
                    Image(systemName: "list.bullet.clipboard")
                        .font(.largeTitle)
                        .foregroundColor(.secondary.opacity(0.3))
                    
                    Text("暂无任务")
                    Text("点击下方 + 按钮添加")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 150)
                .padding()
            } else {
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
                                // onTap handler
                                do {
                                    try taskManager.toggleTask(task)
                                } catch {
                                    // TODO: 显示错误提示
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 8)
                }
                .frame(maxHeight: 300) // 限制最大高度
            }
            
            // 分隔线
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
            }
            .padding(.bottom, 8)
        }
        .sheet(isPresented: $showingAddSheet) {
            AddTaskView()
        }
    }
}
```

---

## 6. TaskPopoverView（根视图）

```swift
struct TaskPopoverView: View {
    @StateObject private var taskManager = TaskManager.shared
    @State private var popoverSize: NSSize = .zero
    
    var body: some View {
        VStack(spacing: 0) {
            // 头部：应用名称 + 设置按钮
            HStack {
                Image(systemName: "brain.head.profile")
                    .foregroundColor(.blue)
                Text("注意力管理器")
                    .font(.headline)
                Spacer()
                Button(action: { /* 打开设置 */ }) {
                    Image(systemName: "gearshape")
                        .foregroundColor(.secondary)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(Color(.systemGray6))
            
            // 主要内容区
            VStack(spacing: 4) {
                CurrentTaskHeaderView(task: taskManager.getCurrentTask())
                    .padding(.horizontal, 16)
                
                TaskListView(taskManager: taskManager)
            }
            .padding(.top, 8)
        }
        .frame(width: 320)
        .background(
            VisualEffectView(
                material: .popover,
                blendingMode: .behindWindow
            )
        )
    }
}
```

**注意**：`VisualEffectView` 需要 `NSVisualEffectView` 的 SwiftUI 包装器：

```swift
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
```

---

## 7. 辅助工具

### 7.1 时间格式化

```swift
func relativeTimeString(from date: Date) -> String {
    let now = Date()
    let interval = now.timeIntervalSince(date)
    
    if interval < 60 {
        return "刚刚"
    } else if interval < 3600 {
        let minutes = Int(interval / 60)
        return "\(minutes)分钟前"
    } else if interval < 86400 {
        let hours = Int(interval / 3600)
        return "\(hours)小时前"
    } else if interval < 604800 {
        let days = Int(interval / 86400)
        return "\(days)天前"
    } else {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        return formatter.string(from: date)
    }
}
```

### 7.2 颜色转换

```swift
extension Color {
    init(hex: String) {
        let scanner = Scanner(string: hex)
        var rgb: UInt64 = 0
        scanner.scanHexInt64(&rgb)
        
        let r = Double((rgb >> 16) & 0xFF) / 255.0
        let g = Double((rgb >> 8) & 0xFF) / 255.0
        let b = Double(rgb & 0xFF) / 255.0
        
        self.init(red: r, green: g, blue: b)
    }
}
```

---

## 8. 动画与过渡

### 8.1 激活切换动画

```swift
// 在 TaskRowView 的 onTap 中使用
withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
    onTap()
}
```

**效果**：
- 当前任务高亮平滑过渡
- 列表重新排序动画
- 透明度渐变

### 8.2 Popover 打开动画

在 `MenuBarController` 中：

```swift
popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
NSAnimationContext.runAnimationTrigger(.entrance, true) {
    popover.contentViewController?.view.window?.animator().alphaValue = 1
}
```

---

## 9. 响应式设计

虽然 macOS 应用窗口尺寸固定，但需考虑：

- **任务标题过长**：`lineLimit(1)` + `truncationMode(.tail)`
- **大量任务**：ScrollView + LazyVStack，性能优化
- **暗色模式**：使用系统颜色（`Color.primary`, `Color.secondary`），自动适配
- **动态透明度计算**：每帧刷新，实时响应时间流逝

---

## 10. 可访问性 (Accessibility)

```swift
// 在 TaskRowView 添加
.accessibilityElement(children: .combine)
.accessibilityLabel("\(task.title)")
.accessibilityValue(isCurrent ? "当前任务" : "非当前任务")
.accessibilityHint("点击切换为当前任务")
```

---

## 11. 设计资源

### 11.1 颜色清单

| 名称 | Hex | 用途 |
|------|-----|------|
| Blue Primary | #007AFF | 当前任务高亮、图标 |
| Blue Light | #E8F4FD | 当前任务背景 |
| Orange | #FF9500 | 中优先级标签 |
| Green | #34C759 | 低优先级标签 |
| Red | #FF3B30 | 高优先级标签 |
| Gray | #8E8E93 | 次要文字 |
| Gray6 | #E5E5EA | 背景 |

### 11.2 字体清单

| 元素 | 字体 | 大小 | 粗细 |
|------|------|------|------|
| 当前任务标题 | SF Pro Display | 16pt | Semibold |
| 任务列表标题 | SF Pro Text | 13pt | Regular |
| 元信息 | SF Pro Text | 11pt | Regular |
| 按钮 | SF Pro Text | 13pt | Medium |

---

## 12. 原型代码清单

建议的开发顺序：

1. **MenuBarController.swift** - 菜单栏图标和 Popover 框架
2. **Task.swift** - 数据模型
3. **StorageService.swift** - 存储实现
4. **TaskManager.swift** - 业务逻辑
5. **TaskPopoverView.swift** - 主界面
6. **CurrentTaskHeaderView.swift** - 当前任务视图
7. **TaskRowView.swift** - 单行任务
8. **AddTaskView.swift** - 添加/编辑任务弹窗
9. **动画优化** - 切换动画
10. **测试与调试** - 透明度计算验证

---

*文档版本: v0.1 (2025-12-19)*
