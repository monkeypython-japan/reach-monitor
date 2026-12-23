/// 到達不能の警告パネルを出す/閉じるタイミングを判定する（ADR-0017）。
struct UnreachableAlert {
    enum Action: Equatable {
        case show
        case hide
    }

    /// 今回の障害で警告を出し済みか。ユーザーがパネルを閉じても true のままにして、
    /// 到達性が回復するまで同じ障害で出し直さない。
    private var isRaised = false

    /// 確定した到達判定が出るたびに呼ぶ。
    mutating func update(status: ReachStatus) -> Action? {
        if !isRaised && status == .unreachable {
            isRaised = true
            return .show
        }
        if isRaised && status == .reachable {
            isRaised = false
            return .hide
        }
        return nil
    }
}
