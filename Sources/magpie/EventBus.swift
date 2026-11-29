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

public final class EventQueue<T: Event>: AnyEventQueue {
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
