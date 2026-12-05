import os

struct LogRecord: Identifiable, Sendable {
    let id: Int
    let entry: LogEntry
}

/// Keeps the latest entries in memory for the log dock.
final class LogHistory: Sendable {
    static let shared = LogHistory(limit: LogConfiguration().historyLimit)

    private struct State {
        var limit: Int
        var records: [LogRecord] = []
        var nextID = 0
        var observers: [Int: AsyncStream<Void>.Continuation] = [:]
        var nextObserverID = 0

        mutating func removeOldRecords() {
            records.removeFirst(max(0, records.count - limit))
        }
    }

    private let state: OSAllocatedUnfairLock<State>

    init(limit: Int) {
        state = OSAllocatedUnfairLock(initialState: State(limit: max(0, limit)))
    }

    /// Oldest first.
    var records: [LogRecord] {
        state.withLock { $0.records }
    }

    func append(_ entry: LogEntry) {
        let observers = state.withLock { state in
            state.records.append(LogRecord(id: state.nextID, entry: entry))
            state.nextID += 1
            state.removeOldRecords()
            return Array(state.observers.values)
        }
        observers.forEach { $0.yield() }
    }

    func clear() {
        let observers = state.withLock { state in
            state.records.removeAll()
            return Array(state.observers.values)
        }
        observers.forEach { $0.yield() }
    }

    func setLimit(_ limit: Int) {
        let observers = state.withLock { state in
            state.limit = max(0, limit)
            state.removeOldRecords()
            return Array(state.observers.values)
        }
        observers.forEach { $0.yield() }
    }

    /// Sends one value at the start, and one after changes. Changes that occur while the observer is busy give one value.
    func changes() -> AsyncStream<Void> {
        let (stream, continuation) = AsyncStream.makeStream(of: Void.self, bufferingPolicy: .bufferingNewest(1))
        let id = state.withLock { state in
            let id = state.nextObserverID
            state.nextObserverID += 1
            state.observers[id] = continuation
            return id
        }
        continuation.onTermination = { [weak self] _ in
            self?.state.withLock { _ = $0.observers.removeValue(forKey: id) }
        }
        continuation.yield()
        return stream
    }
}
