final class PacketQueue<Element> {
    private var storage: [Element?]
    private var head = 0
    private var tail = 0
    private(set) var count = 0

    init(capacity: Int) {
        precondition(capacity > 0, "Capacity must be greater than 0")
        self.storage = Array(repeating: nil, count: capacity)
    }

    var capacity: Int { storage.count }
    var isEmpty: Bool { count == 0 }
    var isFull: Bool { count == capacity }

    @discardableResult
    func enqueue(_ element: Element) -> Bool {
        guard !isFull else { return false }
        storage[tail] = element
        tail = (tail + 1) % capacity
        count += 1
        return true
    }

    func dequeue() -> Element? {
        guard !isEmpty else { return nil }
        let element = storage[head]
        storage[head] = nil
        head = (head + 1) % capacity
        count -= 1
        return element
    }
}
