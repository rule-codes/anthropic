#if HTTPClient
    import Anthropic
    import Anthropic_HTTP_Client
    import Anthropic_Test_Support
    import HTTP
    import HTTP_Client
    import HTTP_Client_Interface
    import HTTP_Router
    import HTTP_Router_Interface
    import IETF_RFC_3986
    import IETF_RFC_9110
    import Synchronization
    import Testing

    extension Anthropic.Routine {
        @Suite
        struct Test {
            @Suite
            struct Integration {}
        }
    }

    extension Anthropic.Routine.Test.Integration {
        @Test
        func `the client sends each fire to the origin with the token, the version and the beta`() async throws {
            let asked = Mutex<[HTTP.Router.Request]>([])
            let fake = Anthropic.API.served(.holding(["trig_01ABC"]))
            let network = HTTP.Client.answered { request in
                asked.withLock { $0.append(request) }
                return await fake(request)
            }
            let anthropic = Anthropic.API(over: try Anthropic.client(token: "secret-token", over: network))

            #expect(try await anthropic.routines.fire(id: "trig_01ABC", .init(text: "645")).session == "session_645")
            let request = try #require(asked.withLock { $0.first })
            #expect(request.target.reference == "https://api.anthropic.com/v1/claude_code/routines/trig_01ABC/fire")
            #expect(request.headers[.authorization].first?.text == "Bearer secret-token")
            #expect(request.headers[.init(unchecked: "anthropic-version")].first?.text == "2023-06-01")
            #expect(request.headers[.init(unchecked: "anthropic-beta")].first?.text == "experimental-cc-routine-2026-04-01")
        }

        @Test
        func `a fire address gives its origin and its routine, and any other address gives nothing`() throws {
            let located = try #require(Anthropic.Routine.located("https://api.anthropic.com/v1/claude_code/routines/trig_01ABC/fire"))
            #expect(located.origin.value == "https://api.anthropic.com")
            #expect(located.id == "trig_01ABC")
            #expect(Anthropic.Routine.located("http://127.0.0.1:8080/v1/claude_code/routines/trig_1/fire")?.id == "trig_1")
            for address in ["https://example.com/", "https://api.anthropic.com/v1/claude_code/routines//fire", "https://api.anthropic.com/v1/claude_code/routines/trig_1", "trig_1/fire"] {
                #expect(Anthropic.Routine.located(address)?.id == nil)
            }
        }
    }
#endif
