struct ChannelJournal: Journal {
    var header: ChannelJournalHeader
    var chapters: [ChannelChapter]

    var encodedLength: Int {
        header.encodedLength + chapters.reduce(0) { $0 + $1.encodedLength }
    }

    func encode(to buffer: inout ByteBuffer) throws(TransportError) {
        try header.encode(to: &buffer)
        for chapter in chapters {
            try chapter.encode(to: &buffer)
        }
    }

    static func decode(from buffer: inout ByteBuffer) throws(TransportError) -> Self {
        let header = try ChannelJournalHeader.decode(from: &buffer)

        guard let chapterBytes = try? buffer.readBytes(count: Int(header.length)) else {
            throw TransportError.truncated
        }

        var chapterBuffer = ByteBuffer(bytes: chapterBytes)
        let chapters = try ChannelChapter.decodeAll(from: &chapterBuffer, toc: header.toc)

        return Self(header: header, chapters: chapters)
    }
}
