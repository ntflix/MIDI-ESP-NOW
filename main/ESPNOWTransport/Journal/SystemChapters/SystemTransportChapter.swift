struct SystemTransportChapter: ByteCodable, Hashable {
    var sBit: Bool
    var nBit: Bool  // Start/Continue (1) vs Stop (0)
    var dBit: Bool  // Downbeat played (1) vs pending (0)
    var top: UInt8  // 3 bits (TOP)
    var clock: UInt16?  // C bit triggers this
    var timetools: UInt32?  // T bit triggers this (24-bit value)

    var encodedLength: Int {
        1 + (clock != nil ? 2 : 0) + (timetools != nil ? 3 : 0)
    }

    func encode(to buffer: inout ByteBuffer) throws(TransportError) {
        guard top <= 0x07 else { throw TransportError.MIDIValueOutOfRange }
        if let t = timetools {
            guard t <= 0x00FF_FFFF else { throw TransportError.MIDIValueOutOfRange }
        }

        var header: UInt8 = 0
        if sBit { header |= 0x80 }
        if nBit { header |= 0x40 }
        if dBit { header |= 0x20 }
        if clock != nil { header |= 0x10 }
        if timetools != nil { header |= 0x08 }
        header |= (top & 0x07)
        buffer.write(header)

        if let c = clock {
            buffer.write(UInt8((c >> 8) & 0xFF))
            buffer.write(UInt8(c & 0xFF))
        }

        if let t = timetools {
            buffer.write(UInt8((t >> 16) & 0xFF))
            buffer.write(UInt8((t >> 8) & 0xFF))
            buffer.write(UInt8(t & 0xFF))
        }
    }

    static func decode(from buffer: inout ByteBuffer) throws(TransportError) -> Self {
        guard let header = try? buffer.readByte() else {
            throw TransportError.truncated
        }

        let cBit = (header & 0x10) != 0
        let tBit = (header & 0x08) != 0

        var clock: UInt16? = nil
        if cBit {
            guard let b0 = try? buffer.readByte(),
                let b1 = try? buffer.readByte()
            else {
                throw TransportError.truncated
            }
            clock = (UInt16(b0) << 8) | UInt16(b1)
        }

        var timetools: UInt32? = nil
        if tBit {
            guard let b0 = try? buffer.readByte(),
                let b1 = try? buffer.readByte(),
                let b2 = try? buffer.readByte()
            else {
                throw TransportError.truncated
            }
            timetools = (UInt32(b0) << 16) | (UInt32(b1) << 8) | UInt32(b2)
        }

        return Self(
            sBit: (header & 0x80) != 0,
            nBit: (header & 0x40) != 0,
            dBit: (header & 0x20) != 0,
            top: header & 0x07,
            clock: clock,
            timetools: timetools
        )
    }
}
