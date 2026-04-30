enum ActiveNote: ByteCodable, Hashable {
    case noteOn(noteNumber: UInt8, velocity: UInt8)
    case noteOff(noteNumber: UInt8)

    var encodedLength: Int { 2 }

    func encode(to buffer: inout ByteBuffer) throws(TransportError) {
        switch self {
        case .noteOn(let noteNumber, let velocity):
            guard noteNumber <= 0x7F, velocity <= 0x7F else {
                throw TransportError.MIDIValueOutOfRange
            }
            buffer.write(noteNumber & 0x7F)
            buffer.write(0x80 | (velocity & 0x7F))  // Y=1
        case .noteOff:
            throw TransportError.invalidFormat
        }
    }

    static func decode(from buffer: inout ByteBuffer) throws(TransportError) -> Self {
        guard let b0 = try? buffer.readByte(),
            let b1 = try? buffer.readByte()
        else {
            throw TransportError.truncated
        }

        let noteNumber = b0 & 0x7F
        let isNoteOn = (b1 & 0x80) != 0
        let velocity = b1 & 0x7F

        if !isNoteOn {
            throw TransportError.invalidFormat
        }

        return .noteOn(noteNumber: noteNumber, velocity: velocity)
    }
}
