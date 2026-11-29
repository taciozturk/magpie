//
//  EventBus.swift
//  magpie
//
//  Created by Taci Öztürk on 29.11.2026.
//

public protocol Event {}

package protocol AnyEventQueue: AnyObject {
    func reset()
}

package final class EventQueue<T: Event>: AnyEventQueue {
    package var items = ContiguousArray<T>()
    package var wasRead = false

    package func emit(_ event: T) {
        precondition(!wasRead, "event emitted after a system read this type on this tick, fix the system order!!!")
        items.append(event)
    }

    package func read() -> ContiguousArray<T> {
        wasRead = true
        return items
    }

    package func reset() {
        items.removeAll(keepingCapacity: true)
        wasRead = false
    }

}

public final class EventBus {
    private var queues: [ObjectIdentifier: any AnyEventQueue] = [:]

    package init() {}

    public func register<T: Event>(_ type: T.Type) {
        let key = ObjectIdentifier(T.self)
        precondition(queues[key] == nil, "event registered twice")
        queues[key] = EventQueue<T>()
    }

    public func emit<T: Event>(_ event: T) {
        eventQueue(of: T.self).emit(event)
    }

    public func read<T: Event>(_ type: T.Type) -> ContiguousArray<T> {
        eventQueue(of: T.self).read()
    }

    package func clear() {
        for q in queues.values {
            q.reset()
        }
    }

    private func eventQueue<T: Event>(of type: T.Type) -> EventQueue<T> {
        guard let q = queues[ObjectIdentifier(T.self)] else {
            preconditionFailure("event type not registered")
        }
        return unsafeDowncast(q, to: EventQueue<T>.self)
    }
}
