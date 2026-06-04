//
//  TaskSidebarView.swift
//  PomoBar
//
//  Created by Codex on 31/05/2026.
//

import SwiftUI

struct TaskSidebarView: View {
    let tasks: [TaskItem]
    let activeTask: TaskItem?
    let addTask: (String) -> Void
    let activate: (TaskItem) -> Void
    let complete: (TaskItem) -> Void
    let remove: (TaskItem) -> Void
    let collapse: () -> Void

    @State private var newTaskTitle = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            header
            taskEntry
            taskList
        }
        .padding(16)
        .background(.regularMaterial)
    }

    private var header: some View {
        HStack {
            Label("Tasks", systemImage: "checklist")
                .font(.headline)

            Spacer()

            if let activeTask {
                Text("\(activeTask.completedFocusCount) focus")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
            }

            Button(action: collapse) {
                Label("Collapse tasks", systemImage: "sidebar.right")
            }
            .labelStyle(.iconOnly)
            .buttonStyle(.borderless)
            .accessibilityLabel("Collapse tasks")
            .help("Collapse tasks")
        }
    }

    private var taskEntry: some View {
        HStack(spacing: 8) {
            TextField("New task", text: $newTaskTitle)
                .textFieldStyle(.roundedBorder)
                .onSubmit(submitTask)

            Button {
                submitTask()
            } label: {
                Label("Add", systemImage: "plus")
            }
            .disabled(newTaskTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        }
    }

    @ViewBuilder
    private var taskList: some View {
        if tasks.isEmpty {
            Spacer(minLength: 0)
            ContentUnavailableView(
                "No tasks yet",
                systemImage: "text.badge.plus",
                description: Text("Add one task to connect focus sessions to real work.")
            )
            .frame(maxWidth: .infinity)
            Spacer(minLength: 0)
        } else {
            ScrollView {
                LazyVStack(spacing: 8) {
                    ForEach(tasks) { task in
                        TaskRow(
                            task: task,
                            isActive: activeTask.map { task === $0 } ?? false,
                            activate: { activate(task) },
                            complete: { complete(task) },
                            remove: { remove(task) }
                        )
                    }
                }
                .padding(.vertical, 2)
            }
        }
    }

    private func submitTask() {
        let title = newTaskTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !title.isEmpty else {
            return
        }

        addTask(title)
        newTaskTitle = ""
    }
}

private struct TaskRow: View {
    let task: TaskItem
    let isActive: Bool
    let activate: () -> Void
    let complete: () -> Void
    let remove: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            Button(action: activate) {
                rowContent
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .buttonStyle(.plain)
            .contentShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            .accessibilityLabel("Activate \(task.title)")
            .help("Set active")

            Button(action: complete) {
                Image(systemName: "checkmark")
            }
            .buttonStyle(.borderless)
            .help("Complete task")

            Button(action: remove) {
                Image(systemName: "trash")
            }
            .buttonStyle(.borderless)
            .foregroundStyle(.secondary)
            .help("Delete task")
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 9)
        .background(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(isActive ? Color.orange.opacity(0.14) : Color.secondary.opacity(0.08))
        )
    }

    private var rowContent: some View {
        HStack(spacing: 10) {
            Image(systemName: isActive ? "largecircle.fill.circle" : "circle")
                .foregroundStyle(isActive ? .orange : .secondary)

            VStack(alignment: .leading, spacing: 3) {
                Text(task.title)
                    .font(.callout.weight(isActive ? .semibold : .regular))
                    .lineLimit(1)
                Text("\(task.completedFocusCount) completed")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer(minLength: 8)
        }
    }
}
