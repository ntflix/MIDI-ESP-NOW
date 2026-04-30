struct JournalSectionHeader: EnhancedChapterCHeader {
    let singlePacketLossOptimization: Bool
    let hasSystemJournal: Bool
    let hasChannelJournals: Bool
    let enhancedChapterCEncoding: Bool
    let totalChannels: UInt8
    let checkpointSequence: SequenceNumber

    var encodedLength: Int { 3 }

    func encode(to buffer: inout ByteBuffer) throws(TransportError) {
        var first: UInt8 = 0
        if self.singlePacketLossOptimization { first |= 0b1000_0000 }
        if self.hasSystemJournal { first |= 0b0100_0000 }
        if self.hasChannelJournals { first |= 0b0010_0000 }
        if self.enhancedChapterCEncoding { first |= 0b0001_0000 }

        first |= self.totalChannels & 0x0F

        buffer.write(first)
        buffer.write(checkpointSequence.rawValue)
    }

    static func decode(from buffer: inout ByteBuffer) throws(TransportError) -> Self {
        guard let first = try? buffer.readByte(),
            let checkpoint = try? buffer.readUInt16BE()
        else {
            throw TransportError.truncated
        }

        return .init(
            singlePacketLossOptimization: (first & 0b1000_0000) != 0,
            hasSystemJournal: (first & 0b0100_0000) != 0,
            hasChannelJournals: (first & 0b0010_0000) != 0,
            enhancedChapterCEncoding: (first & 0b0001_0000) != 0,
            totalChannels: first & 0x0F,
            checkpointSequence: SequenceNumber(rawValue: checkpoint)
        )
    }
}
