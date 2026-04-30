struct SysExJournalChapter: ByteCodable, Hashable {
    var sBit: Bool

    // TCOUNT and COUNT code the number of logs.
    // If TCOUNT < 8 and COUNT == 0, only 1 header byte is used.
    var logs: [SysExLog]

    var encodedLength: Int {
        let tcount = min(logs.count, 0xFF)  // Spec caps this logic realistically.
        let headerLen = tcount < 8 ? 1 : 2
        return headerLen + logs.reduce(0) { $0 + $1.encodedLength }
    }

    func encode(to buffer: inout ByteBuffer) throws(TransportError) {
        let totalCount = logs.count
        guard totalCount > 0, totalCount <= 0x03FF else { throw TransportError.MIDIValueOutOfRange }

        var tcount = totalCount
        var ccount = 0
        if totalCount >= 8 {
            tcount = 0  // In the RFC, TCOUNT=0 with L=1 indicates extended count in next octet
            ccount = totalCount
        }

        var header: UInt8 = 0
        if sBit { header |= 0x80 }
        if ccount > 0 { header |= 0x40 }  // L bit (Length extension)
        header |= UInt8(tcount & 0x07)
        buffer.write(header)

        if ccount > 0 {
            buffer.write(UInt8(ccount & 0xFF))
        }

        for log in logs {
            try log.encode(to: &buffer)
        }
    }

    static func decode(from buffer: inout ByteBuffer) throws(TransportError) -> Self {
        guard let header = try? buffer.readByte() else { throw TransportError.truncated }

        let sBit = (header & 0x80) != 0
        let lBit = (header & 0x40) != 0
        let tcount = Int(header & 0x07)

        let totalCount: Int
        if lBit {
            guard let ccountByte = try? buffer.readByte() else { throw TransportError.truncated }
            totalCount = Int(ccountByte) == 0 ? 256 : Int(ccountByte)
        } else {
            totalCount = tcount == 0 ? 8 : tcount  // Special case for TCOUNT=0 without L bit
        }

        var logs: [SysExLog] = []
        logs.reserveCapacity(totalCount)
        for _ in 0..<totalCount {
            logs.append(try SysExLog.decode(from: &buffer))
        }

        return Self(sBit: sBit, logs: logs)
    }
}

// Support struct for SysEx Logs
struct SysExLog: ByteCodable, Hashable {
    var length: UInt8
    var data: [UInt8]

    var encodedLength: Int {
        return 1 + data.count
    }

    func encode(to buffer: inout ByteBuffer) throws(TransportError) {
        guard data.count <= 255 else { throw TransportError.MIDIValueOutOfRange }
        buffer.write(UInt8(data.count))
        for byte in data {
            buffer.write(byte)
        }
    }

    static func decode(from buffer: inout ByteBuffer) throws(TransportError) -> Self {
        guard let length = try? buffer.readByte() else { throw TransportError.truncated }

        var data: [UInt8] = []
        data.reserveCapacity(Int(length))
        for _ in 0..<Int(length) {
            guard let byte = try? buffer.readByte() else { throw TransportError.truncated }
            data.append(byte)
        }

        return Self(length: length, data: data)
    }
}
