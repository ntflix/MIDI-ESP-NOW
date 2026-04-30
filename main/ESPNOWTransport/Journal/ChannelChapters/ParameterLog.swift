struct ParameterLog: Hashable {
    var sBit: Bool = false
    var isNRPN: Bool
    var parameterLSB: UInt8
    var parameterMSB: UInt8

    var usesValueTool: Bool
    var usesCountTool: Bool

    var entryMSB: EntryField? = nil
    var entryLSB: EntryField? = nil
    var aButton: SignedButtonField? = nil
    var cButton: SignedButtonField? = nil
    var count: CountField? = nil

    func encodedLength(compactHeader: Bool) -> Int {
        let headerBytes = compactHeader ? 2 : 3
        return headerBytes
            + (entryMSB != nil ? 1 : 0)
            + (entryLSB != nil ? 1 : 0)
            + (aButton != nil ? 2 : 0)
            + (cButton != nil ? 2 : 0)
            + (count != nil ? 1 : 0)
    }

    func encode(to buffer: inout ByteBuffer, compactHeader: Bool) throws(TransportError) {
        guard parameterLSB <= 0x7F, parameterMSB <= 0x7F else {
            throw TransportError.MIDIValueOutOfRange
        }

        let j = entryMSB != nil
        let k = entryLSB != nil
        let l = aButton != nil
        let m = cButton != nil
        let n = count != nil

        let first =
            (sBit ? 0x80 : 0) | (parameterLSB & 0x7F)

        if compactHeader {
            var second: UInt8 = 0
            if j { second |= 0x80 }
            if k { second |= 0x40 }
            if l { second |= 0x20 }
            if m { second |= 0x10 }
            if n { second |= 0x08 }
            if usesCountTool { second |= 0x04 }
            if usesValueTool { second |= 0x02 }
            buffer.write(first)
            buffer.write(second)
        } else {
            let second = (isNRPN ? 0x80 : 0) | (parameterMSB & 0x7F)
            var third: UInt8 = 0
            if j { third |= 0x80 }
            if k { third |= 0x40 }
            if l { third |= 0x20 }
            if m { third |= 0x10 }
            if n { third |= 0x08 }
            if usesCountTool { third |= 0x04 }
            if usesValueTool { third |= 0x02 }
            buffer.write(first)
            buffer.write(second)
            buffer.write(third)
        }

        if let entryMSB { try entryMSB.encode(to: &buffer) }
        if let entryLSB { try entryLSB.encode(to: &buffer) }
        if let aButton { try aButton.encodeAButton(to: &buffer) }
        if let cButton { try cButton.encodeCButton(to: &buffer) }
        if let count { try count.encode(to: &buffer) }
    }

    static func decode(
        from buffer: inout ByteBuffer,
        compactHeader: Bool,
        forceRPN: Bool,
        forceNRPN: Bool
    ) throws(TransportError) -> Self {
        guard let first = try? buffer.readByte() else { throw TransportError.truncated }

        let sBit = (first & 0x80) != 0
        let parameterLSB = first & 0x7F

        let isNRPN: Bool
        let parameterMSB: UInt8
        let tocByte: UInt8

        if compactHeader {
            guard let second = try? buffer.readByte() else { throw TransportError.truncated }
            tocByte = second
            parameterMSB = 0
            isNRPN = forceNRPN && !forceRPN
        } else {
            guard let second = try? buffer.readByte(),
                let third = try? buffer.readByte()
            else {
                throw TransportError.truncated
            }
            isNRPN = (second & 0x80) != 0
            parameterMSB = second & 0x7F
            tocByte = third
        }

        let j = (tocByte & 0x80) != 0
        let k = (tocByte & 0x40) != 0
        let l = (tocByte & 0x20) != 0
        let m = (tocByte & 0x10) != 0
        let n = (tocByte & 0x08) != 0
        let usesCountTool = (tocByte & 0x04) != 0
        let usesValueTool = (tocByte & 0x02) != 0

        return Self(
            sBit: sBit,
            isNRPN: isNRPN,
            parameterLSB: parameterLSB,
            parameterMSB: parameterMSB,
            usesValueTool: usesValueTool,
            usesCountTool: usesCountTool,
            entryMSB: j ? try EntryField.decode(from: &buffer) : nil,
            entryLSB: k ? try EntryField.decode(from: &buffer) : nil,
            aButton: l ? try SignedButtonField.decodeAButton(from: &buffer) : nil,
            cButton: m ? try SignedButtonField.decodeCButton(from: &buffer) : nil,
            count: n ? try CountField.decode(from: &buffer) : nil
        )
    }
}

