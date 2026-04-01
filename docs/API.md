# API 设计文档 (API.md)

> 本文档定义 Attention Manager 内部模块间的接口，以及未来可能开放的外部 API。

---

## 1. 概述

Attention Manager 目前是单机应用，不提供外部网络 API。本文档主要定义**内部模块接口**，以便未来扩展（如 iCloud 同步、插件系统）。

如果未来需要开放 REST API（例如 Web 控制台），可参考此设计。

---

## 2. 数据模型

### 2.1 Task（任务）

```swift
struct Task: Identifiable, Codable, Equatable {
    /// 唯一标识符
    let id: UUID
    
    /// 任务标题（必填）
    var title: String
    
    /// 任务描述（可选，支持多行文本）
    var description: String?
    
    /// 优先级
    var priority: Priority?
    
    /// 创建时间
    var createdAt: Date
    
    /// 最后活跃时间（用于视觉衰减计算）
    var lastActiveAt: Date
    
    /// 是否当前任务（互斥）
    var isCurrent: Bool
    
    /// 所属项目（Phase 2）
    var project: String?
    
    /// 自定义颜色（Phase 2，Hex 字符串如 "#FF5733"）
    var color: String?
    
    /// 完成状态（Phase 2）
    var isCompleted: Bool = false
    
    /// 预计时长（分钟，Phase 2）
    var estimatedMinutes: Int?
    
    /// 实际时长（分钟，Phase 3，追踪用）
    var actualMinutes: Int?
}

enum Priority: String, Codable, CaseIterable {
    case low = "low"
    case medium = "medium"
    case high = "high"
    
    var displayName: String {
        switch self {
        case .low: return "低"
        case .medium: return "中"
        case .high: return "高"
        }
    }
    
    /// 颜色编码（用于标签显示）
    var color: String {
        switch self {
        case .low: return "#34C759"   // 绿色
        case .medium: return "#FF9500" // 橙色
        case .high: return "#FF3B30"   // 红色
        }
    }
}
```

### 2.2 TaskUpdate（部分更新）

```swift
struct TaskUpdate: Codable {
    var title: String?
    var description: String?
    var priority: Priority?
    var project: String?
    var color: String?
    var isCompleted: Bool?
}
```

### 2.3 TaskFilter（过滤器，Phase 2）

```swift
struct TaskFilter: Codable {
    var project: String?
    var priority: Priority?
    var isCompleted: Bool = false
    var onlyCurrent: Bool = false
}
```

---

## 3. TaskManager API（核心）

### 3.1 概述

`TaskManager` 是唯一的业务逻辑入口，采用 **单例模式**（应用级共享）。

```swift
class TaskManager: ObservableObject {
    static let shared = TaskManager()
    
    @Published private(set) var tasks: [Task] = []
    private let storage: StorageService
}
```

### 3.2 CRUD 操作

#### 3.2.1 创建任务

```swift
/// 创建新任务
/// - Parameters:
///   - title: 标题（必填）
///   - description: 描述（可选）
///   - priority: 优先级（可选，默认 nil）
///   - project: 项目（可选）
/// - Returns: 创建的任务对象
func addTask(
    title: String,
    description: String? = nil,
    priority: Priority? = nil,
    project: String? = nil
) throws -> Task
```

**错误**：
- `TaskError.emptyTitle` - 标题为空
- `StorageError.writeFailed` - 存储失败

**示例**：
```swift
let task = try TaskManager.shared.addTask(
    title: "修复登录 Bug",
    priority: .high
)
```

#### 3.2.2 读取任务

```swift
/// 获取所有任务（已排序）
func getAllTasks() -> [Task]

/// 获取单个任务
func getTask(by id: UUID) -> Task?

/// 获取当前任务（如果有）
func getCurrentTask() -> Task?

/// 获取未完成任务
func getIncompleteTasks() -> [Task]
```

#### 3.2.3 更新任务

