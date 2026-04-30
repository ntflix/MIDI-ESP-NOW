struct PolyAftertouchChapter: ByteCodable, Hashable {
    var pressures: [PolyPressure]

    var encodedLength: Int {
        1 + pressures.count * 2
    }

    func encode(to buffer: inout ByteBuffer) throws(TransportError) {
        guard !pressures.isEmpty, pressures.count <= 128 else {
            throw TransportError.MIDIValueOutOfRange
        }

        buffer.write(UInt8((pressures.count - 1) & 0x7F))

        for pressure in pressures {
            try pressure.encode(to: &buffer)
        }
    }

    static func decode(from buffer: inout ByteBuffer) throws(TransportError) -> Self {
        guard let header = try? buffer.readByte() else {
            throw TransportError.truncated
        }

        let count = Int(header & 0x7F) + 1
        var pressures: [PolyPressure] = []
        pressures.reserveCapacity(count)

        for _ in 0..<count {
            pressures.append(try PolyPressure.decode(from: &buffer))
        }

        return Self(pressures: pressures)
    }
}
