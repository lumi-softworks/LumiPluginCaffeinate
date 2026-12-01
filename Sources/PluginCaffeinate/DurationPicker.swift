import SwiftUI

/// Anti-sleep duration picker component.
///
/// 浮层空间有限：最高频的几个档位以 chip 形式常驻标题右侧，
/// 其余预设档位与全部自定义档位收进最右侧的 overflow 下拉。
/// 下拉按钮在「当前选中项被收进下拉」时回显当前档位，
/// 否则显示通用的「More」，避免选中态在收起后丢失。
struct CaffeinateDurationPicker: View {
    @State private var manager = CaffeinateManager.shared

    let configuration: CaffeinateConfiguration

    private var availableDurations: [CaffeinateManager.DurationOption] {
        manager.availableDurations
    }

    /// 常驻 chip 档位（保持 `availableDurations` 内的既有顺序）。
    private var pinnedDurations: [CaffeinateManager.DurationOption] {
        availableDurations.filter { Self.pinnedSet.contains($0) }
    }

    /// 收进 overflow 下拉的档位。
    private var overflowDurations: [CaffeinateManager.DurationOption] {
        availableDurations.filter { !Self.pinnedSet.contains($0) }
    }

    private static let pinnedSet: Set<CaffeinateManager.DurationOption> = {
        Set(CaffeinateManager.pinnedDurations)
    }()

    /// 当前选中项是否被收进了下拉。
    private var selectedIsInOverflow: Bool {
        overflowDurations.contains { $0.timeInterval == manager.selectedDuration }
    }

    /// 下拉按钮标题：回显当前档位，否则使用通用的「More」。
    private var overflowLabel: String {
        guard let selected = overflowDurations.first(where: { $0.timeInterval == manager.selectedDuration }) else {
            return String(localized: "More", table: "Caffeinate", bundle: .module, comment: "Label for the overflow menu holding additional duration options")
        }
        return selected.displayName
    }

    /// 持续时间选择器的视图主体
    var body: some View {
        HStack(spacing: 4) {
            ForEach(pinnedDurations) { option in
                PopupDurationButton(
                    title: option.displayName,
                    isSelected: manager.selectedDuration == option.timeInterval,
                    identifier: "\(configuration.accessibilityIdentifierPrefix).duration.\(Int(option.timeInterval))",
                    action: { select(option) }
                )
            }

            if !overflowDurations.isEmpty {
                overflowMenu
            }
        }
    }

    /// 最右侧的 overflow 下拉，收纳其余预设与自定义档位。
    private var overflowMenu: some View {
        Menu {
            ForEach(overflowDurations) { option in
                Button {
                    select(option)
                } label: {
                    HStack {
                        Text(option.displayName)
                        Spacer()
                        if manager.selectedDuration == option.timeInterval {
                            Image(systemName: "checkmark")
                                .font(.system(size: 10, weight: .semibold))
                        }
                    }
                }
                .accessibilityIdentifier("\(configuration.accessibilityIdentifierPrefix).duration.\(Int(option.timeInterval))")
            }
        } label: {
            HStack(spacing: 4) {
                Text(overflowLabel)
                Image(systemName: "chevron.down")
                    .font(.system(size: 8, weight: .semibold))
            }
            .font(.system(size: 10))
            .foregroundColor(selectedIsInOverflow ? .white : .secondary)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(selectedIsInOverflow ? Color.accentColor : Color.secondary.opacity(0.1))
            .cornerRadius(3)
        }
        .menuStyle(.borderlessButton)
        .fixedSize()
        .accessibilityIdentifier("\(configuration.accessibilityIdentifierPrefix).duration.more")
        .accessibilityValue(selectedIsInOverflow ? "selected" : "not selected")
    }

    /// 选中档位；若防休眠正在运行，按当前动作重启计时。
    private func select(_ option: CaffeinateManager.DurationOption) {
        manager.selectedDuration = option.timeInterval

        // If anti-sleep is running, restart timer with new duration
        guard manager.isActive, let action = manager.activeAction else { return }

        // Deactivate first to reset timer
        manager.deactivate()

        // Reactivate with new duration
        switch action {
        case .systemAndDisplay:
            manager.activate(mode: .systemAndDisplay, duration: manager.selectedDuration)
        case .systemOnly:
            manager.activate(mode: .systemOnly, duration: manager.selectedDuration)
        case .turnOffDisplay:
            manager.activateAndTurnOffDisplay(duration: manager.selectedDuration)
        }
    }
}

// MARK: - Duration Selection Button

/// 持续时间选择按钮
private struct PopupDurationButton: View {
    let title: String
    let isSelected: Bool
    let identifier: String
    let action: () -> Void

    /// 按钮的视图主体
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 10))
                .foregroundColor(isSelected ? .white : .secondary)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(isSelected ? Color.accentColor : Color.secondary.opacity(0.1))
                .cornerRadius(3)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier(identifier)
        .accessibilityValue(isSelected ? "selected" : "not selected")
    }
}

#Preview {
    CaffeinateDurationPicker(configuration: CaffeinateConfiguration())
        .padding()
}
