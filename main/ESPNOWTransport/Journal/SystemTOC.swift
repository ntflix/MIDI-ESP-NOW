struct SystemTOC: Hashable {
    var hasSystemReset: Bool  // D bit
    var hasActiveSense: Bool  // V bit
    var hasSequencerState: Bool  // Q bit
    var hasMidiTimeCode: Bool  // F bit
    var hasSystemExclusive: Bool  // X bit

    init(
        hasSystemReset: Bool = false,
        hasActiveSense: Bool = false,
        hasSequencerState: Bool = false,
        hasMidiTimeCode: Bool = false,
        hasSystemExclusive: Bool = false
    ) {
        self.hasSystemReset = hasSystemReset
        self.hasActiveSense = hasActiveSense
        self.hasSequencerState = hasSequencerState
        self.hasMidiTimeCode = hasMidiTimeCode
        self.hasSystemExclusive = hasSystemExclusive
    }

    var isEmpty: Bool {
        !(hasSystemReset || hasActiveSense || hasSequencerState || hasMidiTimeCode
            || hasSystemExclusive)
    }

    var count: Int {
        (hasSystemReset ? 1 : 0) + (hasActiveSense ? 1 : 0) + (hasSequencerState ? 1 : 0)
            + (hasMidiTimeCode ? 1 : 0) + (hasSystemExclusive ? 1 : 0)
    }
}
