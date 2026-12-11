import Anthropic
import Byte
import HTTP
import HTTP_Client
import IETF_RFC_9110
import Synchronization
import Testing

@Suite
struct `Anthropic.Routine.Fire Tests` {
    static let address = "https://api.anthropic.com/v1/claude_code/routines/trig_01ABC/fire"

    final class Seen: Sendable {
        let requests = Mutex<[IETF.RFC.`9110`.Message.Request<[Byte]>]>([])
    }

    static func answering(_ code: Int, _ body: String = "", headers: IETF.RFC.`9110`.Message.Headers = .init(), into seen: Seen = Seen()) -> Anthropic.Routine.Fire {
        .init(
            address: address,
            token: "secret-token",
            client: HTTP.Client { request throws(HTTP.Client.Error) in
                seen.requests.withLock { $0.append(request) }
                return IETF.RFC.`9110`.Message.Response(status: .init(code), headers: headers, content: [Byte](utf8: body))
            }
        )
    }

    @Test
    func `a fire posts the text as JSON with the token, the version and the beta`() async throws {
        let seen = Seen()
        let fire = Self.answering(200, #"{"type":"routine_fire","claude_code_session_id":"session_01X","claude_code_session_url":"https://claude.ai/code/session_01X"}"#, into: seen)
        let started = try await fire("645")
        #expect(started == .init(session: "session_01X", address: "https://claude.ai/code/session_01X"))
        let request = try #require(seen.requests.withLock { $0.first })
        #expect(request.method == .post)
        func header(_ name: String) -> String? { request.headers.first { $0.name.description.lowercased() == name }?.value.description }
        #expect(header("authorization") == "Bearer secret-token")
        #expect(header("anthropic-version") == "2023-06-01")
        #expect(header("anthropic-beta") == "experimental-cc-routine-2026-04-01")
        #expect(String(decoding: (request.content ?? []).map(\.bitPattern), as: UTF8.self) == #"{"text":"645"}"#)
    }

    @Test
    func `a reached limit is certain to have started nothing, and gives the wait`() async throws {
        var headers = IETF.RFC.`9110`.Message.Headers()
        headers.append(try .init(name: "Retry-After", value: "120"))
        let fire = Self.answering(429, #"{"type":"error","error":{"type":"rate_limit_error","message":"m"}}"#, headers: headers)
        await #expect(throws: Anthropic.Routine.Fire.Refusal.limited(after: 120)) { try await fire("1") }
        #expect(Anthropic.Routine.Fire.Refusal.limited(after: 120).certain)
    }

    @Test
    func `a wrong token is refused with the kind the answer names`() async {
        let fire = Self.answering(401, #"{"type":"error","error":{"type":"authentication_error","message":"m"}}"#)
        await #expect(throws: Anthropic.Routine.Fire.Refusal.refused(status: 401, kind: "authentication_error")) { try await fire("1") }
    }

    @Test
    func `a failing service and a success without a session leave it unknown whether a session started`() async {
        await #expect(throws: Anthropic.Routine.Fire.Refusal.unavailable(status: 503)) { try await Self.answering(503)("1") }
        await #expect(throws: Anthropic.Routine.Fire.Refusal.unreadable) { try await Self.answering(200, "{}")("1") }
        #expect(!Anthropic.Routine.Fire.Refusal.unavailable(status: 503).certain)
        #expect(!Anthropic.Routine.Fire.Refusal.unreadable.certain)
        #expect(!Anthropic.Routine.Fire.Refusal.unreachable.certain)
    }

    @Test
    func `neither the description nor a refusal holds the token`() async {
        let fire = Self.answering(401)
        #expect(fire.description == "fire trig_01ABC")
        #expect(!"\(Anthropic.Routine.Fire.Refusal.refused(status: 401, kind: ""))".contains("secret"))
    }

    @Test
    func `a text over 65536 characters is refused before a request, and one of exactly 65536 is sent`() async throws {
        let seen = Seen()
        let fire = Self.answering(200, #"{"claude_code_session_id":"session_01X"}"#, into: seen)
        await #expect(throws: Anthropic.Routine.Fire.Refusal.refused(status: 400, kind: "text over 65536 characters")) {
            try await fire(String(repeating: "a", count: 65_537))
        }
        #expect(seen.requests.withLock { $0.isEmpty })
        _ = try await fire(String(repeating: "a", count: 65_536))
        #expect(seen.requests.withLock { $0.count } == 1)
    }
}
