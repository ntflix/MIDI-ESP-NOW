class PeerRegistry {
    private let peers: [PeerRecord]

    init() {
        self.peers = []
    }

    public func upsert(_ peer: PeerRecord) {
        fatalError("Not implemented")
    }

    public func lookup(_ peerID: PeerID) -> PeerRecord? {
        fatalError("Not implemented")
        return nil
    }

    public func allPeers() -> [PeerRecord] {
        fatalError("Not implemented")
        return []
    }
}
