public import Anthropic

extension Anthropic.API {
    @frozen
    public enum Laws {}
}

extension Anthropic.API.Laws {
    public static func reads(_ call: Anthropic.API.Call) throws(HTTP.Router.Error) -> Bool {
        try HTTP.Law.reads(call, with: Anthropic.API.router)
    }

    public static func answers<Head: HTTP.Answered>(
        _ operation: Head.Type,
        _ input: Head.Input,
        at path: Interface.Path<Anthropic.API, Head.Owner>,
        as implementation: Anthropic.API
    ) async -> Bool
    where Head.Input: Copyable, Head.Output: Equatable & Copyable, Head.Failure: Equatable {
        await HTTP.Law.answers(operation, input, at: path, as: implementation)
    }
}
