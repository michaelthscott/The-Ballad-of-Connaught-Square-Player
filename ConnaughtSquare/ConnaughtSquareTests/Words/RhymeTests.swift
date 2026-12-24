//
//  RhymeTests.swift
//  ConnaughtSquareTests
//
//  Created by Michael Scott on 08/10/2023.
//

import Testing
@testable import ConnaughtSquare

struct RhymeTests {
    
    /// Rhymes are ordered by their IPA, so "ɐ" (U+0250) comes before "ɑ" (U+0251).
    @Test func testComparable() {
        let rhyme1 = Rhyme(phonemes: [Phoneme(sound: .strut, stress: .primaryStress), Phoneme(sound: .n)])
        let rhyme2 = Rhyme(phonemes: [Phoneme(sound: .palm, stress: .primaryStress), Phoneme(sound: .m)])
        #expect(rhyme1 < rhyme2)
    }
    
    @Test func testDescription() {
        #expect(Rhyme(phonemes: [Phoneme(sound: .palm, stress: .primaryStress), Phoneme(sound: .n)]).description == "ˈɑː-n")
    }
    
}