struct EntryField: Hashable {
    var precededResetAllControllers: Bool
    var value: UInt8

    func encode(to buffer: inout ByteBuffer) throws(TransportError) {
        guard value <= 0x7F else { throw TransportError.MIDIValueOutOfRange }
        buffer.write((precededResetAllControllers ? 0x80 : 0x00) | value)
    }

    static func decode(from buffer: inout ByteBuffer) throws(TransportError) -> Self {
        guard let b = try? buffer.readByte() else { throw TransportError.truncated }
        return Self(
            precededResetAllControllers: (b & 0x80) != 0,
            value: b & 0x7F
        )
    }
}

struct SignedButtonField: Hashable {
    var negative: Bool
    var precededResetAllControllers: Bool
    var magnitude: UInt16

    func encodeAButton(to buffer: inout ByteBuffer) throws(TransportError) {
        guard magnitude <= 0x3FFF else { throw TransportError.MIDIValueOutOfRange }
        let high = UInt8((magnitude >> 8) & 0x3F)
        let low = UInt8(magnitude & 0xFF)
        buffer.write(
            (negative ? 0x80 : 0x00) | (precededResetAllControllers ? 0x40 : 0x00) | high)
        buffer.write(low)
    }

    func encodeCButton(to buffer: inout ByteBuffer) throws(TransportError) {
        guard magnitude <= 0x3FFF else { throw TransportError.MIDIValueOutOfRange }
        let high = UInt8((magnitude >> 8) & 0x3F)
        let low = UInt8(magnitude & 0xFF)
        buffer.write((negative ? 0x80 : 0x00) | high)
        buffer.write(low)
    }

    static func decodeAButton(from buffer: inout ByteBuffer) throws(TransportError) -> Self {
        guard let b0 = try? buffer.readByte(), let b1 = try? buffer.readByte() else {
            throw TransportError.truncated
        }
        let negative = (b0 & 0x80) != 0
        let precededReset = (b0 & 0x40) != 0
        let magnitude = (UInt16(b0 & 0x3F) << 8) | UInt16(b1)
        return Self(
            negative: negative, precededResetAllControllers: precededReset, magnitude: magnitude)
    }

    static func decodeCButton(from buffer: inout ByteBuffer) throws(TransportError) -> Self {
        guard let b0 = try? buffer.readByte(), let b1 = try? buffer.readByte() else {
            throw TransportError.truncated
        }
        let negative = (b0 & 0x80) != 0
        let magnitude = (UInt16(b0 & 0x3F) << 8) | UInt16(b1)
        return Self(negative: negative, precededResetAllControllers: false, magnitude: magnitude)
    }
}

struct CountField: Hashable {
    var precededResetAllControllers: Bool
    var count: UInt8

    func encode(to buffer: inout ByteBuffer) throws(TransportError) {
        guard count <= 0x7F else { throw TransportError.MIDIValueOutOfRange }
        buffer.write((precededResetAllControllers ? 0x80 : 0x00) | count)
    }

    static func decode(from buffer: inout ByteBuffer) throws(TransportError) -> Self {
        guard let b = try? buffer.readByte() else { throw TransportError.truncated }
        return Self(
            precededResetAllControllers: (b & 0x80) != 0,
            count: b & 0x7F
        )
    }
}
