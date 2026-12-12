import Byte
public import Coder
public import HTTP
public import HTTP_Router
public import IETF_RFC_9110
import JSON

extension Anthropic.Failure {
    @frozen public struct Refusal: Sendable {
        public init() {}
    }
}

extension Anthropic.Failure.Refusal {
    static var retry: IETF.RFC.`9110`.Field.Name { .init(unchecked: "Retry-After") }
}

extension Anthropic.Failure.Refusal: Coding {
    public typealias Input = HTTP.Router.Response

    public typealias Output = Anthropic.Failure

    public typealias Buffer = HTTP.Router.Response

    public typealias Failure = HTTP.Router.Error

    public typealias Body = Never

    public func parse(_ input: inout HTTP.Router.Response) throws(HTTP.Router.Error) -> Anthropic.Failure {
        guard input.status.isClientError || input.status.isServerError else { throw .mismatch }
        let envelope: Anthropic.Error.Envelope?
        do throws(JSON.Error) {
            envelope = try input.content.map { content throws(JSON.Error) in try Anthropic.Error.Envelope.coder.parse(content.span) }
        } catch {
            envelope = nil
        }
        input.content = nil
        if input.status.code == 429 {
            return .limited(after: input.headers[Self.retry].first.flatMap { Int($0.text) })
        }
        if input.status.isServerError {
            return .unavailable(input.status)
        }
        return .refused(envelope?.error, input.status)
    }

    public func serialize(_ output: Anthropic.Failure, into buffer: inout HTTP.Router.Response) throws(HTTP.Router.Error) {
        let error: Anthropic.Error?
        switch output {
        case .refused(let refusal, let status):
            guard status.isClientError, status.code != 429 else { throw .unprintable }
            buffer.status = status
            error = refusal

        case .limited(let after):
            buffer.status = .init(429)
            if let after {
                buffer.headers.append(HTTP.Field(name: Self.retry, value: .init(unchecked: "\(after)")))
            }
            error = Anthropic.Error(type: "rate_limit_error")

        case .unavailable(let status):
            guard status.isServerError else { throw .unprintable }
            buffer.status = status
            error = nil

        case .unreachable, .unreadable:
            throw .unprintable
        }
        buffer.headers.remove(.contentType)
        guard let error else {
            buffer.content = nil
            return
        }
        var text: [UInt8] = []
        do throws(JSON.Error) {
            try Anthropic.Error.Envelope.coder.serialize(.init(error: error), into: &text)
        } catch {
            throw .unprintable
        }
        buffer.headers.append(HTTP.Field(name: .contentType, value: .init(unchecked: "application/json")))
        buffer.content = text.map(Byte.init(bitPattern:))
    }
}
