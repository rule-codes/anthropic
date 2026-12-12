public import HTTP
public import HTTP_Router_Interface
public import Interface
public import JSON
import JSON_Macros

extension Anthropic {
    @Interface(inputConformances: ["Swift.Hashable", "Swift.Sendable"], inputAttributes: "@Coded(nulls: .omitted)")
    @frozen public struct Routines: Routines.Interface, Sendable {
        public protocol Interface {
            func fire(
                id: Anthropic.Routine.ID,
                _ fire: Anthropic.Routine.Fire
            ) async throws(Anthropic.Failure) -> Anthropic.Routine.Fired
        }
    }
}

extension Anthropic.Routines: HTTP.Interface {}

extension Anthropic.Routines.Fire.Input: JSON.Coded {}
