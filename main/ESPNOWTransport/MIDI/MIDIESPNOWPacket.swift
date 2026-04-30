struct MIDIESPNOWPacket {
    let header: MIDIESPNOWHeader
    let commandSection: MIDICommandSection
    let journalSection: JournalSection?
}
