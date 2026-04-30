protocol JournalHeaderProtocol: ByteCodable, Hashable {
    var singlePacketLossOptimization: Bool { get }
}
