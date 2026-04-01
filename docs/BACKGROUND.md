# 项目名称：Attention Manager（注意力管理器）

> 一个 macOS 菜单栏应用，帮助你在多任务并行时管理注意力，明确当前焦点，避免忘记正在进行的工作。

---

## 📋 目录

- [背景与问题](#背景与问题)
- [现有方案分析](#现有方案分析)
- [设计目标](#设计目标)
- [技术选型](#技术选型)
- [参考开源项目](#参考开源项目)
- [项目结构](#项目结构)

---

## 背景与问题

### 用户痛点

在日常开发/工作中，我们经常需要同时处理多个任务（例如：修复 Bug A、编写文档 B、Review 代码 C）。当其中一个任务进入等待状态时（如编译、测试、等待他人回复），我们很容易忘记自己还有其他并行任务，导致：

1. **认知负荷增加** - 需要不断回忆"我早上启动了什么任务"
2. **任务遗忘** - 某些任务挂起几天后才想起来
3. **注意力分散** - 频繁在任务之间切换，却不知道当前优先级
4. **时间黑洞** - 某任务被遗忘后，不知不觉超时

### 核心需求

- **集中管理**：所有进行中的任务在一个地方查看
- **当前指针**：明确标出"现在正在做这个"
- **活跃度衰减**：长期不操作的任务自动淡化（颜色/透明度）
- **快速切换**：一键将任一任务设为当前任务
- **状态持久**：不会因为应用重启丢失任务状态

---

## 现有方案分析

我们调研了市场上的多种工具，发现：

| 类别 | 产品/思路 | 优点 | 不足 |
|------|----------|------|------|
| 待办清单 | Things 3, OmniFocus | GTD 方法论成熟 | 无"当前任务"视觉指示器 |
| 番茄钟/专注 | Focus, Focalify | 单任务深度工作 | 不支持多任务并行管理 |
| 看板 | Trello, Kanban | 可视化任务流 | 无注意力衰减机制 |
| 菜单栏小工具 | status-bar-todo | 轻量、随时可见 | 功能简单，无优先级/衰减 |
| 代码仓库参考 | Taskizy (SwiftUI) | macOS 原生、菜单栏集成 | 仅基础待办事项，专注力管理弱 |

**结论**：没有产品直接解决"多任务注意力管理"问题，需要自定义开发。

---

## 设计目标

### 核心原则

1. **视觉即记忆** - 通过颜色、透明度、字体等视觉元素编码任务状态
2. **最小干预** - 不需要手动标记任务"挂起"，系统自动计算最后活跃时间
3. **即时切换** - 点击任何任务即可设为当前焦点，无需弹窗确认
4. **持久性** - 任务数据本地存储，重启不丢失

### 功能范围（MVP）

**Phase 1（最小可行产品）**：
- ✅ 任务增删改查（CRUD）
- ✅ 菜单栏显示：当前任务 + 任务列表
- ✅ 点击切换当前任务（互斥：只能有一个当前任务）
- ✅ 基于时间的不活跃度淡化（透明渐变）
- ✅ 任务元数据：标题、创建时间、最后活跃时间、优先级

**Phase 2（后续迭代）**：
- 项目/标签分类
- 任务统计（每日切换次数、平均专注时长）
- 快捷键支持（全局快捷键切换任务）
- iCloud 同步（多设备）
- 快捷指令（Shortcuts）集成

---

## 技术选型

### 平台：macOS 原生

**理由**：
- 菜单栏集成体验最佳
- SwiftUI 开发效率高
- 无需依赖浏览器
- 可打包分发

**要求**：
- macOS 14.0+ (Sonoma)
- Xcode 15+
- Swift 5+

### 架构：MVVM + Combine

- **Model**: `Task` 数据结构，Codable 协议支持 UserDefaults 存储
- **ViewModel**: `TaskManager` 类，ObservableObject，管理任务状态和业务逻辑
- **View**: SwiftUI 视图，响应式更新
- **Storage**: `UserDefaults`（简单） → 后续可替换为 Core Data/SQLite

### 第三方依赖

- **无** - 初期尽量用系统框架，减少依赖

---

## 参考开源项目

### 主要参考：Taskizy

GitHub: https://github.com/kishanknows/taskizy

**借鉴点**：
- `NSStatusItem` + `NSPopover` 菜单栏集成模式
- `LSUIElement = true` 隐藏 Dock 图标
- `UserDefaults` 存储任务列表
- SwiftUI 的 `ObservableObject` + `@Published` 状态管理
- 右键上下文菜单（Context Menu）设计

**差异化**：
- Taskizy 侧重待办事项和优先级；我们侧重注意力管理和视觉衰减
- Taskizy 只有一个列表；我们会有"当前任务" + "历史任务"双层结构
- Taskizy 没有淡化逻辑；我们基于 `lastActiveAt` 计算透明度

### 其他参考

- **SwiftBar**: 菜单栏渲染技术
- **Ice**: 菜单栏管理器，学习其布局思路

---

## 项目结构

```
AttentionManager/
├── AttentionManager.xcodeproj/
├── AttentionManager/
│   ├── AppDelegate.swift          # (可选) AppDelegate 委托
│   ├── AttentionManagerApp.swift  # SwiftUI App 入口
│   ├── MenuBarController.swift    # 菜单栏控制器（NSStatusItem）
│   ├── Models/
│   │   └── Task.swift             # 数据结构
│   ├── ViewModels/
│   │   └── TaskManager.swift      # 业务逻辑
│   ├── Views/
│   │   ├── TaskPopoverView.swift  # 弹出窗口主视图
│   │   ├── TaskRowView.swift      # 单条任务视图
│   │   ├── CurrentTaskHeader.swift # 当前任务头部
│   │   └── TaskListView.swift     # 任务列表
│   ├── Services/
│   │   └── StorageService.swift   # 存储抽象（UserDefaults 实现）
│   └── Utils/
│       ├── DateUtils.swift        # 时间格式化
│       └── OpacityCalculator.swift # 透明度计算
├── Resources/
│   └── Assets.xcassets/
│       └── AppIcon.appiconset/
├── README.md
└── CHANGELOG.md
```

---

## 开发路线图（建议）

### Week 1: 基础框架
- [ ] 创建 Xcode 项目，设置 SwiftUI + Menu Bar 模板
- [ ] 实现 `Task` 数据模型（Codable）
- [ ] 实现 `TaskManager` ViewModel（CRUD 逻辑）
- [ ] 实现 `StorageService`（UserDefaults 读写）
- [ ] 基础 UI：菜单栏图标点击弹出 popover

### Week 2: 核心功能
- [ ] 任务列表显示
- [ ] 添加/删除任务交互
- [ ] 实现激活/切换当前任务逻辑
- [ ] 当前任务视觉高亮（颜色、边框）
- [ ] 不活跃任务透明度计算

### Week 3: 优化与打磨
- [ ] 任务排序：当前任务置顶，其他按最后活跃时间倒序
- [ ] 右键上下文菜单（删除、置顶等）
- [ ] 相对时间显示（"5分钟前"）
- [ ] 动画过渡效果
- [ ] 处理 Edge Cases（空列表、大量任务）

### Week 4:  consolidate
- [ ] 错误处理与日志
- [ ] 用户偏好设置（透明度阈值、衰减曲线）
- [ ] 首次启动引导（Quick Tour）
- [ ] 代码整理与注释
- [ ] 打包与发布准备

---

## 设计约束

- **性能**：任务列表不超过 50 条，避免性能问题
- **响应**：点击切换任务应立即反馈（<100ms）
- **内存**：不使用大量缓存，数据量小
- **隐私**：数据仅本地存储，不上传云端（Phase 2 可选 iCloud）

---

## 联系与许可

- **License**: MIT（或选择其他开源协议）
- **作者**: HHP
- **反馈**: 通过 GitHub Issues

---

*文档版本: v0.1 (2025-12-19)*
