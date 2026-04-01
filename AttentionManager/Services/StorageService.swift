import Foundation

/// 存储服务协议
protocol StorageService {
    func load() throws -> [Task]
    func save(_ tasks: [Task]) throws
    func append(_ task: Task) throws
    func delete(id: UUID) throws
}

/// 存储错误
enum StorageError: LocalizedError {
    case fileNotFound
    case encodingFailed
    case decodingFailed
    case writeFailed(String)
    
    var errorDescription: String? {
        switch self {
        case .fileNotFound:
            return "数据文件不存在"
        case .encodingFailed:
            return "数据编码失败"
        case .decodingFailed:
            return "数据解码失败"
        case .writeFailed(let msg):
            return "写入失败: \(msg)"
        }
    }
}

/// UserDefaults 存储实现（Phase 1）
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
            let tasks = try JSONDecoder().decode([Task].self, from: data)
            return tasks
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
    
    func append(_ task: Task) throws {
        var tasks = try load()
        tasks.append(task)
        try save(tasks)
    }
    
    func delete(id: UUID) throws {
        var tasks = try load()
        tasks.removeAll { $0.id == id }
        try save(tasks)
    }
}