```swift
/// 部分更新任务字段
/// - Parameters:
///   - taskId: 任务 ID
///   - updates: 需要更新的字段（非 nil 字段会被更新）
func updateTask(id: UUID, with updates: TaskUpdate) throws

/// 批量更新（用于同步）
func updateTasks(_ tasks: [Task]) throws
```

**示例**：
```swift
try TaskManager.shared.updateTask(id: task.id, with: .init(priority: .medium))
```

#### 3.2.4 删除任务

```swift
/// 删除指定任务
/// - Parameter task: 待删除任务
/// - Throws: 如果任务是当前任务，可选择是否允许删除
func deleteTask(_ task: Task) throws
```

**行为**：
- 如果删除的是当前任务，自动清除 `isCurrent` 标记
- 其他任务 status 不变

### 3.3 当前任务管理

#### 3.3.1 激活任务

```swift
/// 将指定任务设为当前任务（互斥）
/// - Parameter task: 要激活的任务
/// - Throws: 如果任务不存在
func activateTask(_ task: Task) throws
```

**行为**：
1. 将所有任务的 `isCurrent` 设为 `false`
2. 将目标任务的 `isCurrent` 设为 `true`
3. 更新目标任务的 `lastActiveAt = Date()`
4. 触发 `@Published` 通知刷新 UI

#### 3.3.2 取消当前任务

```swift
/// 清除当前任务指针（不删除任务本身）
func deactivateCurrentTask()
```

**行为**：
- 将 `isCurrent = true` 的任务设为 `false`
- 不改变任务的 `lastActiveAt`

#### 3.3.3 切换任务（智能）

```swift
/// 如果参数是当前任务，则取消激活；否则激活它
func toggleTask(_ task: Task) throws
```

**使用场景**：
- 用户快速点击同一任务切换焦点状态

### 3.4 活跃度管理

#### 3.4.1 刷新活跃时间

```swift
/// 更新任务的最后活跃时间
/// - Parameter task: 目标任务
/// - Note: 这个 API 会在以下情况自动调用：
///   - 激活任务时
///   - 任务被点击/查看时
///   - 手动调用（用于自定义场景）
func refreshActiveTime(for task: Task)
```

#### 3.4.2 计算透明度

```swift
/// 获取任务的显示不透明度（0.1 ~ 1.0）
/// - Parameters:
///   - task: 目标任务
///   - fadeStart: 淡化开始时间（默认 30 分钟）
///   - decayThreshold: 衰减到最低的时间（默认 2 小时）
/// - Returns: 不透明度值
func getOpacity(
    for task: Task,
    fadeStart: TimeInterval = 30 * 60,
    decayThreshold: TimeInterval = 2 * 60 * 60
) -> Double
```

**示例**：
```swift
let opacity = TaskManager.shared.getOpacity(for: task)
// 返回 0.1 ~ 1.0 之间
```

### 3.5 排序

```swift
/// 获取排序后的任务列表
/// - 规则：
///   1. 当前任务永远第一
///   2. 其他按 lastActiveAt 倒序（最近活跃的靠前）
///   3. 若 lastActiveAt 相同，则 createdAt 倒序
func getSortedTasks() -> [Task]
```

**算法**：
```swift
tasks.sorted { a, b in
    if a.isCurrent && !b.isCurrent { return true }
    if !a.isCurrent && b.isCurrent { return false }
    if a.lastActiveAt != b.lastActiveAt {
        return a.lastActiveAt > b.lastActiveAt
    }
    return a.createdAt > b.createdAt
}
```

---

## 4. Storage Service API（存储层）

### 4.1 协议定义

```swift
protocol StorageService {
    /// 加载所有任务
    func load() throws -> [Task]
    
    /// 保存所有任务（全量覆盖）
    func save(_ tasks: [Task]) throws
    
    /// 追加单个任务
    func append(_ task: Task) throws
    
    /// 删除单个任务
    func delete(id: UUID) throws
}
```

### 4.2 UserDefaults 实现（Phase 1）

