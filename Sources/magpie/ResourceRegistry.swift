//
//  ResourceRegistry.swift
//  magpie
//
//  Created by Taci Öztürk on 1.12.2026.
//

public protocol Resource {}

public class ResourceBox<T: Resource> {
    public var value: T

    public init(_ value: T) {
        self.value = value
    }
}

public final class ResourceRegistry {
    public var registry: [ObjectIdentifier:AnyObject] = [:]

    @discardableResult
    public func insert<T: Resource>(_ value: T) -> ResourceBox<T> {
        let key = ObjectIdentifier(T.self)
        precondition(registry[key] == nil, "resource inserted twice: \(T.self)")
        let box = ResourceBox(value)
        registry[key] = box
        return box
    }

    public func get<T: Resource>(of type: T.Type) -> ResourceBox<T> {
        guard let box = registry[ObjectIdentifier(T.self)] else {
            preconditionFailure("resource not inserted: \(T.self)")
        }
        return unsafeDowncast(box, to: ResourceBox<T>.self)
    }

    public func has<T: Resource>(_ type: T.Type) -> Bool {
        registry[ObjectIdentifier(T.self)] != nil
    }

    public func remove<T: Resource>(_ type: T.Type) {
        registry[ObjectIdentifier(T.self)] = nil
    }
}
