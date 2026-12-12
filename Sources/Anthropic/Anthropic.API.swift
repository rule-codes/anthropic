public import HTTP
public import HTTP_Router_Interface
public import Interface

extension Anthropic {
    @Interface
    @frozen public struct API: API.Interface, Sendable {
        public protocol Interface {
            var routines: Anthropic.Routines { get }
        }
    }
}

extension Anthropic.API: HTTP.Interface {}
