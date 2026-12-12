public import Anthropic

extension Anthropic.Routines {
    public static func holding(_ routines: [Anthropic.Routine.ID]) -> Self {
        Self(fire: { input throws(Anthropic.Failure) in
            guard routines.contains(input.id) else {
                throw .refused(.missing(input.id), .notFound)
            }
            guard input.fire.text.count <= Anthropic.Routine.Fire.limit else {
                throw .refused(.long, .badRequest)
            }
            let session = "session_\(input.fire.text.prefix(32))"
            return Anthropic.Routine.Fired(session: session, address: "https://claude.ai/code/\(session)")
        })
    }

    public static func refusing(_ failure: Anthropic.Failure) -> Self {
        Self(fire: { _ throws(Anthropic.Failure) in throw failure })
    }
}
