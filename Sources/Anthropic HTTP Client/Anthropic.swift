#if HTTPClient
    public import Anthropic
    public import HTTP
    public import HTTP_Client
    public import IETF_RFC_3986
    public import IETF_RFC_9110

    extension Anthropic {
        public static var origin: IETF.RFC.`3986`.URI { IETF.RFC.`3986`.URI(unchecked: "https://api.anthropic.com") }

        public static var version: String { "2023-06-01" }

        public static var beta: String { "experimental-cc-routine-2026-04-01" }

        public static func client(
            token: String,
            over client: HTTP.Client,
            at origin: IETF.RFC.`3986`.URI = Anthropic.origin
        ) throws(IETF.RFC.`9110`.Field.Error) -> HTTP.Client {
            try client
                .origin(origin)
                .bearer(token)
                .header(IETF.RFC.`9110`.Field(name: .init(unchecked: "anthropic-version"), value: try .init(version)))
                .header(IETF.RFC.`9110`.Field(name: .init(unchecked: "anthropic-beta"), value: try .init(beta)))
        }
    }
#endif
