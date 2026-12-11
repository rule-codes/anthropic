extension Anthropic.Routine.Fire {
    public struct Started: Hashable, Sendable {
        public let session: String

        public let address: String

        public init(session: String, address: String) {
            self.session = session
            self.address = address
        }
    }
}
