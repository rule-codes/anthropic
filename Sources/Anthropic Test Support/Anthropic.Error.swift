public import Anthropic

extension Anthropic.Error {
    public static func missing(_ id: Anthropic.Routine.ID) -> Self {
        Self(type: "not_found_error", message: "No routine \(id)")
    }

    public static var long: Self {
        Self(type: "invalid_request_error", message: "text: over \(Anthropic.Routine.Fire.limit) characters")
    }
}
