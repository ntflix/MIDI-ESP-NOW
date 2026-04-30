struct MidiTimeCodeChapter: ByteCodable, Hashable {
    var sBit: Bool
    var qBit: Bool  // Quarter frame vs Full frame syntax for COMPLETE
    var dBit: Bool  // Direction: Reverse (1), Forward (0)
    var point: UInt8  // 3 bits

    var completeFrame: UInt32?
    var partialFrame: UInt32?

    var encodedLength: Int {
        1 + (completeFrame != nil ? 4 : 0) + (partialFrame != nil ? 4 : 0)
    }

    func encode(to buffer: inout ByteBuffer) throws(TransportError) {
        guard point <= 0x07 else { throw TransportError.MIDIValueOutOfRange }

        var header: UInt8 = 0
        if sBit { header |= 0x80 }
        if completeFrame != nil { header |= 0x40 }  // C bit
        if partialFrame != nil { header |= 0x20 }  // P bit
        if qBit { header |= 0x10 }
        if dBit { header |= 0x08 }
        header |= (point & 0x07)
        buffer.write(header)

        if let c = completeFrame {
            buffer.write(UInt8((c >> 24) & 0xFF))
            buffer.write(UInt8((c >> 16) & 0xFF))
            buffer.write(UInt8((c >> 8) & 0xFF))
            buffer.write(UInt8(c & 0xFF))
        }

        if let p = partialFrame {
            buffer.write(UInt8((p >> 24) & 0xFF))
            buffer.write(UInt8((p >> 16) & 0xFF))
            buffer.write(UInt8((p >> 8) & 0xFF))
            buffer.write(UInt8(p & 0xFF))
        }
    }

    static func decode(from buffer: inout ByteBuffer) throws(TransportError) -> Self {
        guard let header = try? buffer.readByte() else { throw TransportError.truncated }

        let cBit = (header & 0x40) != 0
        let pBit = (header & 0x20) != 0

        var completeFrame: UInt32? = nil
        if cBit {
            guard let b0 = try? buffer.readByte(),
                let b1 = try? buffer.readByte(),
                let b2 = try? buffer.readByte(),
                let b3 = try? buffer.readByte()
            else {
                throw TransportError.truncated
            }
            completeFrame = (UInt32(b0) << 24) | (UInt32(b1) << 16) | (UInt32(b2) << 8) | UInt32(b3)
        }

        var partialFrame: UInt32? = nil
        if pBit {
            guard let b0 = try? buffer.readByte(),
                let b1 = try? buffer.readByte(),
                let b2 = try? buffer.readByte(),
                let b3 = try? buffer.readByte()
            else {
                throw TransportError.truncated
            }
            partialFrame = (UInt32(b0) << 24) | (UInt32(b1) << 16) | (UInt32(b2) << 8) | UInt32(b3)
        }

        return Self(
            sBit: (header & 0x80) != 0,
            qBit: (header & 0x10) != 0,
            dBit: (header & 0x08) != 0,
            point: header & 0x07,
            completeFrame: completeFrame,
            partialFrame: partialFrame
        )
    }
}
