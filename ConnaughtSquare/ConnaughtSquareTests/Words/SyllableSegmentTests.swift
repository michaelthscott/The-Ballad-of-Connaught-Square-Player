//
//  SyllableSegmentTests.swift
//  ConnaughtSquareTests
//
//  Created by Michael Scott on 22/09/2026.
//

import Testing
@testable import ConnaughtSquare

/// Covers the three segments a syllable is built from: the onset, the nucleus and the coda.
struct SyllableSegmentTests {

    @Test func testOnset() {
        let onset = Onset(phonemes: [Phoneme(sound: .s), Phoneme(sound: .t)])
        #expect(onset.phonemesCount == 2)
        #expect(onset.description == "O[s, t]")
    }

    @Test func testEmptyOnset() {
        let onset = Onset(phonemes: [])
        #expect(onset.phonemesCount == 0)
        #expect(onset.description == "O[]")
    }

    @Test func testNucleus() {
        let nucleus = Nucleus(phoneme: Phoneme(sound: .trap, stress: .primaryStress))
        #expect(nucleus.phonemesCount == 1)
        #expect(nucleus.description == "N[ˈæ]")
    }

    @Test func testCoda() {
        let coda = Coda(phonemes: [Phoneme(sound: .n), Phoneme(sound: .t)])
        #expect(coda.phonemesCount == 2)
        #expect(coda.description == "C[n, t]")
    }

    @Test func testEmptyCoda() {
        let coda = Coda(phonemes: [])
        #expect(coda.phonemesCount == 0)
        #expect(coda.description == "C[]")
    }

    /// The segments combine into the syllable's own description without the segment markers.
    @Test func testSegmentsFormASyllable() {
        let syllable = Syllable(onset: Onset(phonemes: [Phoneme(sound: .m)]),
                                nucleus: Nucleus(phoneme: Phoneme(sound: .trap, stress: .primaryStress)),
                                coda: Coda(phonemes: [Phoneme(sound: .n)]))
        #expect(syllable.description == "m-ˈæ-n")
        #expect(syllable.ipa == "mæn")
    }
}
