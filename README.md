# Attention Manager (注意力管理器)

一个为多线程工作者设计的 macOS 菜单栏应用，帮助管理注意力，明确当前焦点任务。

> 🎯 **核心功能**：多任务管理 + 当前指针 + 活跃度视觉衰减

---

## ✨ 特点

- **🍎 原生 macOS 体验** - 基于 SwiftUI + Swift，完美集成菜单栏
- **👀 注意力可视化** - 当前任务高亮，不活跃任务自动淡化
- **⚡ 极简交互** - 点击即可切换任务，零学习成本
- **🔒 隐私优先** - 数据仅本地存储，无云同步（可选）
- **🆓 开源** - MIT License，欢迎贡献

---

## 📸 截图

> 开发中...

---

## 🚀 快速开始

### 环境要求

- macOS 14.0 (Sonoma) 或更高
- Xcode 15.0 或更高
- Swift 5+

### 编译运行

```bash
# 1. 克隆仓库
git clone https://github.com/yourusername/AttentionManager.git
cd AttentionManager

# 2. 打开 Xcode 项目
open AttentionManager.xcodeproj

# 3. 选择目标设备 (My Mac)
# 4. 点击运行 (⌘R)
```

**注意**：首次运行需要在 Xcode 中配置开发者证书（Personal Team 即可）。

---

## 📖 使用说明

1. **启动应用** - 应用会出现在菜单栏（图标：🧠 或 ⏺️）
2. **添加任务** - 点击菜单栏图标 → 点击 "+" 按钮
3. **切换任务** - 点击任意任务行，设为当前焦点
4. **视觉提示** - 当前任务高亮显示，长时间未操作的任务会逐渐变淡
5. **删除任务** - 右键点击任务 → "删除"

---

## 🏗️ 架构设计

```
AttentionManager/
├── AttentionManager/
│   ├── Models/
│   │   └── Task.swift              # 数据模型
│   ├── ViewModels/
│   │   └── TaskManager.swift       # 业务逻辑
│   ├── Views/
│   │   ├── TaskPopoverView.swift   # 主界面
│   │   ├── CurrentTaskHeaderView.swift
│   │   ├── TaskRowView.swift
│   │   └── TaskListView.swift
│   ├── Services/
│   │   └── StorageService.swift    # 存储层
│   ├── Utils/
│   │   ├── DateUtils.swift
│   │   └── OpacityCalculator.swift
│   ├── MenuBarController.swift     # 菜单栏控制
│   └── AttentionManagerApp.swift   # App 入口
└── Resources/
    └── Assets.xcassets/
```

**设计模式**：MVVM + Combine
**存储**：UserDefaults (JSON 序列化)

---

## 📋 开发路线图

- [x] Phase 1: 基础框架与文档
- [ ] Phase 2: 核心功能实现
  - [ ] 任务 CRUD
  - [ ] 当前任务切换
  - [ ] 透明度衰减计算
  - [ ] 列表排序
- [ ] Phase 3: UI 打磨
  - [ ] 动画效果
  - [ ] 右键菜单
  - [ ] 键盘快捷键
- [ ] Phase 4: 扩展功能
  - [ ] 项目分类
  - [ ] 时间追踪
  - [ ] 统计报表
  - [ ] iCloud 同步

---

## 🤝 贡献

欢迎提交 Issue 和 Pull Request！

---

## 📄 License

MIT © 2025 HHP

---

*文档版本: v0.1 (2025-12-19)*
