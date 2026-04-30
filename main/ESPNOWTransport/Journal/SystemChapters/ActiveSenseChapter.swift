struct ActiveSenseChapter: ByteCodable, Hashable {
    var sBit: Bool

    var encodedLength: Int { 1 }

    func encode(to buffer: inout ByteBuffer) throws(TransportError) {
        var byte: UInt8 = 0
        if sBit { byte |= 0x80 }
        buffer.write(byte)
    }

    static func decode(from buffer: inout ByteBuffer) throws(TransportError) -> Self {
        guard let byte = try? buffer.readByte() else {
            throw TransportError.truncated
        }
        return Self(sBit: (byte & 0x80) != 0)
    }
}
