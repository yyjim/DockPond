import os

struct LogRecord: Identifiable, Sendable {
    let id: Int
    let entry: LogEntry
}

/// Keeps the latest entries in memory for the log dock.
final class LogHistory: Sendable {
    static let shared = LogHistory()

    private struct State {
        var records: [LogRecord] = []
        var nextID = 0
        var observers: [Int: AsyncStream<Void>.Continuation] = [:]
        var nextObserverID = 0
    }

    private let state = OSAllocatedUnfairLock(initialState: State())

    /// Oldest first.
    var records: [LogRecord] {
        state.withLock { $0.records }
    }

    func append(_ entry: LogEntry, limit: Int) {
        let observers = state.withLock { state in
            state.records.append(LogRecord(id: state.nextID, entry: entry))
            state.nextID += 1
            state.records.removeFirst(max(0, state.records.count - limit))
            return Array(state.observers.values)
        }
        observers.forEach { $0.yield() }
    }

    func clear() {
        trim(to: 0)
    }

    /// Keeps only the latest entries, up to `limit`.
    func trim(to limit: Int) {
        let observers = state.withLock { state in
            state.records.removeFirst(max(0, state.records.count - max(0, limit)))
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
