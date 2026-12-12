import Byte

func text(_ bytes: [Byte]?) -> String {
    String(decoding: (bytes ?? []).map(\.bitPattern), as: UTF8.self)
}
