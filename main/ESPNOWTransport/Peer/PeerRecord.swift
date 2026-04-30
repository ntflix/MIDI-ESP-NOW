struct PeerRecord {
    let id: PeerID
    let role: StreamRole
    let capabilities: PeerCapabilities
    let lastSeen: MicrosecondTime
    let linkState: LinkState
}
