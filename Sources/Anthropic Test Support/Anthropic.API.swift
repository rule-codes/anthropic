public import Anthropic

extension Anthropic.API {
    public static func holding(_ routines: [Anthropic.Routine.ID]) -> Self {
        Self(routines: .holding(routines))
    }

    public static func served(_ api: Anthropic.API) -> @Sendable (HTTP.Router.Request) async -> HTTP.Router.Response {
        { request in await HTTP.answer(request, with: api) }
    }
}
