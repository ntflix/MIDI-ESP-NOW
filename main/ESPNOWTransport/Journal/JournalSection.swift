struct JournalSection {
    let header: JournalSectionHeader
    let systemJournal: SystemJournal?
    let channelJournals: [ChannelJournal]
}
