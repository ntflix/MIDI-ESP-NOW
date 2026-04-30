struct ChannelJournalHeader: ByteCodable, Hashable {
    var isSinglePacketLoss: Bool
    var midiChannel: UInt8  // 0...15
    var usesEnhancedControlChangeEncoding: Bool
    var length: UInt16
    var toc: ChannelTOC

    var encodedLength: Int { 3 }

    func encode(to buffer: inout ByteBuffer) throws(TransportError) {
        guard midiChannel <= 0x0F, length <= 0x03FF else {
            throw TransportError.MIDIValueOutOfRange
        }

        var b0: UInt8 = 0
        if isSinglePacketLoss { b0 |= 0x80 }
        b0 |= (midiChannel & 0x0F) << 3
        if usesEnhancedControlChangeEncoding { b0 |= 0x04 }
        b0 |= UInt8((length >> 8) & 0x03)

        let b1 = UInt8(length & 0xFF)

        buffer.write(b0)
        buffer.write(b1)
        try toc.encode(to: &buffer)
    }

    static func decode(from buffer: inout ByteBuffer) throws(TransportError) -> Self {
        guard let b0 = try? buffer.readByte(),
            let b1 = try? buffer.readByte()
        else {
            throw TransportError.truncated
        }

        let isSinglePacketLoss = (b0 & 0x80) != 0
        let midiChannel = (b0 >> 3) & 0x0F
        let usesEnhancedControlChangeEncoding = (b0 & 0x04) != 0
        let length = (UInt16(b0 & 0x03) << 8) | UInt16(b1)

        let toc = try ChannelTOC.decode(from: &buffer)

        return Self(
            isSinglePacketLoss: isSinglePacketLoss,
            midiChannel: midiChannel,
            usesEnhancedControlChangeEncoding: usesEnhancedControlChangeEncoding,
            length: length,
            toc: toc
        )
    }
}
