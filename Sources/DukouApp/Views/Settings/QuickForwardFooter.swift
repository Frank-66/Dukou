import DukouCore
import SwiftUI

/// The one action of a quick forward page, pinned under the scrolling form.
///
/// It lived at the end of the form, where opening 附加 Prompt pushed it off the
/// bottom of the window: the page's only button, and the message saying why it
/// had not worked, were both somewhere the user had to scroll to find.
struct QuickForwardFooter: View {
    let isBusy: Bool
    let canRun: Bool
    let savesToFolder: Bool
    let status: String?
    let error: String?
    let elapsedSeconds: Double?
    let identifierPrefix: String
    let onStart: () -> Void
    let onCancel: () -> Void
    /// Where an interrupted run would carry on from. WeChat only: Moments
    /// has nothing a later run could pick up.
    var resumeFrom: Int? = nil
    var range: WeChatForwardRange? = nil
    var onResume: (Int) -> Void = { _ in }
    @LocalState private var entered: String? = nil

    private var input: String { entered ?? String(resumeFrom ?? 1) }
    private var start: Int? { range?.position(input) }

    private func description(_ range: WeChatForwardRange) -> String {
        guard let start else {
            return range.unit == .messages && range.value > 0
                ? "起点请输入 1 到 \(range.value) 之间的整数。" : "请输入有效的正整数。"
        }
        let end = range.unit == .oldest ? "本机最早一条" : "第 \(range.value) 条"
        let span = "第 \(start) 条至\(end)"
        guard let saved = resumeFrom, saved > 1 else {
            return "最新消息为第 1 条。本次导出\(span)。"
        }
        if start == saved { return "合并上次的批次，继续导出\(span)。可修改起点。" }
        if start == 1 { return "从当前最新消息重新导出，不合并上次的批次。" }
        let change = start > saved ? "跳过 \(start - saved) 条" : "向前重选 \(saved - start) 条"
        return "原断点为第 \(saved) 条，\(change)。仅导出\(span)，不合并旧批次。"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Rectangle().fill(Theme.stroke).frame(height: Stroke.hairline)
            VStack(alignment: .leading, spacing: Space.s) {
                if let error { Notice(error, tone: .bad) }
                if !isBusy, let range {
                    Text(description(range))
                        .font(Typo.paneCaption)
                        .foregroundStyle(start == nil ? Theme.danger : Theme.inkSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityIdentifier("wechat.positionSummary")
                }
                HStack(alignment: .center, spacing: Space.l) {
                    HStack(alignment: .center, spacing: Space.s) {
                        if isBusy { ProgressView().controlSize(.small) }
                        // One line at a time. The warning is for before the
                        // click; once there is something to report it has been
                        // read, and the HUD repeats it for the whole run.
                        if let status {
                            Text(status + (elapsedSeconds.map { isBusy ? "" : " · " + L10n.format("%.1f 秒", $0) } ?? ""))
                                .accessibilityIdentifier(identifierPrefix + ".status")
                        } else {
                            Text(L10n.text("执行时请勿操作电脑，按 ESC 中断。"))
                                .accessibilityIdentifier(identifierPrefix + ".guidance")
                        }
                    }
                    .font(Typo.paneCaption.monospacedDigit()).foregroundStyle(Theme.inkSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    if isBusy {
                        Button(L10n.text("取消"), action: onCancel)
                            .buttonStyle(SettingsActionButtonStyle())
                            .fixedSize()
                            .accessibilityIdentifier(identifierPrefix + ".cancel")
                    } else {
                        if range != nil {
                            HStack(spacing: Space.s) {
                                Text("从第")
                                TextField("起点", text: Binding(get: { input }, set: { entered = $0 }))
                                    .textFieldStyle(SettingsTextFieldStyle(numeric: true, invalid: start == nil))
                                    .multilineTextAlignment(.center)
                                    .frame(width: 94)
                                    .accessibilityLabel("从第几条开始")
                                    .accessibilityIdentifier("wechat.startPosition")
                                Text("条开始")
                            }.font(Typo.paneBody)
                            Button(resumeFrom != nil && resumeFrom == start && start != 1
                                   ? (savesToFolder ? "继续保存" : "继续转发")
                                   : (savesToFolder ? "开始保存" : "开始转发")) {
                                if let start { onResume(start) }
                            }
                            .buttonStyle(SettingsActionButtonStyle(primary: true))
                            .fixedSize()
                            .disabled(!canRun || start == nil)
                            .accessibilityIdentifier("wechat.run")
                        } else {
                            Button(savesToFolder ? L10n.text("开始保存") : L10n.text("开始转发"), action: onStart)
                                .buttonStyle(SettingsActionButtonStyle(primary: true))
                                .fixedSize()
                                .disabled(!canRun)
                                .accessibilityIdentifier(identifierPrefix + ".run")
                        }
                    }
                }
            }
            .padding(.horizontal, 34)
            .padding(.vertical, Space.m)
        }
        .background(Theme.raised)
    }
}
