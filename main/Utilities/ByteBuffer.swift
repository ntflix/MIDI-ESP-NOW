struct ByteBuffer {
    private var storage: [UInt8]
    private(set) var readerIndex: Int = 0

    init() {
        self.storage = []
    }

    init(bytes: [UInt8]) {
        self.storage = bytes
    }

    var readableBytes: Int {
        return self.storage.count - self.readerIndex
    }

    var bytes: [UInt8] {
        return self.storage
    }

    mutating func write(_ byte: UInt8) {
        self.storage.append(byte)
    }

    mutating func write<S: Sequence>(_ bytes: S) where S.Element == UInt8 {
        self.storage.append(contentsOf: bytes)
    }

    mutating func write(_ value: UInt16) {
        self.storage.append(UInt8((value >> 8) & 0xFF))
        self.storage.append(UInt8(value & 0xFF))
    }

    mutating func write(_ value: UInt32) {
        self.storage.append(UInt8((value >> 24) & 0xFF))
        self.storage.append(UInt8((value >> 16) & 0xFF))
        self.storage.append(UInt8((value >> 8) & 0xFF))
        self.storage.append(UInt8(value & 0xFF))
    }

    mutating func readByte() throws(TransportError) -> UInt8 {
        guard readerIndex < storage.count else {
            throw TransportError.endOfByteBuffer
        }
        let byte = storage[readerIndex]
        readerIndex += 1
        return byte
    }

    mutating func readUInt16BE() throws(TransportError) -> UInt16 {
        guard let byte0 = try? readByte(),
            let byte1 = try? readByte()
        else {
            throw TransportError.endOfByteBuffer
        }
        return (UInt16(byte0) << 8) | UInt16(byte1)
    }

    mutating func readUInt32BE() throws(TransportError) -> UInt32 {
        guard let byte0 = try? readByte(),
            let byte1 = try? readByte(),
            let byte2 = try? readByte(),
            let byte3 = try? readByte()
        else {
            throw TransportError.endOfByteBuffer
        }
        return (UInt32(byte0) << 24) | (UInt32(byte1) << 16) | (UInt32(byte2) << 8) | UInt32(byte3)
    }

    mutating func readBytes(count: Int) throws(TransportError) -> [UInt8] {
        guard count >= 0, readableBytes >= count else {
            throw TransportError.endOfByteBuffer
        }
        let slice = storage[readerIndex..<(readerIndex + count)]
        readerIndex += count
        return Array(slice)
    }
}
