public enum AddressType {
    case wifi
    case base
}

public struct MACAddress: CustomStringConvertible, Hashable, Equatable {
    private let bytes: [UInt8]

    private init(bytes: [UInt8]) {
        self.bytes = bytes
    }

    public static func read(_ type: AddressType) -> MACAddress? {
        var mac = [UInt8](repeating: 0, count: 6)
        let ok = mac.withUnsafeMutableBufferPointer { buf in
            switch type {
            case .wifi: swift_get_wifi_sta_mac(buf.baseAddress)
            case .base: swift_get_base_mac(buf.baseAddress)
            }
        }
        guard ok else { return nil }
        return MACAddress(bytes: mac)
    }

    public var description: String {
        MACAddress.format(self.bytes)
    }

    static func format(_ mac: [UInt8]) -> String {
        let hexDigits: [UInt8] = Array("0123456789ABCDEF".utf8)
        let separator: UInt8 = 58  // ASCII ":"
        let macLength = 6
        let outputLength = 17  // "XX:XX:XX:XX:XX:XX"

        var output = [UInt8](repeating: 0, count: outputLength)
        var outputIndex = 0

        for byteIndex in 0..<macLength {
            let byte = mac[byteIndex]

            output[outputIndex] = hexDigits[Int(byte >> 4)]
            output[outputIndex + 1] = hexDigits[Int(byte & 0x0F)]

            if byteIndex < macLength - 1 {
                output[outputIndex + 2] = separator
                outputIndex += 3
            } else {
                outputIndex += 2
            }
        }

        return String(decoding: output, as: UTF8.self)
    }

    static func format(_ mac: (UInt8, UInt8, UInt8, UInt8, UInt8, UInt8)) -> String {
        let bytes = [mac.0, mac.1, mac.2, mac.3, mac.4, mac.5]
        return MACAddress.format(bytes)
    }
}
