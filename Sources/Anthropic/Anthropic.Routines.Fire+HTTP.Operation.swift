public import HTTP
import HTTP_Router
public import HTTP_Router_Interface
public import HTTP_Router_JSON
import IETF_RFC_9110

extension Anthropic.Routines.Fire: HTTP.Operation {
    public static var route: HTTP.Route<Input> {
        .post
        "v1/claude_code/routines"
        \.id
        "fire"
        HTTP.Body.json(Anthropic.Routine.Fire.self)
    }
}
