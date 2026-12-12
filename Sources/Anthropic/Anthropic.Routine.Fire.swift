public import JSON
public import JSON_Macros

extension Anthropic.Routine {
    @Coded
    @frozen public struct Fire: JSON.Coded, Hashable, Sendable {
        public var text: String

        public init(text: String) {
            self.text = text
        }
    }
}

extension Anthropic.Routine.Fire {
    public static var limit: Int { 65_536 }
}