```swift
class UserDefaultsStorage: StorageService {
    private let key = "com.attentionmanager.tasks"
    private let userDefaults: UserDefaults
    
    init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
    }
    
    func load() throws -> [Task] {
        guard let data = userDefaults.data(forKey: key) else {
            return []
        }
        do {
            return try JSONDecoder().decode([Task].self, from: data)
        } catch {
            throw StorageError.decodingFailed
        }
    }
    
    func save(_ tasks: [Task]) throws {
        do {
            let data = try JSONEncoder().encode(tasks)
            userDefaults.set(data, forKey: key)
        } catch {
            throw StorageError.encodingFailed
        }
    }
}
```

### 4.3 错误定义

```swift
enum StorageError: LocalizedError {
    case fileNotFound
    case encodingFailed
    case decodingFailed
    case writeFailed(String)
    
    var errorDescription: String? {
        switch self {
        case .fileNotFound: return "数据文件不存在"
        case .encodingFailed: return "数据编码失败"
        case .decodingFailed: return "数据解码失败"
        case .writeFailed(let msg): return "写入失败: \(msg)"
        }
    }
}

enum TaskError: LocalizedError {
    case emptyTitle
    case taskNotFound
    case cannotDeleteCurrentTask  // 可选策略
    
    var errorDescription: String? {
        // ... 实现
    }
}
```

---

## 5. 未来扩展 API（iCloud/远程）

### 5.1 Sync Service

```swift
protocol SyncService {
    /// 推送本地更改到云端
    func pushChanges(_ tasks: [Task]) async throws
    
    /// 拉取云端更改合并到本地
    func pullChanges(since lastSync: Date) async throws -> [Task]
    
    /// 冲突解决策略
    var conflictResolution: ConflictResolution { get set }
}

enum ConflictResolution {
    case localWins    // 本地优先
    case remoteWins   // 云端优先
    case manual       // 提示用户解决
}
```

### 5.2 REST API（设想）

如果未来开放 Web 控制台或跨平台应用，可提供：

```
GET    /api/v1/tasks               # 列表
POST   /api/v1/tasks               # 创建
GET    /api/v1/tasks/:id           # 详情
PATCH  /api/v1/tasks/:id           # 更新
DELETE /api/v1/tasks/:id           # 删除

POST   /api/v1/tasks/:id/activate  # 激活任务
GET    /api/v1/tasks/current       # 当前任务
```

---

## 6. 事件通知（Event Bus）

### 6.1 事件类型

```swift
enum TaskEvent {
    case taskAdded(Task)
    case taskUpdated(Task)
    case taskDeleted(UUID)  // task id
    case taskActivated(Task)
    case taskDeactivated(UUID)
    case storageError(Error)
}
```

### 6.2 事件发布订阅

```swift
class EventBus {
    static let shared = EventBus()
    private var subscribers: [ObjectIdentifier: (TaskEvent) -> Void] = [:]
    
    func publish(_ event: TaskEvent)
    func subscribe(id: ObjectIdentifier, handler: @escaping (TaskEvent) -> Void)
    func unsubscribe(id: ObjectIdentifier)
}
```

**使用场景**：
- UI 监听事件自动刷新
- 统计模块记录事件
- 通知中心发送本地通知

---

## 7. 版本兼容性

### 7.1 数据迁移

如果 `Task` 模型需要添加字段，需实现：
```swift
extension Task {
    init(from decoder: Decoder) throws {
        // 支持向后兼容：解码时忽略未知字段
        // 使用 `CodingKeys` 和 `defaultValue`
    }
}
```

### 7.2 API 版本

- 存储格式版本号（`storageVersion` 字段）
- 应用启动时检查，必要时执行迁移逻辑

---

## 8. 安全与隐私

- 数据仅本地存储，无网络传输
- UserDefaults key 使用反向 DNS 格式命名（`com.attentionmanager.*`）
- 不收集任何用户数据
- 支持加密存储（Phase 2，使用 Keychain）

---

*文档版本: v0.1 (2025-12-19)*
