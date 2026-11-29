//
//  SystemScheduler.swift
//  magpie
//
//  Created by Taci Öztürk on 29.11.2026.
//


public typealias SystemFn = (World, Float) -> Void

public struct System {
    let name: String
    let run: (World, Float) -> Void
    var lastRunTick: UInt64 = 0
}

public class Scheduler {
    var systems = ContiguousArray<System>()

    public func has(_ system: System) -> Bool {
        return systems.contains(where: { s in
            return system.name == s.name
        })
    }

    public func add(_ name: String, _ run: @escaping SystemFn) {
		let s = System(name: name, run: run)

        for i in systems.indices {
            if systems[i].name == s.name {
                systems[i] = s
            } else {
                systems.append(s)
            }
        }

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
        world.tick += 1
    }
}
