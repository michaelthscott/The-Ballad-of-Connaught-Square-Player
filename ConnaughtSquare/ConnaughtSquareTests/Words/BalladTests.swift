//
//  BalladTests.swift
//  ConnaughtSquareTests
//
//  Created by Michael Scott on 08/10/2023.
//

import Foundation
import Testing
@testable import ConnaughtSquare
import PerformanceUtilities

final class BalladTests {
    var ballad: Ballad!
    
    init() throws {
		let lines: [Line] = try decodeAsset("LinesTest", from: Bundle(for: Self.self))
		ballad = Ballad(lines: lines, tags: LinguisticTagOrder(lines: lines))
     }

    deinit {
        ballad = nil
    }
    
    @Test func testInit() {
        #expect(ballad.lines.count == 10)
    }
        
    @Test func testParts() {
        #expect(ballad.cantos.count > 0)
    }

    /// Every part is in a canto, even when the ballad's tag order doesn't hold the tag a stanza starts with.
    @Test(.enabled(if: LinguisticTagger().isTagSchemeAvailable)) func testCantosHoldEveryStanza() throws {
        func line(_ string: String) throws -> Line {
            try Line(parts: [Part(string: string)])
        }
        // Lines without tags count as other words.
        let lines = [try line("Run home now."), try line("The cat sat."), try line("Go on."), try line("A dog ran."), try line("...")]
        #expect(lines.last?.tags.isEmpty == true)
        for tags in [LinguisticTagOrder(tags: []), LinguisticTagOrder(tags: [.determiner(weight: 1)])] {
            let ballad = Ballad(lines: lines, tags: tags)
            #expect(ballad.cantos.flatMap { $0.stanzas }.count == 2)
            #expect(ballad.parts.count == lines.count)
            // The cantos are numbered in turn, including those for tags missing from the order.
            #expect(ballad.cantos.map { $0.title } == ballad.cantos.indices.map { "Canto \(romanNumeral(for: $0 + 1))" })
        }
    }
        
    /// The lines are placed ABAB: the second line avoids the first's rhyme, and the third and fourth take the first's and second's rhymes.
    /// Lines that don't rhyme count as avoiding any rhyme.
    @Test func testLinesSortedByRhyme() throws {
        func line(_ string: String, _ lastWord: String?) throws -> Line {
            let pronunciation = try lastWord.map { try #require(Pronunciation(notation: $0)) }
            return Line(parts: [Part(string: string)], tags: [.noun], lastWordPronunciation: pronunciation)
        }
        // Set the lines after creating the ballad, so that they aren't sorted by tag first.
        let ballad = Ballad(lines: [])
        ballad.lines = [
            try line("cat", "k ˈæ t"),
            try line("hat", "h ˈæ t"),
            try line("mat", "m ˈæ t"),
            try line("dog", "d ˈɒ ɡ"),
            try line("log", "l ˈɒ ɡ"),
            try line("hmm", nil)
        ]
        #expect(ballad.linesSortedByRhyme().map(\.string) == ["cat", "dog", "hat", "log", "mat", "hmm"])
        ballad.lines = []
        #expect(ballad.linesSortedByRhyme().isEmpty)
    }

    @Test func testIsRecited() {
        #expect(ballad.isRecited == false)
		ballad.isRecited = true
        #expect(ballad.isRecited)
		ballad.isRecited = false
        #expect(ballad.isRecited == false)
	}
	
    @Test func testRecitedCantos() {
        #expect(ballad.cantos.count != ballad.recitedCantos.count)
		ballad.isRecited = true
        #expect(ballad.cantos.count == ballad.recitedCantos.count)
		ballad.isRecited = false
        #expect(ballad.cantos.count != ballad.recitedCantos.count)
	}
}
