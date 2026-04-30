struct MIDIESPNOWHeader {
    let magic: UInt8
    let version: UInt8
    let sequence: SequenceNumber
    let timestamp: MicrosecondTime
    let streamID: StreamID

    func isControl() -> Bool {
        fatalError("Not implemented")
    }
}
