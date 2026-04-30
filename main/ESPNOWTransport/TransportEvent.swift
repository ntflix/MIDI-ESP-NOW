enum TransportEvent {
    case received(peer: PeerID, bytes: ByteBuffer)
    case sendResult(peer: PeerID, sequence: SequenceNumber, success: Bool)
}
