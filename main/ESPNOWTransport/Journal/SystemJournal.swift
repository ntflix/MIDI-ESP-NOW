struct SystemJournal: Journal {
    var header: SystemJournalHeader
    var chapters: [SystemChapter]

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
        let header = try SystemJournalHeader.decode(from: &buffer)

        let payloadCount = Int(header.length) - header.encodedLength
        guard payloadCount >= 0,
            let chapterBytes = try? buffer.readBytes(count: payloadCount)
        else {
            throw TransportError.truncated
        }

        var chapterBuffer = ByteBuffer(bytes: chapterBytes)
        let chapters = try SystemChapter.decodeAll(from: &chapterBuffer, header: header)

        guard chapterBuffer.readableBytes == 0 else {
            throw TransportError.invalidFormat
        }

        return Self(header: header, chapters: chapters)
    }
}
