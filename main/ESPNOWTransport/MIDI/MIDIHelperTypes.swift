struct MIDIChannel: RawRepresentable, Hashable { let rawValue: UInt8 }
struct NoteNumber: RawRepresentable, Hashable { let rawValue: UInt8 }
struct Velocity: RawRepresentable, Hashable { let rawValue: UInt8 }
struct ControllerNumber: RawRepresentable, Hashable { let rawValue: UInt8 }
struct PressureValue: RawRepresentable, Hashable { let rawValue: UInt8 }
struct ProgramNumber: RawRepresentable, Hashable { let rawValue: UInt8 }
