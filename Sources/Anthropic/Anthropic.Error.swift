public import JSON
public import JSON_Macros

extension Anthropic {
    @Coded(nulls: .omitted)
    @frozen public struct Error: JSON.Coded, Hashable, Sendable {
        public var type: String
        public var message: String?

        public init(type: String, message: String? = nil) {
            self.type = type
            self.message = message
        }
    }
}
