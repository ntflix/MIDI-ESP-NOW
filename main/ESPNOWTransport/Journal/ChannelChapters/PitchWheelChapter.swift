struct PitchWheelChapter: ByteCodable, Hashable {
    var value: UInt16

    var encodedLength: Int { 2 }

    func encode(to buffer: inout ByteBuffer) throws(TransportError) {
        guard value <= 0x3FFF else {
            throw TransportError.MIDIValueOutOfRange
        }

        let first = UInt8(value & 0x7F)
        let second = UInt8((value >> 7) & 0x7F)

        buffer.write(first)
        buffer.write(second)
    }

    static func decode(from buffer: inout ByteBuffer) throws(TransportError) -> Self {
        guard let b0 = try? buffer.readByte(),
            let b1 = try? buffer.readByte()
        else {
            throw TransportError.truncated
        }

        let first = UInt16(b0 & 0x7F)
        let second = UInt16(b1 & 0x7F)

        return Self(value: first | (second << 7))
    }
}
