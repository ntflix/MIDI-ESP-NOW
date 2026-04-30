enum NoteOverlap: ByteCodable, Hashable {
    case count(noteNumber: UInt8, count: UInt8)
    case releaseVelocity(noteNumber: UInt8, velocity: UInt8)

    var encodedLength: Int { 2 }

    func encode(to buffer: inout ByteBuffer) throws(TransportError) {
        switch self {
        case .count(let noteNumber, let count):
            guard noteNumber <= 0x7F, count <= 0x7F else {
                throw TransportError.MIDIValueOutOfRange
            }
            buffer.write(noteNumber & 0x7F)
            buffer.write(count & 0x7F)  // V=0
        case .releaseVelocity(let noteNumber, let velocity):
            guard noteNumber <= 0x7F, velocity <= 0x7F else {
                throw TransportError.MIDIValueOutOfRange
            }
            buffer.write(noteNumber & 0x7F)
            buffer.write(0x80 | (velocity & 0x7F))  // V=1
        }
    }

    static func decode(from buffer: inout ByteBuffer) throws(TransportError) -> Self {
        guard let b0 = try? buffer.readByte(),
            let b1 = try? buffer.readByte()
        else {
            throw TransportError.truncated
        }

        let noteNumber = b0 & 0x7F
        let isReleaseVelocity = (b1 & 0x80) != 0
        let value = b1 & 0x7F

        return isReleaseVelocity
            ? .releaseVelocity(noteNumber: noteNumber, velocity: value)
            : .count(noteNumber: noteNumber, count: value)
    }
}
