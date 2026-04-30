struct SequenceNumber: ModuloProtocolValue {
    let rawValue: UInt16

    init(rawValue: UInt16) {
        self.rawValue = rawValue
    }

    func next() -> Self {
        advanced(by: 1)
    }

    func isNext(after previous: Self) -> Bool {
        previous.next() == self
    }
}
