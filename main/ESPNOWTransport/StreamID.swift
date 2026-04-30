enum StreamID: Hashable, RawRepresentable {
    case data(UInt8)
    case control

    init?(rawValue: UInt8) {
        if rawValue == 0xFF {
            self = .control
        } else {
            self = .data(rawValue)
        }
    }

    var rawValue: UInt8 {
        switch self {
        case .data(let value): return value
        case .control: return 0xFF
        }
    }

    var isControl: Bool {
        if case .control = self { return true }
        return false
    }
}
