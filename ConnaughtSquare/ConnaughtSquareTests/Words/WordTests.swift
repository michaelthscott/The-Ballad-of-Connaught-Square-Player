//
//  WordTests.swift
//  ConnaughtSquareTests
//
//  Created by Michael Scott on 08/10/2023.
//

import Testing
@testable import ConnaughtSquare

/// The pronunciations are Britfone's.
struct WordTests {
    /// The word with its pronunciation written in IPA notation.
    func word(_ string: String, _ notation: String) throws -> Word {
        Word(string: string, pronunciation: try #require(Pronunciation(notation: notation)))
    }

    func agreements() throws -> Word {
        try word("agreements", "ə ɡ ɹ ˈiː m ə n t s")
    }

    func bell() throws -> Word {
        try word("bell", "b ˈɛ l")
    }

    func tell() throws -> Word {
        try word("tell", "t ˈɛ l")
    }

    @Test func testSyllables() throws {
        // [ə, ɡɹ-ˈiː, m-ə-nts]
        #expect(try agreements().syllables.count == 3)
    }

    @Test func testRhyme() throws {
        // The final syllable's vowel and the consonants after it.
        #expect(try agreements().rhyme?.description == "ə-n-t-s")
    }

    @Test func testEquatable() throws {
        #expect(try bell() == bell())
        #expect(try word("BELL", "b ˈɛ l") == bell())
        #expect(try bell() != tell())
    }

    @Test func testFinalStressedSyllable() throws {
        #expect(try bell().finalStressedSyllable?.description == "b-ˈɛ-l")
        #expect(try tell().finalStressedSyllable?.description == "t-ˈɛ-l")
    }

    @Test func testLastSyllables() throws {
        let agreements = try agreements()
        #expect(agreements.finalSyllable?.description == "m-ə-nts")
        #expect(agreements.penultimateSyllable?.description == "ɡɹ-ˈiː")
        #expect(agreements.antepenultimateSyllable?.description == "ə")
    }

    @Test func testLastStressedSyllables() throws {
        let agreements = try agreements()
        #expect(agreements.finalStressedSyllable == nil)
        #expect(agreements.penultimateStressedSyllable?.description == "ɡɹ-ˈiː")
        #expect(agreements.antepenultimateStressedSyllable == nil)
    }

    @Test func testPerfectRhyme() throws {
        // The leading consonants of the stressed syllable are left out.
        #expect(try bell().perfectRhyme(syllablesFromEnd: 1)?.description == "ˈɛ-l")
        #expect(try bell().perfectRhyme(syllablesFromEnd: 1) == tell().perfectRhyme(syllablesFromEnd: 1))
        // The syllables after the stressed one are included.
        #expect(try agreements().perfectRhyme(syllablesFromEnd: 2)?.description == "ˈiː-m-ə-n-t-s")
        // Unstressed syllables, and words that are too short, have no perfect rhyme.
        #expect(try agreements().perfectRhyme(syllablesFromEnd: 1) == nil)
        #expect(try bell().perfectRhyme(syllablesFromEnd: 2) == nil)
        #expect(try bell().perfectRhyme(syllablesFromEnd: 0) == nil)
    }

    @Test func testDactylicPerfectRhyme() throws {
        let tenderly = try word("tenderly", "t ˈɛ n d ə l i")
        let slenderly = try word("slenderly", "s l ˈɛ n d ə l i")
        #expect(tenderly.perfectRhyme(syllablesFromEnd: 3)?.description == "ˈɛ-n-d-ə-l-i")
        #expect(tenderly.perfectRhyme(syllablesFromEnd: 3) == slenderly.perfectRhyme(syllablesFromEnd: 3))
    }

    @Test func testStressedVowel() throws {
        #expect(try agreements().stressedVowel == Phoneme(sound: .fleece, stress: .primaryStress))
        // A word without a primary stress has no stressed vowel.
        #expect(try word("the", "ð ə").stressedVowel == nil)
    }

    @Test func testConsonantsAfterStressedVowel() throws {
        // [ə, ɡɹ-ˈiː, m-ə-nts]: the consonants before the stressed vowel don't count.
        #expect(try agreements().consonantsAfterStressedVowel.map(\.description) == ["m", "n", "t", "s"])
        #expect(try word("buy", "b ˈaɪ").consonantsAfterStressedVowel.isEmpty)
    }

    /// The stem runs from the stressed vowel up to the final vowel, wherever the syllables divide the consonants between them.
    @Test func testSemirhymeStem() throws {
        let ending = try word("ending", "ˈɛ n d ɪ ŋ")
        #expect(ending.semirhymeStem?.description == "ˈɛ-n-d")
        #expect(ending.semirhymeStem == (try word("bend", "b ˈɛ n d").perfectRhyme(syllablesFromEnd: 1)))
        // [ə, ɡɹ-ˈiː, m-ə-nts]
        #expect(try agreements().semirhymeStem?.description == "ˈiː-m")
        // The stressed syllable must be the penultimate one.
        #expect(try bell().semirhymeStem == nil)
        #expect(try word("tenderly", "t ˈɛ n d ə l i").semirhymeStem == nil)
    }
}
