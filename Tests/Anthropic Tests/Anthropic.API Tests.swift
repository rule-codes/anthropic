import Anthropic
import Anthropic_Test_Support
import Byte
import HTTP
import HTTP_Router
import HTTP_Router_Interface
import IETF_RFC_9110
import Interface
import Interface_Test_Support
import Testing

extension Anthropic.API {
    @Suite
    struct Test {
        @Suite
        struct Unit {}

        @Suite
        struct Integration {}
    }
}

extension Anthropic.API.Test.Unit {
    @Test
    func `a fire posts the text as JSON to the routine's fire address`() throws {
        let call = Anthropic.API.Call.routines(.fire(id: "trig_01ABC", .init(text: "645")))
        let request = try Anthropic.API.router.request(for: call)

        #expect(request.method == .post)
        #expect(request.target.reference == "/v1/claude_code/routines/trig_01ABC/fire")
        #expect(request.headers[.contentType].first?.text == "application/json")
        #expect(text(request.content) == #"{"text":"645"}"#)
        #expect(try Anthropic.API.Laws.reads(call))
    }

    @Test
    func `a reached limit is certain to have started nothing, and a failing service leaves it unknown`() {
        #expect(Anthropic.Failure.limited(after: 120).certain)
        #expect(Anthropic.Failure.refused(nil, .unauthorized).certain)
        #expect(!Anthropic.Failure.unavailable(.serviceUnavailable).certain)
        #expect(!Anthropic.Failure.unreachable.certain)
        #expect(!Anthropic.Failure.unreadable.certain)
    }
}

extension Anthropic.API.Test.Integration {
    @Test
    func `the root built over the served fake answers each call as the implementation does`() async throws {
        let anthropic = Anthropic.API(sending: Anthropic.API.served(.holding(["trig_01ABC"])))

        let fired = try await anthropic.routines.fire(id: "trig_01ABC", .init(text: "645"))
        #expect(fired == .init(session: "session_645", address: "https://claude.ai/code/session_645"))
        await #expect(throws: Anthropic.Failure.refused(.missing("trig_0"), .notFound)) {
            try await anthropic.routines.fire(id: "trig_0", .init(text: "1"))
        }
    }

    @Test
    func `a text over 65536 characters is refused, and one of exactly 65536 is fired`() async throws {
        let anthropic = Anthropic.API(sending: Anthropic.API.served(.holding(["trig_01ABC"])))

        await #expect(throws: Anthropic.Failure.refused(.long, .badRequest)) {
            try await anthropic.routines.fire(id: "trig_01ABC", .init(text: String(repeating: "a", count: 65_537)))
        }
        _ = try await anthropic.routines.fire(id: "trig_01ABC", .init(text: String(repeating: "a", count: 65_536)))
    }

    @Test
    func `a limit, a failing service and a refusal reach the caller as the service sent them`() async {
        for failure: Anthropic.Failure in [.limited(after: 120), .limited(after: nil), .unavailable(.serviceUnavailable), .refused(.init(type: "authentication_error"), .unauthorized)] {
            let anthropic = Anthropic.API(sending: Anthropic.API.served(Anthropic.API(routines: .refusing(failure))))
            await #expect(throws: failure) { try await anthropic.routines.fire(id: "trig_01ABC", .init(text: "1")) }
        }
    }

    @Test
    func `a success without a session is unreadable`() async {
        let anthropic = Anthropic.API(sending: { _ in .init(status: .ok, headers: [], content: [Byte](utf8: "{}")) })
        await #expect(throws: Anthropic.Failure.unreadable) { try await anthropic.routines.fire(id: "trig_01ABC", .init(text: "1")) }
    }

    @Test
    func `a call sent through the answer equals the implementation called directly`() async {
        let anthropic = Anthropic.API.holding(["trig_01ABC"])
        let routines = Interface.Path<Anthropic.API, Anthropic.API>.root.appending(Anthropic.API.Structure.routines.self)

        #expect(await Anthropic.API.Laws.answers(Anthropic.Routines.Fire.self, .init(id: "trig_01ABC", .init(text: "1")), at: routines, as: anthropic))
        #expect(await Anthropic.API.Laws.answers(Anthropic.Routines.Fire.self, .init(id: "trig_0", .init(text: "1")), at: routines, as: anthropic))
    }

    @Test
    func `the recording double of the root records each call as the root's call`() async throws {
        let recording = Interface.Recording<Anthropic.API.Call>()
        let anthropic = Anthropic.API(answering: Interface.Recorded(Anthropic.API.holding(["trig_01ABC"]), in: recording))

        _ = try await anthropic.routines.fire(id: "trig_01ABC", .init(text: "645"))

        #expect(recording.calls == [.routines(.fire(id: "trig_01ABC", .init(text: "645")))])
    }
}
