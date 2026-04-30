struct SystemJournalHeader: ByteCodable, Hashable {
    var isSinglePacketLoss: Bool
    var toc: SystemTOC
    var length: UInt16

    var encodedLength: Int { 2 }

    func encode(to buffer: inout ByteBuffer) throws(TransportError) {
        guard length <= 0x03FF else {
            throw TransportError.MIDIValueOutOfRange
        }

        var b0: UInt8 = 0
        if isSinglePacketLoss { b0 |= 0x80 }
        if toc.hasSystemReset { b0 |= 0x40 }
        if toc.hasActiveSense { b0 |= 0x20 }
        if toc.hasSequencerState { b0 |= 0x10 }
        if toc.hasMidiTimeCode { b0 |= 0x08 }
        if toc.hasSystemExclusive { b0 |= 0x04 }

        b0 |= UInt8((length >> 8) & 0x03)
        let b1 = UInt8(length & 0xFF)

        buffer.write(b0)
        buffer.write(b1)
    }

    static func decode(from buffer: inout ByteBuffer) throws(TransportError) -> Self {
        guard let b0 = try? buffer.readByte(),
            let b1 = try? buffer.readByte()
        else {
            throw TransportError.truncated
        }

        let isSinglePacketLoss = (b0 & 0x80) != 0
        let toc = SystemTOC(
            hasSystemReset: (b0 & 0x40) != 0,
            hasActiveSense: (b0 & 0x20) != 0,
            hasSequencerState: (b0 & 0x10) != 0,
            hasMidiTimeCode: (b0 & 0x08) != 0,
            hasSystemExclusive: (b0 & 0x04) != 0
        )
        let length = (UInt16(b0 & 0x03) << 8) | UInt16(b1)

        return Self(isSinglePacketLoss: isSinglePacketLoss, toc: toc, length: length)
    }
}
