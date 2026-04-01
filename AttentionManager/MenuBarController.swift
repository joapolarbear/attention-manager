import AppKit
import SwiftUI

/// 菜单栏控制器（单例）
class MenuBarController: NSObject {
    static let shared = MenuBarController()
    
    private var statusItem: NSStatusItem?
    private var popover: NSPopover?
    private var contentViewController: NSHostingController<TaskPopoverView>?
    
    private override init() {
        super.init()
    }
    
    func setup() {
        // 创建状态栏项
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        
        if let button = statusItem?.button {
            button.image = NSImage(systemSymbolName: "brain.head.profile", accessibilityDescription: "Attention Manager")
            button.action = #selector(togglePopover)
            button.target = self
        }
        
        // 创建 Popover
        popover = NSPopover()
        
        // SwiftUI 视图
        contentViewController = NSHostingController(
            rootView: TaskPopoverView()
                .environmentObject(TaskManager.shared)
        )
        
        popover?.contentViewController = contentViewController
        popover?.behavior = .transient  // 点击外部关闭
        popover?.appearance = NSAppearance(named: .aqua)  // 可适配暗色模式
    }
    
    @objc func togglePopover() {
        guard let button = statusItem?.button else { return }
        
        if popover?.isShown == true {
            popover?.performClose(nil)
        } else {
            popover?.show(
                relativeTo: button.bounds,
                of: button,
                preferredEdge: .minY
            )
            
            // 确保 Popover 获得焦点
            NSApp.activate(ignoringOtherApps: true)
        }
    }
}
