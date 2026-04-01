# 需求文档 (REQUIREMENTS.md)

---

## 1. 功能需求 (Functional Requirements)

### 1.1 任务管理

| ID | 需求描述 | 优先级 |
|----|----------|--------|
| FR-01 | 创建任务：输入标题（必填）、描述（可选）、优先级（可选） | Must |
| FR-02 | 删除任务：可删除任一任务，需二次确认 | Must |
| FR-03 | 查看任务列表：以列表形式展示所有任务 | Must |
| FR-04 | 更新任务：编辑任务标题/描述/优先级 | Should |
| FR-05 | 完成状态：可标记任务为完成/未完成（后续可隐藏已完成） | Could |

### 1.2 当前任务指针

| ID | 需求描述 | 优先级 |
|----|----------|--------|
| FR-10 | 激活任务：点击任一任务，将其设为"当前任务" | Must |
| FR-11 | 互斥性：只能有一个任务为当前状态，切换时自动取消其他任务的当前状态 | Must |
| FR-12 | 视觉高亮：当前任务在列表中要有明显标识（背景色、图标、边框） | Must |
| FR-13 | 快速回切：再次点击当前任务可取消激活（或清除指针） | Should |

### 1.3 活跃度衰减

| ID | 需求描述 | 优先级 |
|----|----------|--------|
| FR-20 | 时间记录：每个任务需记录 `lastActiveAt`（最后活跃时间戳） | Must |
| FR-21 | 透明度计算：根据距离上次活跃的时间，动态计算透明度（opacity） | Must |
| FR-22 | 衰减曲线：默认 30 分钟后开始淡化，2小时后最低透明度 10% | Must |
| FR-23 | 可配置：阈值用户在设置中可调整（高级功能，Phase 2） | Could |

**透明度算法公式**：
```swift
let fadeStart: TimeInterval = 30 * 60 // 30分钟
let decayThreshold: TimeInterval = 2 * 60 * 60 // 2小时
let now = Date()
let inactiveDuration = now.timeIntervalSince(lastActiveAt)

if inactiveDuration < fadeStart {
    return 1.0
} else if inactiveDuration > decayThreshold {
    return 0.1
} else {
    let fadeRange = decayThreshold - fadeStart
    let progressed = inactiveDuration - fadeStart
    return 1.0 - (progressed / fadeRange) * 0.9
}
```

### 1.4 列表排序

| ID | 需求描述 | 优先级 |
|----|----------|--------|
| FR-30 | 当前任务始终置顶 | Must |
| FR-31 | 其他任务按 `lastActiveAt` 倒序排列（最近活跃的靠前） | Must |
| FR-32 | 同活跃度的任务，按创建时间倒序 | Should |

---

## 2. 用户界面需求 (UI Requirements)

### 2.1 菜单栏显示

- **图标**：系统默认或自定义，点击后弹出 Popover
- **徽章**：显示待完成任务数（可选，Phase 2）
- **位置**：系统菜单栏右侧

### 2.2 Popover 窗口

**布局结构**（从顶部到底部）：

```
┌─────────────────────────────────────┐
│  [当前任务区域]                      │  ← 高度：固定或自适应
│  🎯 任务标题 (大字体、加粗)           │
│     项目标签（可选）                 │
│     相对时间："3分钟前活跃"          │
├─────────────────────────────────────┤
│  [任务列表标题] "其他任务 (3)"       │
│  ┌─────────────────────────────┐   │
│  │ ◻ 任务1                      │   │  ← 透明度根据衰减计算
│  │   项目标签 · 1小时前         │   │
│  ├─────────────────────────────┤   │
│  │ ◻ 任务2                      │   │
│  │   项目标签 · 3小时前         │   │  ← 透明度更低
│  ├─────────────────────────────┤   │
│  │ ◻ 任务3                      │   │
│  │   项目标签 · 1天前           │   │  ← 透明度最低
│  └─────────────────────────────┘   │
│  [添加任务按钮] "+"                 │
└─────────────────────────────────────┘
```

**尺寸建议**：
- 宽度：320px
- 最大高度：500px（内容过多时滚动）
- 最小高度：当前任务高度 + 1行任务高度

### 2.3 交互元素

| 元素 | 交互 | 反馈 |
|------|------|------|
| 任务行 | 单击 | 切换为当前任务，Popover 稍后自动关闭（或保持） |
| 任务行 | 右键单击 | 上下文菜单：删除、编辑、置顶 |
| 添加按钮 | 单击 | 显示输入框/打开编辑窗口 |
| 当前任务区域 | 点击 | 取消激活（或弹出详情） |

### 2.4 视觉设计

