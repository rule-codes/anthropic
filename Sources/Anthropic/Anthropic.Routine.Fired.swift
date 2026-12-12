import Coder_Macros
public import JSON
public import JSON_Macros

extension Anthropic.Routine {
    @Coded(nulls: .omitted)
    @frozen public struct Fired: JSON.Coded, Hashable, Sendable {
        @Named("claude_code_session_id")
        public var session: String
        @Named("claude_code_session_url")
        public var address: String?

        public init(session: String, address: String? = nil) {
            self.session = session
            self.address = address
        }
    }
}
