struct ParameterSystemChapter: ByteCodable, Hashable {
    var sBit: Bool = false
    var hasPending: Bool
    var transactionInProgress: Bool
    var allParametersAreRPN: Bool
    var allParametersAreNRPN: Bool
    var allParameterNumbersMSBZero: Bool
    var pendingIsNRPN: Bool? = nil
    var pendingMSB: UInt8? = nil
    var logs: [ParameterLog]

    var encodedLength: Int {
        2 + (hasPending ? 1 : 0)
            + logs.reduce(0) { $0 + $1.encodedLength(compactHeader: usesCompactLogHeaders) }
    }

    var usesCompactLogHeaders: Bool {
        allParameterNumbersMSBZero && (allParametersAreRPN || allParametersAreNRPN)
    }

    func encode(to buffer: inout ByteBuffer) throws(TransportError) {
        let bodyLength = encodedLength
        guard bodyLength <= 0x3FF else { throw TransportError.MIDIValueOutOfRange }

        var b0: UInt8 = 0
        if sBit { b0 |= 0x80 }
        if hasPending { b0 |= 0x40 }
        if transactionInProgress { b0 |= 0x20 }
        if allParametersAreRPN { b0 |= 0x10 }
        if allParametersAreNRPN { b0 |= 0x08 }
        if allParameterNumbersMSBZero { b0 |= 0x04 }
        b0 |= UInt8((bodyLength >> 8) & 0x03)

        let b1 = UInt8(bodyLength & 0xFF)

        buffer.write(b0)
        buffer.write(b1)

        if hasPending {
            guard let pendingMSB, let pendingIsNRPN else { throw TransportError.invalidFormat }
            guard pendingMSB <= 0x7F else { throw TransportError.MIDIValueOutOfRange }
            buffer.write((pendingIsNRPN ? 0x80 : 0x00) | pendingMSB)
        }

        for log in logs {
            try log.encode(to: &buffer, compactHeader: usesCompactLogHeaders)
        }
    }

    static func decode(from buffer: inout ByteBuffer) throws(TransportError) -> Self {
        guard let b0 = try? buffer.readByte(),
            let b1 = try? buffer.readByte()
        else {
            throw TransportError.truncated
        }

        let sBit = (b0 & 0x80) != 0
        let hasPending = (b0 & 0x40) != 0
        let transactionInProgress = (b0 & 0x20) != 0
        let allRPN = (b0 & 0x10) != 0
        let allNRPN = (b0 & 0x08) != 0
        let zBit = (b0 & 0x04) != 0
        let length = (Int(b0 & 0x03) << 8) | Int(b1)

        let compactHeader = zBit && (allRPN || allNRPN)

        var pendingIsNRPN: Bool? = nil
        var pendingMSB: UInt8? = nil

        var consumed = 2
        if hasPending {
            guard let p = try? buffer.readByte() else { throw TransportError.truncated }
            pendingIsNRPN = (p & 0x80) != 0
            pendingMSB = p & 0x7F
            consumed += 1
        }

        let remaining = length - consumed
        guard remaining >= 0, let logBytes = try? buffer.readBytes(count: remaining) else {
            throw TransportError.truncated
        }

        var logBuffer = ByteBuffer(bytes: logBytes)
        var logs: [ParameterLog] = []

        while logBuffer.readableBytes > 0 {
            logs.append(
                try ParameterLog.decode(
                    from: &logBuffer, compactHeader: compactHeader, forceRPN: allRPN,
                    forceNRPN: allNRPN))
        }

        return Self(
            sBit: sBit,
            hasPending: hasPending,
            transactionInProgress: transactionInProgress,
            allParametersAreRPN: allRPN,
            allParametersAreNRPN: allNRPN,
            allParameterNumbersMSBZero: zBit,
            pendingIsNRPN: pendingIsNRPN,
            pendingMSB: pendingMSB,
            logs: logs
        )
    }
}
