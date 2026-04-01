import Foundation
import Combine

/// 任务管理错误
enum TaskError: LocalizedError {
    case emptyTitle
    case taskNotFound
    case cannotDeleteCurrentTask
    
    var errorDescription: String? {
        switch self {
        case .emptyTitle:
            return "任务标题不能为空"
        case .taskNotFound:
            return "任务不存在"
        case .cannotDeleteCurrentTask:
            return "无法删除当前任务"
        }
    }
}

/// 任务管理器（单例）
class TaskManager: ObservableObject {
    static let shared = TaskManager()
    
    @Published private(set) var tasks: [Task] = []
    
    private let storage: StorageService
    
    init(storage: StorageService = UserDefaultsStorage()) {
        self.storage = storage
        load()
    }
    
    // MARK: - CRUD Operations
    
    /// 创建新任务
    func addTask(
        title: String,
        description: String? = nil,
        priority: Priority? = nil,
        project: String? = nil
    ) throws -> Task {
        guard !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw TaskError.emptyTitle
        }
        
        let now = Date()
        let task = Task(
            title: title.trimmingCharacters(in: .whitespacesAndNewlines),
            description: description,
            priority: priority,
            createdAt: now,
            lastActiveAt: now,
            isCurrent: false,
            project: project
        )
        
        try storage.append(task)
        load()
        return task
    }
    
    /// 获取单个任务
    func getTask(by id: UUID) -> Task? {
        tasks.first { $0.id == id }
    }
    
    /// 更新任务（部分更新）
    func updateTask(id: UUID, with updates: TaskUpdate) throws {
        guard var task = tasks.first(where: { $0.id == id }) else {
            throw TaskError.taskNotFound
        }
        
        if let title = updates.title {
            task.title = title
        }
        if let desc = updates.description {
            task.description = desc
        }
        if let priority = updates.priority {
            task.priority = priority
        }
        if let project = updates.project {
            task.project = project
        }
        if let color = updates.color {
            task.color = color
        }
        if let isCompleted = updates.isCompleted {
            task.isCompleted = isCompleted
        }
        
        try storage.save(tasks) // 全量保存（简化）
        load()
    }
    
    /// 删除任务
    func deleteTask(_ task: Task) throws {
        if task.isCurrent {
            throw TaskError.cannotDeleteCurrentTask
        }
        try storage.delete(id: task.id)
        load()
    }
    
    /// 强制删除当前任务（内部使用）
    func forceDeleteCurrentTask() throws {
        guard let current = getCurrentTask() else { return }
        try storage.delete(id: current.id)
        load()
    }
    
    // MARK: - Current Task Management
    
    /// 获取当前任务
    func getCurrentTask() -> Task? {
        tasks.first { $0.isCurrent }
    }
    
    /// 激活任务（互斥）
    func activateTask(_ task: Task) throws {
        // 1. 清除所有任务的 isCurrent
        var updated = tasks.map { t in
            var new = t
            new.isCurrent = false
            return new
        }
        
        // 2. 设置目标任务为当前
        guard let index = updated.firstIndex(where: { $0.id == task.id }) else {
            throw TaskError.taskNotFound
        }
        updated[index].isCurrent = true
        updated[index].lastActiveAt = Date()
        
        try storage.save(updated)
        load()
    }
    
    /// 切换任务（智能）
    func toggleTask(_ task: Task) throws {
        if task.isCurrent {
            // 如果是当前任务，取消激活
            deactivateCurrentTask()
        } else {
            try activateTask(task)
        }
    }
    
    /// 取消当前任务
    func deactivateCurrentTask() throws {
        let current = getCurrentTask()
        guard current != nil else { return }
        
        var updated = tasks.map { t in
            var new = t
            new.isCurrent = false
            return new
        }
        
        try storage.save(updated)
        load()
    }
    
    // MARK: - Active Time Management
    
    /// 刷新任务活跃时间
    func refreshActiveTime(for task: Task) {
        guard var updatedTask = tasks.first(where: { $0.id == task.id }) else { return }
        updatedTask.lastActiveAt = Date()
        
        do {
            try storage.save(tasks)
            load()
        } catch {
            // TODO: 处理错误
            print("Failed to refresh active time: \(error)")
        }
    }
    
    // MARK: - Sorting & Filtering
    
    /// 获取排序后的任务列表
    func getSortedTasks() -> [Task] {
        tasks.sorted { a, b in
            // 1. 当前任务永远第一
            if a.isCurrent && !b.isCurrent { return true }
            if !a.isCurrent && b.isCurrent { return false }
            
            // 2. 按 lastActiveAt 倒序
            if a.lastActiveAt != b.lastActiveAt {
                return a.lastActiveAt > b.lastActiveAt
            }
            
            // 3. 按 createdAt 倒序
            return a.createdAt > b.createdAt
        }
    }
    
    /// 获取未完成任务
    func getIncompleteTasks() -> [Task] {
        tasks.filter { !$0.isCompleted }
    }
    
    // MARK: - Helper
    
    /// 计算透明度（0.1 ~ 1.0）
    func getOpacity(
        for task: Task,
        fadeStart: TimeInterval = 30 * 60,
        decayThreshold: TimeInterval = 2 * 60 * 60
    ) -> Double {
        let now = Date()
        let inactiveDuration = now.timeIntervalSince(task.lastActiveAt)
        
        if inactiveDuration < fadeStart {
            return 1.0
        } else if inactiveDuration > decayThreshold {
            return 0.1
        } else {
            let fadeRange = decayThreshold - fadeStart
            let progressed = inactiveDuration - fadeStart
            let opacity = 1.0 - (progressed / fadeRange) * 0.9
            return max(0.1, opacity)
        }
    }
    
    // MARK: - Private
    
    private func load() {
        do {
            tasks = try storage.load()
        } catch {
            tasks = []
            print("Failed to load tasks: \(error)")
        }
    }
}