**颜色方案**：
- 当前任务背景：浅蓝色 (#E8F4FD) 或 浅橙色 (#FFF4E6)
- 其他任务背景：白色或浅灰色
- 文字颜色：
  - 当前任务：深色 (#1D1D1F)
  - 其他任务：根据透明度调整，但不低于 #8E8E93
- 强调色：蓝色 (#007AFF) 或橙色 (#FF9500)

**字体**：
- 当前任务标题：SF Pro Display, 16pt, Semibold
- 任务列表：SF Pro Text, 13pt, Regular
- 元信息（项目、时间）：12pt, 文本颜色 #8E8E93

**透明度**：
- 动态计算，范围 0.1 ~ 1.0
- 最低限度 10% 保证可读性

---

## 3. 非功能需求 (Non-Functional Requirements)

| 类别 | 需求 | 优先级 |
|------|------|--------|
| 性能 | Popover 打开延迟 < 200ms | Must |
| 可靠性 | 数据持久化，崩溃不丢失 | Must |
| 隐私 | 数据仅本地存储，无网络请求 | Must |
| 兼容性 | macOS 14.0+ (Sonoma) | Must |
| 可维护性 | 代码清晰，模块分离 | Should |

---

## 4. 技术约束

- **语言**: Swift 5+
- **框架**: SwiftUI (macOS 14.0+)
- **存储**: UserDefaults (Phase 1) → Core Data/SQLite (Phase 2)
- **架构**: MVVM + Combine (或 async/await)
- **部署**: 需代码签名（开发时可跳过）

---

## 5. API 定义（内部）

### 5.1 Task 模型

```swift
struct Task: Identifiable, Codable, Equatable {
    let id: UUID
    var title: String
    var description: String?
    var priority: Priority?  // enum: low, medium, high
    var createdAt: Date
    var lastActiveAt: Date
    var isCurrent: Bool
    var project: String?     // Phase 2
    var color: String?       // Hex color, Phase 2
    
    enum Priority: String, Codable {
        case low, medium, high
    }
}
```

### 5.2 TaskManager 接口（伪代码）

```swift
class TaskManager: ObservableObject {
    @Published var tasks: [Task]
    
    // CRUD
    func addTask(title: String, description: String?) -> Task
    func deleteTask(_ task: Task)
    func updateTask(_ task: Task, with updates: PartialTaskUpdate)
    
    // 激活管理
    func activateTask(_ task: Task)  // 设置 isCurrent = true，其他 false
    func deactivateCurrentTask()    // 清除当前任务
    func getCurrentTask() -> Task?
    
    // 辅助
    func sortedTasks() -> [Task]    // 返回排序后的列表（当前置顶 + 活跃度倒序）
    func refreshActiveTime(for task: Task)  // 更新 lastActiveAt
}
```

### 5.3 StorageService 接口

```swift
protocol StorageService {
    func loadTasks() throws -> [Task]
    func saveTasks(_ tasks: [Task]) throws
}

class UserDefaultsStorage: StorageService { ... }
```

---

## 6. 边界情况处理

| 场景 | 处理 |
|------|------|
| 任务列表为空 | 显示 "暂无任务，点击 + 添加" 提示 |
| 无当前任务 | 所有任务正常显示，透明度根据 `lastActiveAt` 计算 |
| 删除当前任务 | 自动将下一个活跃任务设为当前（或清除） |
| 双击任务 | 视为单机，不重复激活 |
| Popover 关闭 | 状态自动保存，无需额外操作 |
| 系统睡眠/唤醒 | 重新计算透明度（时间更新） |

---

## 7. 验收标准（Test Cases）

### 7.1 任务创建
- [ ] 添加任务后，列表立即显示新任务
- [ ] 新任务创建时间为当前时间，lastActiveAt 也为当前时间
- [ ] 新任务默认不是当前任务（除非它是第一个任务，可选）

### 7.2 任务激活
- [ ] 点击任务 A，A 的 `isCurrent` 变为 true
- [ ] 列表刷新，A 移动到第一位
- [ ] 其他任务的 `isCurrent` 变为 false
- [ ] A 的背景色变为高亮色

### 7.3 透明度计算
- [ ] 刚创建的任务透明度为 1.0
- [ ] 31 分钟后透明度 < 1.0（约 0.95）
- [ ] 1.5 小时后透明度约 0.55
- [ ] 2 小时后透明度为 0.1（不低于）
- [ ] 不同任务透明度独立计算

### 7.4 数据持久化
- [ ] 添加 3 个任务后重启应用，数据还在
- [ ] 当前任务状态被保存（重启后仍是当前）
- [ ] 删除任务后重启，已删除任务不出现

---

## 8. 扩展点（Future Work）

- **阶段 2**：项目分类、标签、搜索
- **阶段 2**：iCloud 同步（多设备）
- **阶段 2**：全局快捷键（如 ⌘⇧A 显示 Popover）
- **阶段 2**：快捷指令（Shortcuts）支持
- **阶段 3**：时间追踪（记录每个任务实际耗时）
- **阶段 3**：统计分析（日报/周报）
- **阶段 3**：AI 建议（何时切换任务、避免超时）

---

*文档版本: v0.1 (2025-12-19)*
