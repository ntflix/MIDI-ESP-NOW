struct ProgramChangeChapter: ByteCodable, Hashable {
    var currentProgram: UInt8
    var hasBankSelect: Bool = false
    var bankMSB: UInt8 = 0
    var resetOccurredBetweenBankAndProgram: Bool = false
    var bankLSB: UInt8 = 0

    var encodedLength: Int { 3 }

    func encode(to buffer: inout ByteBuffer) throws(TransportError) {
        guard currentProgram <= 0x7F,
            bankMSB <= 0x7F,
            bankLSB <= 0x7F
        else {
            throw TransportError.MIDIValueOutOfRange
        }

        let b0 = currentProgram & 0x7F
        let b1 = (hasBankSelect ? 0x80 : 0x00) | (bankMSB & 0x7F)
        let b2 = (resetOccurredBetweenBankAndProgram ? 0x80 : 0x00) | (bankLSB & 0x7F)

        buffer.write(b0)
        buffer.write(b1)
        buffer.write(b2)
    }

    static func decode(from buffer: inout ByteBuffer) throws(TransportError) -> Self {
        guard let b0 = try? buffer.readByte(),
            let b1 = try? buffer.readByte(),
            let b2 = try? buffer.readByte()
        else {
            throw TransportError.truncated
        }

        return Self(
            currentProgram: b0 & 0x7F,
            hasBankSelect: (b1 & 0x80) != 0,
            bankMSB: b1 & 0x7F,
            resetOccurredBetweenBankAndProgram: (b2 & 0x80) != 0,
            bankLSB: b2 & 0x7F
        )
    }
}
