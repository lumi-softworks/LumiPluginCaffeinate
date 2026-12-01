import LumiUI
import SwiftUI

// MARK: - Manual View

/// 防休眠使用手册 —— 模拟纸质说明书的章节式文档:
/// 编号章节、编号步骤、条目列表与线框示意图,克制严谨,不含宣传性内容。
/// 通过 `DocsViewProviding` 的 manual 条目暴露,
/// 在 设置 → 通用 → 说明书 中阅读。
struct CaffeinateManualView: View {
    @LumiTheme private var theme

    var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            ManualHeader(
                title: L("Caffeinate"),
                subtitle: L("User Manual")
            )

            ManualSectionHeader(number: 1, title: L("Overview"))
            Text(L("This manual covers the interface and basic operations of Anti-sleep: choosing a duration, switching between anti-sleep modes, and managing custom durations."))
                .font(.appBody)
                .foregroundColor(theme.textPrimary)
                .fixedSize(horizontal: false, vertical: true)

            ManualSectionHeader(number: 2, title: L("Interface"))
            ManualBulletList(items: [
                .init(L("Duration: frequent durations appear as chips on the right; the remaining presets and custom durations are in the trailing menu.")),
                .init(L("Actions: two anti-sleep modes with a selection checkmark, plus one separate instant-action button below them.")),
                .init(L("Settings page: under Anti-Sleep Durations, the built-in durations, the add-custom field, and the reset button.")),
            ])
            interfaceFigure

            ManualSectionHeader(number: 3, title: L("Basic Operations"))
            ManualStepList(items: [
                .init(L("Open the menu-bar popover and pick a duration under Duration.")),
                .init(L("Choose a mode under Actions to start anti-sleep; the checkmark marks the active mode.")),
                .init(L("Click the active mode again to stop anti-sleep and release the power assertion.")),
                .init(L("The instant-action button below the modes turns the display off right away and keeps the system awake; it is an action, not a third mode.")),
                .init(L("To change the duration while anti-sleep is running, pick another duration; the timer restarts with the new value.")),
            ])

            ManualSectionHeader(number: 4, title: L("Anti-sleep Modes"))
            ManualBulletList(items: [
                .init(L("Keep Awake & Display On: prevents both system sleep and display sleep. Use it for presentations or long reading sessions.")),
                .init(L("Keep Awake & Allow Display Sleep: prevents system sleep but lets the display turn off. Use it when you only need the computer to keep running.")),
            ])

            ManualSectionHeader(number: 5, title: L("Instant Action"))
            ManualBulletList(items: [
                .init(L("Keep Awake & Turn Off Display Now: an action, not a mode. It turns the display off immediately and keeps the system awake.")),
                .init(L("After it runs, the session keeps the same behaviour as Keep Awake & Allow Display Sleep, so that mode is the one marked with a checkmark.")),
            ])

            ManualSectionHeader(number: 6, title: L("Custom Durations"))
            ManualStepList(items: [
                .init(L("Open Settings and go to the Caffeinate page.")),
                .init(L("Enter a positive number of minutes in the Add Custom field and click the add button, or press Return.")),
                .init(L("The new duration appears in the list and is marked as a custom duration.")),
                .init(L("Click the delete button next to a custom duration to remove it. Built-in durations cannot be deleted.")),
                .init(L("Click Reset to restore the built-in durations and drop all custom ones.")),
            ])

            ManualSectionHeader(number: 7, title: L("Notes"))
            ManualBulletList(items: [
                .init(L("The Indefinite duration keeps the system awake until you stop it manually.")),
                .init(L("When anti-sleep is running, the system power assertion and the timer are released automatically at the end of the selected duration.")),
                .init(L("Uninstalling or disabling the plugin while anti-sleep is active releases the power assertion immediately.")),
            ])
        }
        .frame(maxWidth: 620, alignment: .leading)
    }

    // MARK: - 图 1 界面布局

    private var interfaceFigure: some View {
        ManualFigure(caption: L("Figure 1: Status-bar popover layout")) {
            VStack(alignment: .leading, spacing: 10) {
                // ① 头部
                HStack(spacing: 8) {
                    Image(systemName: "bolt.fill")
                        .font(.system(size: 12))
                        .foregroundStyle(theme.primary)
                    Text(L("Caffeinate"))
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(theme.textPrimary)
                    Spacer()
                }

                Divider()

                // ② 时长区：标题与常用 chip 同行，行尾为 overflow 下拉
                HStack(spacing: 5) {
                    Text(L("Duration"))
                        .font(.system(size: 9))
                        .foregroundStyle(theme.textSecondary)

                    Spacer()

                    ForEach([L("30 min"), L("1 hr"), L("Indefinite")], id: \.self) { title in
                        Text(title)
                            .font(.system(size: 9))
                            .padding(.horizontal, 7)
                            .padding(.vertical, 3)
                            .background(
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(theme.primary.opacity(0.12))
                            )
                            .foregroundStyle(theme.primary)
                    }

                    HStack(spacing: 3) {
                        Text(L("More"))
                        Image(systemName: "chevron.down")
                            .font(.system(size: 7, weight: .semibold))
                    }
                    .font(.system(size: 9))
                    .padding(.horizontal, 7)
                    .padding(.vertical, 3)
                    .background(
                        RoundedRectangle(cornerRadius: 4)
                            .fill(theme.textSecondary.opacity(0.12))
                    )
                    .foregroundStyle(theme.textSecondary)
                }

                Divider()

                // ③ 动作区
                VStack(alignment: .leading, spacing: 6) {
                    Text(L("Actions"))
                        .font(.system(size: 9))
                        .foregroundStyle(theme.textSecondary)

                    // 模式单选组：两项，右侧带对勾
                    ForEach([
                        (L("Keep Awake & Display On"), "sun.max.fill"),
                        (L("Keep Awake & Allow Display Sleep"), "moon.fill"),
                    ], id: \.0) { title, icon in
                        HStack(spacing: 7) {
                            Image(systemName: icon)
                                .font(.system(size: 10))
                                .foregroundStyle(theme.textSecondary)
                                .frame(width: 14)
                            Text(title)
                                .font(.system(size: 10))
                                .foregroundStyle(theme.textPrimary)
                            Spacer()
                            Image(systemName: "checkmark")
                                .font(.system(size: 9, weight: .semibold))
                                .foregroundStyle(theme.primary)
                        }
                    }

                    // 即时动作组：独立成组，右侧是箭头而不是对勾
                    Divider()
                        .padding(.vertical, 3)

                    HStack(spacing: 7) {
                        Image(systemName: "power")
                            .font(.system(size: 10))
                            .foregroundStyle(theme.textSecondary)
                            .frame(width: 14)
                        Text(L("Keep Awake & Turn Off Display Now"))
                            .font(.system(size: 10))
                            .foregroundStyle(theme.textPrimary)
                        Spacer()
                        Image(systemName: "arrow.right")
                            .font(.system(size: 9, weight: .semibold))
                            .foregroundStyle(theme.textSecondary)
                    }
                }
            }
        }
    }

    // MARK: - Localization

    /// 取本插件资源表中的文案；查不到时回退为 key 本身。
    ///
    /// 用 `Bundle.module.localizedString` 而非 `String(localized:)`：后者的
    /// `LocalizationValue` 需要编译期字面量，动态 key 取不到条目。
    private func L(_ key: String) -> String {
        Bundle.module.localizedString(forKey: key, value: key, table: "Caffeinate")
    }
}

#if DEBUG
#Preview {
    ScrollView {
        CaffeinateManualView()
            .padding(22)
    }
    .frame(width: 560, height: 900)
}
#endif
