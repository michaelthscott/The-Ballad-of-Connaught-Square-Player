//
//  LinePairTests.swift
//  ConnaughtSquareTests
//
//  Created by Michael Scott on 30/12/2023.
//

import Foundation
import Testing
@testable import ConnaughtSquare
import PerformanceUtilities

final class LinePairTests {
    var lines: [Line]!
    
    init() throws {
        lines = try decodeAsset("Lines", from: Bundle(for: Line.self))
    }
    
    deinit {
        lines = nil
    }
    
    @Test func testAvailableRhymes() throws {
        let pair = LinePair(first: lines[0], second: lines[0])
        // "beat" is one stressed syllable, so paired with itself it can't be a double, dactylic, imperfect, weak or semirhyme.
        let expected: [RhymeType] = [.single, .syllabic, .assonance, .consonance, .half, .pararhyme, .alliteration]
        #expect(pair.availableRhymes == expected)
    }
    
}
