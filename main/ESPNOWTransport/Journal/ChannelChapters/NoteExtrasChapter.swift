struct NoteExtrasChapter: ByteCodable, Hashable {
    var overlaps: [NoteOverlap]

    var encodedLength: Int {
        1 + overlaps.count * 2
    }

    func encode(to buffer: inout ByteBuffer) throws(TransportError) {
        guard !overlaps.isEmpty, overlaps.count <= 128 else {
            throw TransportError.MIDIValueOutOfRange
        }

        buffer.write(UInt8((overlaps.count - 1) & 0x7F))

        for overlap in overlaps {
            try overlap.encode(to: &buffer)
        }
    }

    static func decode(from buffer: inout ByteBuffer) throws(TransportError) -> Self {
        guard let header = try? buffer.readByte() else {
            throw TransportError.truncated
        }

        let count = Int(header & 0x7F) + 1
        var overlaps: [NoteOverlap] = []
        overlaps.reserveCapacity(count)

        for _ in 0..<count {
            overlaps.append(try NoteOverlap.decode(from: &buffer))
        }

        return Self(overlaps: overlaps)
    }
}
