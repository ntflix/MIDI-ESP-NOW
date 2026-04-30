struct PolyPressure: ByteCodable, Hashable {
    var noteNumber: UInt8
    var pressure: UInt8

    var encodedLength: Int { 2 }

    func encode(to buffer: inout ByteBuffer) throws(TransportError) {
        guard noteNumber <= 0x7F, pressure <= 0x7F else {
            throw TransportError.MIDIValueOutOfRange
        }

        buffer.write(noteNumber & 0x7F)
        buffer.write(pressure & 0x7F)
    }

    static func decode(from buffer: inout ByteBuffer) throws(TransportError) -> Self {
        guard let b0 = try? buffer.readByte(),
            let b1 = try? buffer.readByte()
        else {
            throw TransportError.truncated
        }

        return Self(
            noteNumber: b0 & 0x7F,
            pressure: b1 & 0x7F
        )
    }
}
