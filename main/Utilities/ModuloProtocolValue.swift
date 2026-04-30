protocol ModuloProtocolValue: RawRepresentable, Hashable
where RawValue: FixedWidthInteger & UnsignedInteger {
    init(rawValue: RawValue)
}

extension ModuloProtocolValue {
    func advanced(by delta: RawValue) -> Self {
        Self(rawValue: rawValue &+ delta)
    }

    func distance(to other: Self) -> RawValue {
        other.rawValue &- rawValue
    }
}
