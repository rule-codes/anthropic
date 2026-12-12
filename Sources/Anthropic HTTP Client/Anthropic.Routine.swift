#if HTTPClient
    public import Anthropic
    public import IETF_RFC_3986

    extension Anthropic.Routine {
        public static func located(_ address: String) -> (origin: IETF.RFC.`3986`.URI, id: Anthropic.Routine.ID)? {
            let parts = address.split(separator: "/", omittingEmptySubsequences: false)
            guard
                parts.count == 8, parts[0].last == ":", parts[1].isEmpty, !parts[2].isEmpty,
                parts[3] == "v1", parts[4] == "claude_code", parts[5] == "routines", !parts[6].isEmpty, parts[7] == "fire"
            else { return nil }
            let origin: IETF.RFC.`3986`.URI
            do throws(IETF.RFC.`3986`.Error) {
                origin = try IETF.RFC.`3986`.URI("\(parts[0])//\(parts[2])")
            } catch {
                return nil
            }
            return (origin, Anthropic.Routine.ID(String(parts[6])))
        }
    }
#endif
