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
    package var current = ContiguousArray<T>()
    package var previous = ContiguousArray<T>()



    package func emit(_ event: T) {
        current.append(event)
    }

    // double buffering causes events to be read after 1 frame pass.
    // this means events cannot be read by other events in the same world tick.
    package func read() -> ContiguousArray<T> {
        return previous
    }

    package func reset() {
        previous.removeAll(keepingCapacity: true)
        swap(&previous, &current)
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
