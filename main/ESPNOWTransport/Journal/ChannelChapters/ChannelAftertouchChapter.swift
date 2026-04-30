struct ChannelAftertouchChapter: ByteCodable, Hashable {
    var pressure: UInt8

    var encodedLength: Int { 1 }

    func encode(to buffer: inout ByteBuffer) throws(TransportError) {
        guard pressure <= 0x7F else {
            throw TransportError.MIDIValueOutOfRange
        }

        buffer.write(pressure & 0x7F)
    }

    static func decode(from buffer: inout ByteBuffer) throws(TransportError) -> Self {
        guard let b = try? buffer.readByte() else {
            throw TransportError.truncated
        }

        return Self(pressure: b & 0x7F)
    }
}
