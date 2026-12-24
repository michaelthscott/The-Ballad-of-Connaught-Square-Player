//
//  RhymeTypeTests.swift
//  ConnaughtSquareTests
//
//  Created by Michael Scott on 22/09/2026.
//

import Testing
@testable import ConnaughtSquare

/// The rhyme classifications are driven by the pronunciation of the last word of each line, which these give in
/// IPA notation, as Britfone has it. Update the expectations when rhyme identification changes.
struct RhymeTypeTests {
    /// The rhymes don't depend on the tags, so the line isn't tagged.
    /// - Parameters:
    ///   - string: The line.
    ///   - lastWord: The pronunciation of its last word in IPA notation, or `nil` if it doesn't have one.
    func line(_ string: String, _ lastWord: String?) -> Line {
        Line(parts: [Part(string: string)], tags: [], lastWordPronunciation: lastWord.flatMap { Pronunciation(notation: $0) })
    }

    func pair(_ first: String, _ firstLastWord: String?, _ second: String, _ secondLastWord: String?) -> LinePair {
        LinePair(first: line(first, firstLastWord), second: line(second, secondLastWord))
    }

    @Test func testAllCases() {
        #expect(RhymeType.allCases.count == 13)
        #expect(RhymeType.allCases.prefix(3) == [.single, .double, .dactylic])
    }

    @Test(arguments: RhymeType.allCases)
    func testDescriptionIsRawValue(type: RhymeType) {
        #expect(type.description == type.rawValue)
    }

    /// "buy" and "bye" share every phoneme, so they match every implemented classification.
    @Test func testIdenticalPronunciations() {
        #expect(pair("I will buy.", "b ˈaɪ", "Say bye.", "b ˈaɪ").availableRhymes ==
                [.single, .syllabic, .assonance, .consonance, .half, .pararhyme, .alliteration])
    }

    /// "before" and "four" share a stressed final syllable but start differently.
    @Test func testSingleRhyme() {
        let rhymes = pair("Just before.", "b ɪ f ˈɔː", "All four.", "f ˈɔː").availableRhymes
        #expect(rhymes == [.single, .syllabic, .assonance, .consonance, .half])
        #expect(rhymes.contains(.alliteration) == false)
        #expect(rhymes.contains(.pararhyme) == false)
    }

    /// "bell" and "tell" match from the stressed vowel onwards, even though their first consonants differ.
    @Test func testSingleRhymeIgnoresTheLeadingConsonants() {
        #expect(pair("Ring the bell.", "b ˈɛ l", "Do tell.", "t ˈɛ l").availableRhymes == [.single, .assonance, .consonance, .half])
    }

    /// "funny" and "money" match from the stressed penultimate vowel to the end.
    @Test func testDoubleRhyme() {
        let rhymes = pair("Very funny.", "f ˈɐ n i", "No money.", "m ˈɐ n i").availableRhymes
        #expect(rhymes == [.double, .syllabic, .assonance, .consonance, .half])
        #expect(rhymes.contains(.single) == false)
    }

    /// "almost" and "also" share a stressed penultimate syllable, but their final syllables differ.
    @Test func testDoubleRhymeNeedsTheFinalSyllableToMatch() {
        #expect(pair("We are almost.", "ˈɔː l m ˌəʊ s t", "And also.", "ˈɔː l s əʊ").availableRhymes == [.assonance, .consonance, .alliteration])
    }

    /// "hospital" and "holiday" share a stressed antepenultimate syllable, but the syllables after it differ.
    /// The ballad has no dactylic rhymes, so `WordTests` covers a matching pair.
    @Test func testDactylicRhymeNeedsTheFollowingSyllablesToMatch() {
        #expect(pair("Go to hospital.", "h ˈɒ s p ˌɪ t ə l", "On holiday.", "h ˈɒ l ɪ d ˌeɪ").availableRhymes == [.assonance, .consonance, .alliteration])
    }

    @Test func testLinesThatDoNotRhyme() {
        #expect(pair("Here is the man.", "m ˈæ n", "He is thirty.", "θ ˈɜː t i").availableRhymes.isEmpty)
    }

    /// A line is only classified when it has the pronunciation of its last word.
    @Test(arguments: RhymeType.allCases)
    func testLinesWithoutPronunciationsNeverRhyme(type: RhymeType) {
        #expect(type.linesRhyme(pair("A zzzzq.", nil, "Another zzzzq.", nil)) == false)
    }

    /// These classifications have not been implemented yet, so they never match.
    @Test(arguments: [RhymeType.imperfect, .weak, .semi, .forced])
    func testUnimplementedRhymeTypes(type: RhymeType) {
        #expect(type.linesRhyme(pair("I will buy.", "b ˈaɪ", "Say bye.", "b ˈaɪ")) == false)
    }

    @Test(arguments: RhymeType.allCases)
    func testALineRhymesWithItself(type: RhymeType) {
        let pair = pair("I will buy.", "b ˈaɪ", "I will buy.", "b ˈaɪ")
        let reversed = LinePair(first: pair.second, second: pair.first)
        #expect(type.linesRhyme(pair) == type.linesRhyme(reversed))
    }
}
