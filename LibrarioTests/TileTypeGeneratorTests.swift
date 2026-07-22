//
//  TileTypeGeneratorTests.swift
//  LibrarioTests
//
//  Created by Frank Guglielmo on 8/23/24.
//

import Foundation
import XCTest
@testable import Librario

final class TileTypeGeneratorTests: XCTestCase {
    
    var generator: TileTypeGenerator!
    var performanceEvaluator: PerformanceEvaluator!

    override func setUp() {
        super.setUp()
        performanceEvaluator = PerformanceEvaluator()
        generator = TileTypeGenerator(performanceEvaluator: performanceEvaluator)
    }

    override func tearDown() {
        generator = nil
        performanceEvaluator = nil
        super.tearDown()
    }

    func testGreenTileGenerationWithHighScoreAndLongWord() {
        let tiles = generator.generateTileTypes(word: "swift", points: 600, level: 10, tilesToGenerate: 5)
        XCTAssertTrue(tiles.contains(.green), "Expected a green tile when word length >= 4 and points >= 500.")
    }

    func testNoGreenTileForShortWordAndLowScore() {
        let tiles = generator.generateTileTypes(word: "cat", points: 300, level: 10, tilesToGenerate: 5)
        XCTAssertFalse(tiles.contains(.green), "Expected no green tile for a short word with a low score.")
    }

    func testHotStreakIncreasesFireTileProbability() {
        performanceEvaluator.hotStreakCounter = performanceEvaluator.hotStreakThreshold

        _ = generator.generateTileTypes(word: "cat", points: 400, level: 60, tilesToGenerate: 5)

        XCTAssertEqual(generator.fireTileProbabilities.first ?? -1, 0.75, accuracy: 0.000_001)
    }

    func testLowLevelUsesBaseFireTileProbability() {
        _ = generator.generateTileTypes(word: "cat", points: 400, level: 10, tilesToGenerate: 5)

        XCTAssertEqual(generator.fireTileProbabilities.reduce(0, +), 1.0 / 3.0, accuracy: 0.000_001)
    }

    func testTileDistributionWithEqualChances() {
        let tiles = generator.generateTileTypes(word: "game", points: 500, level: 30, tilesToGenerate: 10)
        XCTAssertEqual(tiles.count, 10, "Expected to generate exactly 10 tiles.")
    }

    func testLowProbabilityScenarios() {
        _ = generator.generateTileTypes(word: "cat", points: 200, level: 1, tilesToGenerate: 5)

        XCTAssertTrue(generator.greenTileProbabilities.allSatisfy { $0 == 0 })
        XCTAssertEqual(generator.fireTileProbabilities.reduce(0, +), 1.0 / 30.0, accuracy: 0.000_001)
    }

    func testEdgeCaseForExactTileGeneration() {
        let tiles = generator.generateTileTypes(word: "swift", points: 600, level: 100, tilesToGenerate: 1)
        XCTAssertEqual(tiles.count, 1, "Expected exactly 1 tile to be generated.")
    }

    func testExactProbabilityDistribution() {
        let tiles = generator.generateTileTypes(word: "swift", points: 600, level: 50, tilesToGenerate: 3)
        XCTAssertEqual(tiles.count, 3, "Expected exactly 3 tiles to be generated.")
        XCTAssertEqual(generator.greenTileProbabilities.count, 3)
        XCTAssertEqual(generator.fireTileProbabilities.count, 3)
    }
}
