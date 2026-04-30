enum TransportError: Error {
    case truncated
    case invalidFormat
    case MIDIValueOutOfRange
    case endOfByteBuffer
}
