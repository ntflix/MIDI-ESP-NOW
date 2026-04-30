struct ControlChangeChapter: ByteCodable, Hashable {
    var sBit: Bool = false
    var logs: [ControllerLog]

    var encodedLength: Int { 1 + logs.count * 2 }

    func encode(to buffer: inout ByteBuffer) throws(TransportError) {
        guard !logs.isEmpty, logs.count <= 128 else {
            throw TransportError.MIDIValueOutOfRange
        }

        let header = (sBit ? 0x80 : 0x00) | UInt8((logs.count - 1) & 0x7F)
        buffer.write(header)

        for log in logs {
            try log.encode(to: &buffer)
        }
    }

    static func decode(from buffer: inout ByteBuffer) throws(TransportError) -> Self {
        guard let header = try? buffer.readByte() else {
            throw TransportError.truncated
        }

        let sBit = (header & 0x80) != 0
        let count = Int(header & 0x7F) + 1

        var logs: [ControllerLog] = []
        logs.reserveCapacity(count)

        for _ in 0..<count {
            logs.append(try ControllerLog.decode(from: &buffer))
        }

        return Self(sBit: sBit, logs: logs)
    }
}

enum ControllerLog: ByteCodable, Hashable {
    case value(number: UInt8, value: UInt8, sBit: Bool)
    case toggle(number: UInt8, toggleCount: UInt8, sBit: Bool)
    case count(number: UInt8, commandCount: UInt8, sBit: Bool)

    var encodedLength: Int { 2 }

    func encode(to buffer: inout ByteBuffer) throws(TransportError) {
        let s: UInt8
        let number: UInt8
        let second: UInt8

        switch self {
        case .value(let n, let v, let sBit):
            guard n <= 0x7F, v <= 0x7F else { throw TransportError.MIDIValueOutOfRange }
            s = sBit ? 0x80 : 0
            number = n
            second = v

        case .toggle(let n, let alt, let sBit):
            guard n <= 0x7F, alt <= 0x3F else { throw TransportError.MIDIValueOutOfRange }
            s = sBit ? 0x80 : 0
            number = n
            second = 0x80 | alt  // A=1, T=0

        case .count(let n, let alt, let sBit):
            guard n <= 0x7F, alt <= 0x3F else { throw TransportError.MIDIValueOutOfRange }
            s = sBit ? 0x80 : 0
            number = n
            second = 0xC0 | alt  // A=1, T=1
        }

        buffer.write(s | number)
        buffer.write(second)
    }

    static func decode(from buffer: inout ByteBuffer) throws(TransportError) -> Self {
        guard let b0 = try? buffer.readByte(),
            let b1 = try? buffer.readByte()
        else {
            throw TransportError.truncated
        }

        let sBit = (b0 & 0x80) != 0
        let number = b0 & 0x7F
        let aBit = (b1 & 0x80) != 0

        if !aBit {
            return .value(number: number, value: b1 & 0x7F, sBit: sBit)
        }

        let tBit = (b1 & 0x40) != 0
        let alt = b1 & 0x3F

        return tBit
            ? .count(number: number, commandCount: alt, sBit: sBit)
            : .toggle(number: number, toggleCount: alt, sBit: sBit)
    }
}
