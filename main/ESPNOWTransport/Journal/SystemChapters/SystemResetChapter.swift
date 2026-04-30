struct SystemResetChapter: ByteCodable, Hashable {
    var sBit: Bool
    var f3: Bool // Song Select
    var f6: Bool // Tune Request
    var ff: Bool // Reset

    // Unofficial/Undefined common commands sometimes found
    var f4: Bool
    var f5: Bool
    var f9: Bool
    var fd: Bool

    var encodedLength: Int { 1 }

    func encode(to buffer: inout ByteBuffer) throws(TransportError) {
        var byte: UInt8 = 0
        if sBit { byte |= 0x80 }
        if f3 { byte |= 0x40 }
        if f6 { byte |= 0x20 }
        if ff { byte |= 0x10 }
        if f4 { byte |= 0x08 }
        if f5 { byte |= 0x04 }
        if f9 { byte |= 0x02 }
        if fd { byte |= 0x01 }
        buffer.write(byte)
    }

    static func decode(from buffer: inout ByteBuffer) throws(TransportError) -> Self {
        guard let byte = try? buffer.readByte() else {
            throw TransportError.truncated
        }
        return Self(
            sBit: (byte & 0x80) != 0,
            f3: (byte & 0x40) != 0,
            f6: (byte & 0x20) != 0,
            ff: (byte & 0x10) != 0,
            f4: (byte & 0x08) != 0,
            f5: (byte & 0x04) != 0,
            f9: (byte & 0x02) != 0,
            fd: (byte & 0x01) != 0
        )
    }
}