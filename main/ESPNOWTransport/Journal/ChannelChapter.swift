enum ChannelChapter: ByteEncodable, Hashable {
    case programChange(ProgramChangeChapter)
    case controlChange(ControlChangeChapter)
    case parameterSystem(ParameterSystemChapter)
    case pitchWheel(PitchWheelChapter)
    case note(NoteChapter)
    case noteExtras(NoteExtrasChapter)
    case channelAftertouch(ChannelAftertouchChapter)
    case polyAftertouch(PolyAftertouchChapter)

    var encodedLength: Int {
        switch self {
        case .programChange(let chapter): return chapter.encodedLength
        case .controlChange(let chapter): return chapter.encodedLength
        case .parameterSystem(let chapter): return chapter.encodedLength
        case .pitchWheel(let chapter): return chapter.encodedLength
        case .note(let chapter): return chapter.encodedLength
        case .noteExtras(let chapter): return chapter.encodedLength
        case .channelAftertouch(let chapter): return chapter.encodedLength
        case .polyAftertouch(let chapter): return chapter.encodedLength
        }
    }

    func encode(to buffer: inout ByteBuffer) throws(TransportError) {
        switch self {
        case .programChange(let chapter): try chapter.encode(to: &buffer)
        case .controlChange(let chapter): try chapter.encode(to: &buffer)
        case .parameterSystem(let chapter): try chapter.encode(to: &buffer)
        case .pitchWheel(let chapter): try chapter.encode(to: &buffer)
        case .note(let chapter): try chapter.encode(to: &buffer)
        case .noteExtras(let chapter): try chapter.encode(to: &buffer)
        case .channelAftertouch(let chapter): try chapter.encode(to: &buffer)
        case .polyAftertouch(let chapter): try chapter.encode(to: &buffer)
        }
    }

    static func decodeAll(
        from buffer: inout ByteBuffer,
        toc: ChannelTOC
    ) throws(TransportError) -> [ChannelChapter] {
        var chapters: [ChannelChapter] = []
        chapters.reserveCapacity(toc.count)

        if toc.hasProgramChange {
            chapters.append(.programChange(try ProgramChangeChapter.decode(from: &buffer)))
        }
        if toc.hasControlChange {
            chapters.append(.controlChange(try ControlChangeChapter.decode(from: &buffer)))
        }
        if toc.hasParameterSystem {
            chapters.append(.parameterSystem(try ParameterSystemChapter.decode(from: &buffer)))
        }
        if toc.hasPitchWheel {
            chapters.append(.pitchWheel(try PitchWheelChapter.decode(from: &buffer)))
        }
        if toc.hasNote {
            chapters.append(.note(try NoteChapter.decode(from: &buffer)))
        }
        if toc.hasNoteExtras {
            chapters.append(.noteExtras(try NoteExtrasChapter.decode(from: &buffer)))
        }
        if toc.hasChannelAftertouch {
            chapters.append(.channelAftertouch(try ChannelAftertouchChapter.decode(from: &buffer)))
        }
        if toc.hasPolyAftertouch {
            chapters.append(.polyAftertouch(try PolyAftertouchChapter.decode(from: &buffer)))
        }

        return chapters
    }
}
