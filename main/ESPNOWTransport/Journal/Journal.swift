protocol Journal: ByteCodable, Hashable {
    associatedtype Chapter: Hashable
    associatedtype Header: Hashable

    var header: Header { get set }
    var chapters: [Chapter] { get set }

    func encode(to buffer: inout ByteBuffer) throws(TransportError)
}
