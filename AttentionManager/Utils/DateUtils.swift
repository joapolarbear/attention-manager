import Foundation

/// 日期相关辅助函数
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
        formatter.timeStyle = .none
        return formatter.string(from: date)
    }
}

/// 格式化日期为 HH:mm (用于未来扩展)
func timeString(from date: Date) -> String {
    let formatter = DateFormatter()
    formatter.dateFormat = "HH:mm"
    return formatter.string(from: date)
}
