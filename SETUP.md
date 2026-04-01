# 设置指南 (SETUP.md)

---

## 快速开始（使用 Xcode）

由于这是一个 macOS 菜单栏应用，你需要 Xcode 来编译和运行。

### Step 1: 环境准备

- 安装 **Xcode 15.0** 或更高版本（Mac App Store 下载）
- 确保 macOS 版本 >= 14.0 (Sonoma)

### Step 2: 创建 Xcode 项目

1. 打开 **Xcode**
2. 选择 **File → New → Project**
3. 选择 **macOS → App**
4. 点击 **Next**

5. 填写项目信息：
   - **Product Name**: `AttentionManager`
   - **Interface**: `SwiftUI`
   - **Language**: `Swift`
   - **Storage**: `None` (不选 SwiftData)
   - **Life Cycle**: `SwiftUI App`
   - **Test**: 可选

6. 点击 **Next**，选择保存到：
   ```
   /Users/hhp/CLAWSPACE/attention-manager/
   ```

7. Xcode 会生成项目文件 `AttentionManager.xcodeproj`

### Step 3: 替换模板文件

Xcode 生成了基本的 SwiftUI App 模板，我们需要替换为我们自己的代码：

1. 在 Xcode 的项目导航器中，找到以下默认文件并删除：
   - `ContentView.swift`
   - `AttentionManagerApp.swift` (如果存在)

2. 右键点击 `AttentionManager` 文件夹 → **Add Files to "AttentionManager"**

3. 选择 `/Users/hhp/CLAWSPACE/attention-manager/AttentionManager/` 下的全部文件（除了 `Info.plist` 和 `Resources/` 可以先跳过）
   - `AttentionManagerApp.swift`
   - `MenuBarController.swift`
   - `Models/Task.swift`
   - `ViewModels/TaskManager.swift`
   - `Views/` 下的所有文件
   - `Services/StorageService.swift`
   - `Utils/` 下的所有文件

4. 确保 **Copy items if needed** 未勾选（我们用的是原始文件路径）

### Step 4: 添加 Info.plist 和资源

1. 右键点击 `AttentionManager` 文件夹 → **Add Files to "AttentionManager"**
2. 选择 `AttentionManager/Info.plist`
3. 添加图标资源：
   - 将 `Resources/Assets.xcassets/AppIcon.appiconset/` 下的 PNG 图标文件放入
   - 或者暂时使用默认图标，后续再替换

### Step 5: 配置构建设置

（可选）如果需要代码签名：
- 选中项目 → **Signing & Capabilities**
- Team: 选择你的 Apple ID (Personal Team)

**注意**：调试时不需要正式签名，Xcode 会自动处理。

### Step 6: 运行

1. 在 Xcode 左上角选择设备：**My Mac**
2. 点击 **Run** (⌘R)
3. 应用会编译并启动
4. 你应该在菜单栏看到图标（🧠 或 ⏺️）
5. 点击图标打开任务列表

---

## 故障排除

### Q1: No such module 'SwiftUI'
**A**: 确保 Deployment Target >= macOS 14.0

### Q2: App 没有出现在菜单栏
**A**:
- 检查 `AttentionManagerApp.swift` 中是否设置了 `NSApp.setActivationPolicy(.accessory)`
- 查看 Xcode 控制台是否有错误日志

### Q3: Popover 不显示
**A**:
- 确保 `MenuBarController` 的 `setup()` 在 `applicationDidFinishLaunching` 中被调用
- 检查 `NSPopover` 的 `behavior` 属性设置

### Q4: 数据不保存
**A**:
- UserDefaults 在模拟器中正常工作，真机也可用
- 检查 Console 是否有 `StorageError` 日志
- 确保 `Task` 符合 `Codable` 协议（已实现）

---

## 后续步骤

1. 创建 GitHub 仓库并推送
2. 自定义 App Icon（替换 `Assets.xcassets/AppIcon.appiconset/` 中的图标）
3. 添加 Unit Tests
4. 实现 Phase 2 功能

---

## 自动化脚本（可选）

如果愿意使用脚本简化创建过程，可以编写一个 bash 脚本：

```bash
#!/bin/bash
cd /Users/hhp/CLAWSPACE/attention-manager/
# 1. 创建 Xcode 项目（需要 xcodebuild）
xcodegen generate  # 使用 xcodegen 工具（推荐）
# 或手动创建后 git add
```

但目前推荐 **手动创建**，以熟悉项目结构。

---

*文档版本: v0.1 (2025-12-19)*
