protocol ByteDecodable {
    static func decode(from buffer: inout ByteBuffer) throws(TransportError) -> Self
}

protocol ByteEncodable {
    var encodedLength: Int { get }
    func encode(to buffer: inout ByteBuffer) throws(TransportError)
}

typealias ByteCodable = ByteEncodable & ByteDecodable
