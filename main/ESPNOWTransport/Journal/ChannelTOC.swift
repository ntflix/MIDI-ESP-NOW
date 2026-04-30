struct ChannelTOC: ByteCodable, Hashable {
    var hasProgramChange: Bool  // P bit
    var hasControlChange: Bool  // C bit
    var hasParameterSystem: Bool  // M bit
    var hasPitchWheel: Bool  // W bit
    var hasNote: Bool  // N bit
    var hasNoteExtras: Bool  // E bit
    var hasChannelAftertouch: Bool  // T bit
    var hasPolyAftertouch: Bool  // A bit

    init(
        hasProgramChange: Bool = false,
        hasControlChange: Bool = false,
        hasParameterSystem: Bool = false,
        hasPitchWheel: Bool = false,
        hasNote: Bool = false,
        hasNoteExtras: Bool = false,
        hasChannelAftertouch: Bool = false,
        hasPolyAftertouch: Bool = false
    ) {
        self.hasProgramChange = hasProgramChange
        self.hasControlChange = hasControlChange
        self.hasParameterSystem = hasParameterSystem
        self.hasPitchWheel = hasPitchWheel
        self.hasNote = hasNote
        self.hasNoteExtras = hasNoteExtras
        self.hasChannelAftertouch = hasChannelAftertouch
        self.hasPolyAftertouch = hasPolyAftertouch
    }

    var encodedLength: Int { 1 }

    var isEmpty: Bool {
        !(hasProgramChange || hasControlChange || hasParameterSystem || hasPitchWheel || hasNote
            || hasNoteExtras || hasChannelAftertouch || hasPolyAftertouch)
    }

    var count: Int {
        (hasProgramChange ? 1 : 0) + (hasControlChange ? 1 : 0) + (hasParameterSystem ? 1 : 0)
            + (hasPitchWheel ? 1 : 0) + (hasNote ? 1 : 0) + (hasNoteExtras ? 1 : 0)
            + (hasChannelAftertouch ? 1 : 0) + (hasPolyAftertouch ? 1 : 0)
    }

    func encode(to buffer: inout ByteBuffer) throws(TransportError) {
        var byte: UInt8 = 0
        if hasProgramChange { byte |= 0x80 }
        if hasControlChange { byte |= 0x40 }
        if hasParameterSystem { byte |= 0x20 }
        if hasPitchWheel { byte |= 0x10 }
        if hasNote { byte |= 0x08 }
        if hasNoteExtras { byte |= 0x04 }
        if hasChannelAftertouch { byte |= 0x02 }
        if hasPolyAftertouch { byte |= 0x01 }
        buffer.write(byte)
    }

    static func decode(from buffer: inout ByteBuffer) throws(TransportError) -> Self {
        guard let byte = try? buffer.readByte() else {
            throw TransportError.truncated
        }

        return Self(
            hasProgramChange: (byte & 0x80) != 0,
            hasControlChange: (byte & 0x40) != 0,
            hasParameterSystem: (byte & 0x20) != 0,
            hasPitchWheel: (byte & 0x10) != 0,
            hasNote: (byte & 0x08) != 0,
            hasNoteExtras: (byte & 0x04) != 0,
            hasChannelAftertouch: (byte & 0x02) != 0,
            hasPolyAftertouch: (byte & 0x01) != 0
        )
    }
}
