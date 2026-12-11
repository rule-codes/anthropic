extension Anthropic.Routine.Fire {
    public enum Refusal: Swift.Error, Hashable, Sendable {
        case limited(after: Int?)

        case refused(status: Int, kind: String)

        case unavailable(status: Int)

        case unreachable

        case unreadable
    }
}

extension Anthropic.Routine.Fire.Refusal {
    public var certain: Bool {
        switch self {
        case .limited, .refused: true
        case .unavailable, .unreachable, .unreadable: false
        }
    }
}

extension Anthropic.Routine.Fire.Refusal: CustomStringConvertible {
    public var description: String {
        switch self {
        case .limited(let after): "an hourly limit is reached" + (after.map { ", for \($0) more seconds" } ?? "")
        case .refused(let status, let kind): "refused with \(status)" + (kind.isEmpty ? "" : " \(kind)")
        case .unavailable(let status): "the service answered \(status)"
        case .unreachable: "no answer came"
        case .unreadable: "the answer names no session"
        }
    }
}
