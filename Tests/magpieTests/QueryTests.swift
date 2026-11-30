//
//  QueryTests.swift
//  magpie
//
//  Created by Taci Öztürk on 28.11.2026.
//

import Testing
@testable import magpie

struct QueryTests {

    @Test("Query single type")
    func query() {
        let world = World.create()
        _ = world.register(storeOf: Position.self)

        let e1 = world.spawn()
        let e2 = world.spawn()
        let e3 = world.spawn()

        world.queue(.addComponent(e1, Position(1, 1)))
        world.queue(.addComponent(e2, Position(2, 3)))
        world.queue(.addComponent(e3, Position(4, 5)))
        world.flush()

        var seen = [Float]()
        Query.run(world, with: Position.self) { _, p in seen.append(p.value.x) }
        #expect(seen.sorted() == [1, 2, 4])
    }

    @Test("Query once yields each holder once")
    func queryOnce() {
        let world = World.create()
        _ = world.register(storeOf: Position.self)
        _ = world.register(storeOf: Health.self)

        let e1 = world.spawn()
        let e2 = world.spawn()
        let e3 = world.spawn()
        let e4 = world.spawn()
        let e5 = world.spawn()

        world.queue(.addComponent(e1, Position(1, 1)))
        world.queue(.addComponent(e2, Health(50)))
        world.queue(.addComponent(e3, Position(2, 3)))
        world.queue(.addComponent(e4, Health(100)))
        world.queue(.addComponent(e5, Position(4, 5)))

        world.flush()

        var seen = Set<Entity>()
        Query.run(world, with: Position.self) { e, _ in seen.insert(e) }
        #expect(seen == [e1, e3, e5])
    }

    @Test("Query two terms yields intersection")
    func queryIntersection() {
        let world = World.create()
        _ = world.register(storeOf: Position.self)
        _ = world.register(storeOf: Velocity.self)

        let e1 = world.spawn()
        let e2 = world.spawn()
        let e3 = world.spawn()
        let e4 = world.spawn()

        world.queue(.addComponent(e1, Position(1, 2)))
        world.queue(.addComponent(e2, Position(2, 3)))
        world.queue(.addComponent(e3, Position(3, 4)))

        world.queue(.addComponent(e2, Velocity(2, 3)))
        world.queue(.addComponent(e3, Velocity(3, 4)))
        world.queue(.addComponent(e4, Velocity(4, 5)))

        world.flush()

        var seen = Set<Entity>()
        Query.run(world, with: Position.self, Velocity.self) { e, _, _ in seen.insert(e) }
        #expect(seen == [e2, e3])
    }

    @Test("Query without excludes")
    func queryWithout() {
        let world = World.create()
        _ = world.register(storeOf: Position.self)
        _ = world.register(storeOf: Dead.self)

        let e1 = world.spawn()
        let e2 = world.spawn()
        let e3 = world.spawn()
        let e4 = world.spawn()

        world.queue(.addComponent(e1, Position(1, 2)))
        world.queue(.addComponent(e2, Position(2, 3)))
        world.queue(.addComponent(e3, Position(3, 4)))

        world.queue(.addComponent(e2, Dead()))
        world.queue(.addComponent(e4, Dead()))

        world.flush()

        var seen = Set<Entity>()
        Query.run(world, with: Position.self, without: Dead.self) { e, _ in seen.insert(e) }
        #expect(seen == [e1, e3])
    }

    @Test("Query anyof queries at least one")
    func queryAnyof() {
        let world = World.create()
        _ = world.register(storeOf: Position.self)
        _ = world.register(storeOf: Health.self)
        _ = world.register(storeOf: Dead.self)

        let e1 = world.spawn()
        let e2 = world.spawn()
        let e3 = world.spawn()
        let e4 = world.spawn()
        let e5 = world.spawn()

        world.queue(.addComponent(e1, Position(1, 2)))
        world.queue(.addComponent(e1, Health(50)))

        world.queue(.addComponent(e2, Position(2, 3)))
        world.queue(.addComponent(e2, Dead()))

        world.queue(.addComponent(e3, Position(3,4)))

        world.queue(.addComponent(e4, Position(4,5)))
        world.queue(.addComponent(e4, Health(100)))
        world.queue(.addComponent(e4, Dead()))

        world.queue(.addComponent(e5, Health(150)))

        world.flush()

        var seen = Set<Entity>()
        Query.run(world, with: Position.self, anyOf: Health.self, Dead.self) { e, _ in seen.insert(e) }
        #expect(seen == [e1, e2, e4])
    }

    @Test("Query empty returns nothing")
    func queryEmpty() {
        let world = World.create()
        _ = world.register(storeOf: Position.self)

        let _ = world.spawn()
        let _ = world.spawn()
        let _ = world.spawn()
        let _ = world.spawn()
        let _ = world.spawn()
        let _ = world.spawn()

        world.flush()

        var seen = Set<Entity>()
        Query.run(world, with: Position.self) { e, _ in seen.insert(e) }
        #expect(seen == [])
    }

    @Test("Query with empty driver returns nothing")
    func queryEmptyDriver() {
        let world = World.create()
        _ = world.register(storeOf: Position.self)
        _ = world.register(storeOf: Velocity.self)

        let e1 = world.spawn()
        let e2 = world.spawn()
        let e3 = world.spawn()
        let _ = world.spawn()
        let _ = world.spawn()
        let _ = world.spawn()

        world.queue(.addComponent(e1, Velocity(1,1)))
        world.queue(.addComponent(e2, Velocity(1,1)))
        world.queue(.addComponent(e3, Velocity(1,1)))

        world.flush()

        var seen = Set<Entity>()
        Query.run(world, with: Position.self, Velocity.self) { e, _, _ in seen.insert(e) }
        #expect(seen == [])
    }


}
