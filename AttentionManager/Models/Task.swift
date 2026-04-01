import Foundation

/// 任务数据模型
struct Task: Identifiable, Codable, Equatable, Hashable {
    /// 唯一标识符
    let id: UUID
    
    /// 任务标题（必填）
    var title: String
    
    /// 任务描述（可选）
    var description: String?
    
    /// 优先级
    var priority: Priority?
    
    /// 创建时间
    var createdAt: Date
    
    /// 最后活跃时间（用于视觉衰减）
    var lastActiveAt: Date
    
    /// 是否当前任务（互斥）
    var isCurrent: Bool
    
    /// 所属项目（Phase 2）
    var project: String?
    
    /// 自定义颜色（Hex 字符串）
    var color: String?
    
    /// 完成状态（Phase 2）
    var isCompleted: Bool
    
    init(
        id: UUID = UUID(),
        title: String,
        description: String? = nil,
        priority: Priority? = nil,
        createdAt: Date = Date(),
        lastActiveAt: Date? = nil,
        isCurrent: Bool = false,
        project: String? = nil,
        color: String? = nil,
        isCompleted: Bool = false
    ) {
        self.id = id
        self.title = title
        self.description = description
        self.priority = priority
        self.createdAt = createdAt
        self.lastActiveAt = lastActiveAt ?? createdAt
        self.isCurrent = isCurrent
        self.project = project
        self.color = color
        self.isCompleted = isCompleted
    }
}

/// 优先级枚举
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
    
    /// 颜色编码
    var color: String {
        switch self {
        case .low: return "#34C759"
        case .medium: return "#FF9500"
        case .high: return "#FF3B30"
        }
    }
}

/// 部分更新结构体（用于 PATCH 操作）
struct TaskUpdate: Codable {
    var title: String?
    var description: String?
    var priority: Priority?
    var project: String?
    var color: String?
    var isCompleted: Bool?
}
