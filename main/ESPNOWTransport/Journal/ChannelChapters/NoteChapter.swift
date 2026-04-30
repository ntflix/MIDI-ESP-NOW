struct NoteChapter: ByteCodable, Hashable {
    var activeNotes: [ActiveNote]

    var encodedLength: Int {
        let (noteOns, offRange) = Self.partition(activeNotes)
        let offBytes = offRange.map { $0.count } ?? 0
        return 2 + (noteOns.count * 2) + offBytes
    }

    func encode(to buffer: inout ByteBuffer) throws(TransportError) {
        let (noteOns, offRange) = Self.partition(activeNotes)

        let noteOnCount = noteOns.count
        guard noteOnCount <= 128 else {
            throw TransportError.MIDIValueOutOfRange
        }

        let lenField: UInt8
        if noteOnCount == 128 {
            if offRange != nil {
                throw TransportError.invalidFormat
            }
            lenField = 127
        } else {
            lenField = UInt8(noteOnCount)
        }

        let lowNibble: UInt8
        let highNibble: UInt8
        let offBytes: [UInt8]

        if let offRange {
            lowNibble = UInt8(offRange.low)
            highNibble = UInt8(offRange.high)
            offBytes = offRange.bytes
        } else {
            lowNibble = 0xF
            highNibble = noteOnCount == 128 ? 0x0 : 0x1
            offBytes = []
        }

        // The B bit is hardcoded to 1 because this struct does not carry the previous-packet dependency needed to compute optimisation for setting B=1 when the prior packet's MIDI command section includes a NoteOff for the channel.
        // The RFC says B is default 1 and only forced to 0 in that prior-packet case; using 1 is safe unless we want to thread packet-history context into the encoder (which we might want to in future). #TODO
        let bBit: UInt8 = 0x80

        buffer.write(bBit | lenField)
        buffer.write((lowNibble << 4) | highNibble)

        for note in noteOns {
            try note.encode(to: &buffer)
        }

        for b in offBytes {
            buffer.write(b)
        }
    }

    static func decode(from buffer: inout ByteBuffer) throws(TransportError) -> Self {
        guard let h0 = try? buffer.readByte(),
            let h1 = try? buffer.readByte()
        else {
            throw TransportError.truncated
        }

        let lenField = Int(h0 & 0x7F)
        let low = Int((h1 >> 4) & 0x0F)
        let high = Int(h1 & 0x0F)

        let noteOnCount: Int
        let offByteCount: Int

        if low <= high {
            offByteCount = high - low + 1
            noteOnCount = lenField
        } else if low == 15 && high == 0 {
            offByteCount = 0
            noteOnCount = (lenField == 127) ? 128 : 127
        } else if low == 15 && high == 1 {
            offByteCount = 0
            noteOnCount = lenField
        } else {
            throw TransportError.invalidFormat
        }

        var result: [ActiveNote] = []
        result.reserveCapacity(noteOnCount + offByteCount * 8)

        for _ in 0..<noteOnCount {
            result.append(try ActiveNote.decode(from: &buffer))
        }

        if offByteCount > 0 {
            for i in 0..<offByteCount {
                guard let byte = try? buffer.readByte() else {
                    throw TransportError.truncated
                }
                let baseNote = (low + i) * 8
                for bit in 0..<8 {
                    if (byte & (1 << (7 - bit))) != 0 {
                        let noteNumber = UInt8(baseNote + bit)
                        result.append(.noteOff(noteNumber: noteNumber))
                    }
                }
            }
        }

        return Self(activeNotes: result)
    }

    private static func partition(_ notes: [ActiveNote]) -> (
        noteOns: [ActiveNote], offRange: OffBitRange?
    ) {
        var noteOns: [ActiveNote] = []
        var offs: [UInt8] = []

        for note in notes {
            switch note {
            case .noteOn:
                noteOns.append(note)
            case .noteOff(let noteNumber):
                offs.append(noteNumber)
            }
        }

        guard !offs.isEmpty else {
            return (noteOns, nil)
        }

        let lowByte = Int(offs.min()! / 8)
        let highByte = Int(offs.max()! / 8)
        let count = highByte - lowByte + 1
        var bytes = Array(repeating: UInt8(0), count: count)

        for note in offs {
            let noteInt = Int(note)
            let byteIndex = (noteInt / 8) - lowByte
            let bitIndex = noteInt % 8
            bytes[byteIndex] |= UInt8(1 << (7 - bitIndex))
        }

        return (noteOns, OffBitRange(low: lowByte, high: highByte, bytes: bytes))
    }

    private struct OffBitRange: Hashable {
        let low: Int
        let high: Int
        let bytes: [UInt8]

        var count: Int { bytes.count }
    }
}
