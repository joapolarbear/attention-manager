import SwiftUI

/// 颜色扩展：从 Hex 字符串创建 SwiftUI Color
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        
        let r, g, b, a: Double
        switch hex.count {
        case 3: // RGB (12-bit)
            r = Double((int >> 8) * 17) / 255.0
            g = Double((int >> 4 & 0xF) * 17) / 255.0
            b = Double((int & 0xF) * 17) / 255.0
            a = 1.0
        case 6: // RGB (24-bit)
            r = Double((int >> 16) & 0xFF) / 255.0
            g = Double((int >> 8) & 0xFF) / 255.0
            b = Double(int & 0xFF) / 255.0
            a = 1.0
        case 8: // ARGB (32-bit)
            r = Double((int >> 16) & 0xFF) / 255.0
            g = Double((int >> 8) & 0xFF) / 255.0
            b = Double(int & 0xFF) / 255.0
            a = Double((int >> 24) & 0xFF) / 255.0
        default:
            r = 0
            g = 0
            b = 0
            a = 1
        }
        
        self.init(.sRGB, red: r, green: g, blue: b, opacity: a)
    }
}

/// 透明度计算辅助
struct OpacityCalculator {
    /// 根据不活跃时长计算透明度
    /// - Parameters:
    ///   - inactiveSeconds: 不活跃秒数
    ///   - fadeStart: 开始淡化的秒数（默认 1800 = 30分钟）
    ///   - decayThreshold: 衰减到最低的秒数（默认 7200 = 2小时）
    ///   - minOpacity: 最低透明度（默认 0.1）
    /// - Returns: 透明度值 (minOpacity ~ 1.0)
    static func calculate(
        inactiveSeconds: Double,
        fadeStart: Double = 30 * 60,
        decayThreshold: Double = 2 * 60 * 60,
        minOpacity: Double = 0.1
    ) -> Double {
        if inactiveSeconds < fadeStart {
            return 1.0
        } else if inactiveSeconds > decayThreshold {
            return minOpacity
        } else {
            let fadeRange = decayThreshold - fadeStart
            let progressed = inactiveSeconds - fadeStart
            let opacity = 1.0 - (progressed / fadeRange) * (1.0 - minOpacity)
            return max(minOpacity, opacity)
        }
    }
}
