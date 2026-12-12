public import IETF_RFC_9110

extension Anthropic {
    @frozen public enum Failure: Swift.Error, Hashable, Sendable {
        case refused(Anthropic.Error?, IETF.RFC.`9110`.Status)
        case limited(after: Int?)
        case unavailable(IETF.RFC.`9110`.Status)
        case unreachable
        case unreadable
    }
}

extension Anthropic.Failure {
    public var certain: Bool {
        switch self {
        case .limited, .refused: true
        case .unavailable, .unreachable, .unreadable: false
        }
    }
}

extension Anthropic.Failure: CustomStringConvertible {
    public var description: String {
        switch self {
        case .limited(let after): "an hourly limit is reached" + (after.map { ", for \($0) more seconds" } ?? "")
        case .refused(let error, let status): "refused with \(status.code)" + (error.map { " \($0.type)" } ?? "")
        case .unavailable(let status): "the service answered \(status.code)"
        case .unreachable: "no answer came"
        case .unreadable: "the answer could not be read"
        }
    }
}
