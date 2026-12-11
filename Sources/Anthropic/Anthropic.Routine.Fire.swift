public import Byte
public import HTTP
public import HTTP_Client
import IETF_RFC_3986
public import IETF_RFC_9110
import JSON

extension Anthropic.Routine {
    public struct Fire: Sendable {
        public let address: String

        let token: String

        public let client: HTTP.Client

        public init(address: String, token: String, client: HTTP.Client) {
            self.address = address
            self.token = token
            self.client = client
        }
    }
}

extension Anthropic.Routine.Fire: CustomStringConvertible {
    public var description: String { "fire \(Self.task(address))" }
}

extension Anthropic.Routine.Fire {
    public static var version: String { "2023-06-01" }

    public static var beta: String { "experimental-cc-routine-2026-04-01" }

    public static var limit: Int { 65_536 }

    public static func task(_ address: String) -> String {
        let parts = address.split(separator: "/")
        guard parts.count >= 2, parts.last == "fire" else { return "" }
        return String(parts[parts.count - 2])
    }

    public static func request(_ text: String, address: String, token: String) throws(Refusal) -> IETF.RFC.`9110`.Message.Request<[Byte]> {
        guard text.count <= limit else { throw .refused(status: 400, kind: "text over \(limit) characters") }
        let resource: IETF.RFC.`3986`.URI
        do throws(IETF.RFC.`3986`.Error) {
            resource = try IETF.RFC.`3986`.URI(address)
        } catch {
            throw .unreachable
        }
        var headers = IETF.RFC.`9110`.Message.Headers()
        do throws(IETF.RFC.`9110`.Field.Error) {
            headers.append(try .init(name: "Authorization", value: "Bearer \(token)"))
            headers.append(try .init(name: "anthropic-version", value: version))
            headers.append(try .init(name: "anthropic-beta", value: beta))
            headers.append(try .init(name: "Content-Type", value: "application/json"))
        } catch {
            throw .unreachable
        }
        let body = JSON.object([("text", .string(text))]).serialize()
        return .init(method: .post, target: .resource(resource), headers: headers, content: [Byte](utf8: body))
    }

    public static func outcome(_ response: IETF.RFC.`9110`.Message.Response<[Byte]>) throws(Refusal) -> Started {
        let json: JSON
        do {
            json = try JSON.parse(response.content ?? [])
        } catch {
            json = .null
        }
        switch response.status.code {
        case 200..<300:
            let session = json["claude_code_session_id"]
            guard session.isString, !String(session).isEmpty else { throw .unreadable }
            let address = json["claude_code_session_url"]
            return .init(session: String(session), address: address.isString ? String(address) : "")

        case 429:
            throw .limited(after: response.headers[.retryAfter].first.flatMap { Int($0.text) })

        case 500..<600:
            throw .unavailable(status: response.status.code)

        default:
            let kind = json["error"]["type"]
            throw .refused(status: response.status.code, kind: kind.isString ? String(kind) : "")
        }
    }

    public func callAsFunction(_ text: String) async throws(Refusal) -> Started {
        let request = try Self.request(text, address: address, token: token)
        let response: IETF.RFC.`9110`.Message.Response<[Byte]>
        do throws(HTTP.Client.Error) {
            response = try await client.send(request)
        } catch {
            throw .unreachable
        }
        return try Self.outcome(response)
    }
}
