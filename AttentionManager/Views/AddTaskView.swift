import SwiftUI

struct AddTaskView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var taskManager: TaskManager
    
    @State private var title: String = ""
    @State private var descriptionText: String = ""
    @State private var priority: Priority? = nil
    @State private var project: String = ""
    @State private var showingError: Bool = false
    @State private var errorMessage: String = ""
    
    private var canAdd: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    var body: some View {
        VStack(spacing: 20) {
            headerView
            
            formView
            
            Spacer()
            
            buttonView
        }
        .padding()
        .frame(width: 360, height: 320)
        .alert("错误", isPresented: $showingError) {
            Button("确定", role: .cancel) { }
        } message: {
            Text(errorMessage)
        }
    }
    
    private var headerView: some View {
        HStack {
            Text("添加新任务")
                .font(.headline)
            
            Spacer()
            
            Button("取消") {
                dismiss()
            }
        }
    }
    
    private var formView: some View {
        VStack(spacing: 16) {
            // 标题
            VStack(alignment: .leading, spacing: 6) {
                Text("任务标题 *")
                    .font(.caption)
                    .foregroundColor(.secondary)
                TextField("输入任务标题...", text: $title)
                    .textFieldStyle(.roundedBorder)
                    .font(.body)
            }
            
            // 描述
            VStack(alignment: .leading, spacing: 6) {
                Text("描述（可选）")
                    .font(.caption)
                    .foregroundColor(.secondary)
                TextEditor(text: $descriptionText)
                    .font(.body)
                    .frame(height: 60)
                    .overlay(
                        RoundedRectangle(cornerRadius: 6)
                            .stroke(Color(.separator))
                    )
            }
            
            // 优先级 + 项目
            HStack(spacing: 16) {
                // 优先级
                VStack(alignment: .leading, spacing: 6) {
                    Text("优先级")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Picker("优先级", selection: $priority) {
                        Text("无").tag(Priority?.none)
                        ForEach(Priority.allCases, id: \.self) { p in
                            HStack {
                                Image(systemName: priorityIcon(for: p))
                                    .foregroundColor(Color(hex: p.color))
                                Text(p.displayName)
                            }
                            .tag(Priority?.some(p))
                        }
                    }
                    .pickerStyle(.menu)
                    .labelsHidden()
                }
                
                // 项目（Phase 2）
                VStack(alignment: .leading, spacing: 6) {
                    Text("项目（可选）")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    TextField("项目名称", text: $project)
                        .textFieldStyle(.roundedBorder)
                        .font(.caption)
                }
            }
        }
    }
    
    private var buttonView: some View {
        Button(action: addTask) {
            HStack {
                Spacer()
                Text("添加任务")
                    .font(.body)
                    .bold()
                Spacer()
            }
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(canAdd ? Color.blue : Color.gray)
            )
            .foregroundColor(.white)
        }
        .disabled(!canAdd)
        .buttonStyle(.plain)
    }
    
    private func priorityIcon(for priority: Priority) -> String {
        switch priority {
        case .low: return "arrow.down.circle"
        case .medium: return "minus.circle"
        case .high: return "exclamationmark.circle"
        }
    }
    
    private func addTask() {
        do {
            _ = try taskManager.addTask(
                title: title,
                description: descriptionText.isEmpty ? nil : descriptionText,
                priority: priority ?? .medium, // 默认中
                project: project.isEmpty ? nil : project
            )
            dismiss()
        } catch {
            errorMessage = error.localizedDescription
            showingError = true
        }
    }
}
