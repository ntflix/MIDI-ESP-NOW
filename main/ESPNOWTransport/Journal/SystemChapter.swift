enum SystemChapter: ByteEncodable, Hashable {
    case hasSystemReset(SystemResetChapter)
    case hasActiveSense(ActiveSenseChapter)
    case hasSequencerState(SystemTransportChapter)
    case hasMidiTimeCode(MidiTimeCodeChapter)
    case hasSystemExclusive(SysExJournalChapter)

    var encodedLength: Int {
        switch self {
        case .hasSystemReset(let chapter): return chapter.encodedLength
        case .hasActiveSense(let chapter): return chapter.encodedLength
        case .hasSequencerState(let chapter): return chapter.encodedLength
        case .hasMidiTimeCode(let chapter): return chapter.encodedLength
        case .hasSystemExclusive(let chapter): return chapter.encodedLength
        }
    }

    func encode(to buffer: inout ByteBuffer) throws(TransportError) {
        switch self {
        case .hasSystemReset(let chapter): try chapter.encode(to: &buffer)
        case .hasActiveSense(let chapter): try chapter.encode(to: &buffer)
        case .hasSequencerState(let chapter): try chapter.encode(to: &buffer)
        case .hasMidiTimeCode(let chapter): try chapter.encode(to: &buffer)
        case .hasSystemExclusive(let chapter): try chapter.encode(to: &buffer)
        }
    }

    static func decodeAll(
        from buffer: inout ByteBuffer,
        header: SystemJournalHeader
    ) throws(TransportError) -> [SystemChapter] {
        var chapters: [SystemChapter] = []
        chapters.reserveCapacity(header.toc.count)

        if header.toc.hasSystemReset {
            chapters.append(.hasSystemReset(try SystemResetChapter.decode(from: &buffer)))
        }
        if header.toc.hasActiveSense {
            chapters.append(.hasActiveSense(try ActiveSenseChapter.decode(from: &buffer)))
        }
        if header.toc.hasSequencerState {
            chapters.append(.hasSequencerState(try SystemTransportChapter.decode(from: &buffer)))
        }
        if header.toc.hasMidiTimeCode {
            chapters.append(.hasMidiTimeCode(try MidiTimeCodeChapter.decode(from: &buffer)))
        }
        if header.toc.hasSystemExclusive {
            chapters.append(.hasSystemExclusive(try SysExJournalChapter.decode(from: &buffer)))
        }

        return chapters
    }
}
