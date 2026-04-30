class ESPNOWTransport {
    private let peerTable: PeerRegistry
    private let txQueue: TransportEventQueue
    private let rxQueue: TransportEventQueue

    init() {
        fatalError("Not implemented")
    }

    public func send(frame: MIDIESPNOWPacket, to: PeerID) {
        fatalError("Not implemented")
    }

    public func broadcast(frame: MIDIESPNOWPacket) {
        fatalError("Not implemented")
    }

    public func pollReceive() -> MIDIESPNOWPacket? {
        fatalError("Not implemented")
        return nil
    }

    public func onSendResult(sequenceNumber: SequenceNumber, peer: PeerID, ok: Bool) {
        fatalError("Not implemented")
    }
}
