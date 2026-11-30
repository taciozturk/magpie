//
//  TestUtils.swift
//  magpie
//
//  Created by Taci Öztürk on 28.11.2026.
//

import Testing
@testable import magpie
@testable import magpieMath

struct Position: Component, Equatable, Hashable {
    var value: Vec2

    init(_ x: Float, _ y: Float) {
        self.value = Vec2(x,y)
    }
}

struct Velocity: Component, Equatable, Hashable {
    var value: Vec2

    init(_ x: Float, _ y: Float) {
        self.value = Vec2(x, y)
    }
}

struct Health: Component, Equatable, Hashable {
    var value: Int

    init(_ value: Int) {
        self.value = value
    }
}

// empty marker component
struct Dead: Component, Equatable, Hashable {}
