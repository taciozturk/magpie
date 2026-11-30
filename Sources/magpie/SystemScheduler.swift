//
//  SystemScheduler.swift
//  magpie
//
//  Created by Taci Öztürk on 29.11.2026.
//

public protocol SystemName: Hashable, Sendable {
    var label: String { get }
}

extension SystemName {
    public var label: String {
        String(describing: self)
    }
}

public typealias SystemFn = (World, Float) -> Void

package struct System {
    package let id: AnyHashable
    package let name: String
    package let run: (World, Float) -> Void
    package var lastRunTick: UInt64 = 0
}

public final class Scheduler {
    private(set) var systems = ContiguousArray<System>()

    public init() {}

    public func has<N: SystemName>(_ name: N) -> Bool {
        let id = AnyHashable(name)
        return systems.contains { $0.id == id }
    }

    public func add<N: SystemName>(_ name: N, _ run: @escaping SystemFn) {
        let id = AnyHashable(name)
        precondition(!systems.contains { $0.id == id }, "system added twice: \(name.label)")
        systems.append(System(id: id, name: name.label, run: run))
    }

    public func run(_ world: World, _ dt: Float) {
        for i in systems.indices {
            let system = systems[i]
            world.lastRun = system.lastRunTick
            system.run(world, dt)
            world.flush()
            systems[i].lastRunTick = world.clock.now
            world.clock.now += 1
        }

        world.lastRun = 0
        world.events.clear()
        world.tick += 1
    }
}
