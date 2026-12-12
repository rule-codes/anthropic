public import JSON
public import JSON_Macros

extension Anthropic.Error {
    @Coded
    @frozen public struct Envelope: JSON.Coded, Hashable, Sendable {
        public var type: String
        public var error: Anthropic.Error

        public init(type: String = "error", error: Anthropic.Error) {
            self.type = type
            self.error = error
        }
    }
}
