//
//  BalladMusicTests.swift
//  ConnaughtSquareTests
//
//  Created by Michael Scott on 10/12/2026.
//

import Testing
@testable import ConnaughtSquare
import PerformanceMusic

struct BalladMusicTests {

    /// The patterns are three wide, as the tunes' patterns always were, and every way of combining
    /// the tunes made some, so the ballad's music can use them all.
    @Test func testPatterns() {
        let patterns = NoteSelection.ballad.patterns
        #expect(patterns.vectorWidth == 3)
        #expect(Set(patterns.durations.keys) == Set(Composer.SetOperation.allCases))
        #expect(Set(patterns.intervals.keys) == Set(Composer.SetOperation.allCases))
    }

    /// The melodies stay within the tunes' range, from D2 to E3, as they did when they were composed
    /// from the tunes themselves.
    @Test func testPitchesAreTheTunesRange() {
        let patterns = NoteSelection.ballad.patterns
        #expect(patterns.lowestPitch == .d2)
        #expect(patterns.highestPitch == .e3)
    }

    /// The ballad's music combines the tunes in every way, at the standard tempo.
    @Test func testSelection() {
        #expect(NoteSelection.ballad.operations == Composer.SetOperation.allCases)
        #expect(NoteSelection.ballad.tempo == NoteDuration.standardTempo)
    }
}
