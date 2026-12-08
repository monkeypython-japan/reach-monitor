import AppKit
import SwiftUI

/// 他のウィンドウより手前に出る警告パネル。作業中のアプリからフォーカスは奪わない。
@MainActor
final class WarningPanelController {
    private var panel: NSPanel?

    func show() {
        let panel = panel ?? makePanel()
        self.panel = panel
        panel.center()
        panel.orderFrontRegardless()
        NSSound.beep()
    }

    func hide() {
        panel?.orderOut(nil)
    }

    private func makePanel() -> NSPanel {
        let panel = NSPanel(
            contentRect: .zero,
            styleMask: [.titled, .closable, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        panel.title = "Reach Monitor"
        panel.level = .floating
        // どのデスクトップ（フルスクリーン含む）にいても見えるようにする。
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        panel.hidesOnDeactivate = false
        panel.isReleasedWhenClosed = false

        let content = NSHostingView(rootView: WarningView { [weak panel] in panel?.orderOut(nil) })
        panel.contentView = content
        panel.setContentSize(content.fittingSize)
        return panel
    }
}

struct WarningView: View {
    let onClose: () -> Void

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 40))
                .foregroundStyle(.yellow)
            Text("ネットワークが切断されました")
                .font(.headline)
            Text("リンクが切れ、どの監視先にも到達できません。\n到達が確認できると自動で閉じます。")
                .font(.callout)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            Button("閉じる", action: onClose)
                .keyboardShortcut(.defaultAction)
        }
        .padding(24)
        .frame(width: 340)
    }
}
