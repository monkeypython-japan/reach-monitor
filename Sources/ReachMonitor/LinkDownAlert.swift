/// リンク切れ警告パネルを出す/閉じるタイミングを判定する（ADR-0016）。
struct LinkDownAlert {
    enum Action: Equatable {
        case show
        case hide
    }

    /// 今回の障害で警告を出し済みか。ユーザーがパネルを閉じても true のままにして、
    /// 到達性が回復するまで同じ障害で出し直さない。
    private var isRaised = false

    /// リンク状態か到達判定が変わるたびに呼ぶ。
    mutating func update(isLinkDown: Bool, status: ReachStatus) -> Action? {
        if !isRaised && isLinkDown && status == .unreachable {
            isRaised = true
            return .show
        }
        // リンクが戻っただけでは閉じず、到達が確認できた時点で閉じる。
        if isRaised && status == .reachable {
            isRaised = false
            return .hide
        }
        return nil
    }
}
