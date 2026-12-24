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
        #expect(RhymeType.allCases.count == 12)
        #expect(RhymeType.allCases.prefix(3) == [.single, .double, .dactylic])
    }

    @Test(arguments: RhymeType.allCases)
    func testDescriptionIsRawValue(type: RhymeType) {
        #expect(type.description == type.rawValue)
    }

    /// "buy" and "bye" share every phoneme. They aren't consonance, as nothing follows the stressed vowel,
    /// nor imperfect, weak or semirhymes, which need the words to differ in stress or length.
    @Test func testIdenticalPronunciations() {
        #expect(pair("I will buy.", "b ˈaɪ", "Say bye.", "b ˈaɪ").availableRhymes ==
                [.single, .syllabic, .assonance, .half, .pararhyme, .alliteration])
    }

    /// "before" and "four" share a stressed final syllable but start differently.
    @Test func testSingleRhyme() {
        let rhymes = pair("Just before.", "b ɪ f ˈɔː", "All four.", "f ˈɔː").availableRhymes
        #expect(rhymes == [.single, .syllabic, .assonance, .half])
        #expect(rhymes.contains(.alliteration) == false)
        #expect(rhymes.contains(.pararhyme) == false)
    }

    /// "bell" and "tell" match from the stressed vowel onwards, even though their first consonants differ.
    @Test func testSingleRhymeIgnoresTheLeadingConsonants() {
        #expect(pair("Ring the bell.", "b ˈɛ l", "Do tell.", "t ˈɛ l").availableRhymes == [.single, .assonance, .consonance, .half])
    }

    /// "funny" and "money" match from the stressed penultimate vowel to the end, and their unstressed final syllables also make a weak rhyme.
    @Test func testDoubleRhyme() {
        let rhymes = pair("Very funny.", "f ˈɐ n i", "No money.", "m ˈɐ n i").availableRhymes
        #expect(rhymes == [.double, .syllabic, .weak, .assonance, .consonance, .half])
        #expect(rhymes.contains(.single) == false)
    }

    /// "almost" and "also" share a stressed penultimate syllable, but their final syllables differ.
    @Test func testDoubleRhymeNeedsTheFinalSyllableToMatch() {
        #expect(pair("We are almost.", "ˈɔː l m ˌəʊ s t", "And also.", "ˈɔː l s əʊ").availableRhymes == [.assonance, .alliteration])
    }

    /// "hospital" and "holiday" share a stressed antepenultimate syllable, but the syllables after it differ.
    /// The ballad has no dactylic rhymes, so `WordTests` covers a matching pair.
    @Test func testDactylicRhymeNeedsTheFollowingSyllablesToMatch() {
        #expect(pair("Go to hospital.", "h ˈɒ s p ˌɪ t ə l", "On holiday.", "h ˈɒ l ɪ d ˌeɪ").availableRhymes == [.assonance, .alliteration])
    }

    /// "wing" and "caring" end in the same sounds, but only "wing" stresses them.
    @Test func testImperfectRhyme() {
        #expect(pair("On the wing.", "w ˈɪ ŋ", "So caring.", "k ˈɛə ɹ ɪ ŋ").availableRhymes == [.imperfect, .half])
    }

    /// "hammer" and "carpenter" end in the same unstressed sounds.
    @Test func testWeakRhyme() {
        #expect(pair("Pass the hammer.", "h ˈæ m ə", "Ask the carpenter.", "k ˈɑː p ə n t ə").availableRhymes == [.weak])
    }

    /// "bend" rhymes with "ending" but for its extra syllable, whichever line comes first.
    @Test func testSemirhyme() {
        #expect(pair("Round the bend.", "b ˈɛ n d", "A happy ending.", "ˈɛ n d ɪ ŋ").availableRhymes == [.semi, .assonance])
        #expect(pair("A happy ending.", "ˈɛ n d ɪ ŋ", "Round the bend.", "b ˈɛ n d").availableRhymes == [.semi, .assonance])
    }

    /// "shake" and "hate" share only their stressed vowel.
    @Test func testAssonance() {
        #expect(pair("Give it a shake.", "ʃ ˈeɪ k", "I hate.", "h ˈeɪ t").availableRhymes == [.assonance])
    }

    /// Sharing an unstressed vowel isn't assonance: "hammer" and "thirty" both have an unstressed vowel, but different stressed ones.
    @Test func testAssonanceNeedsTheStressedVowelsToMatch() {
        #expect(RhymeType.assonance.linesRhyme(pair("Pass the hammer.", "h ˈæ m ə", "He is thirty.", "θ ˈɜː t ə")) == false)
    }

    /// "rabies" and "robbers" share the consonants after their stressed vowels, but not the vowels.
    @Test func testConsonance() {
        let rhymes = pair("It has rabies.", "ɹ ˈeɪ b iː z", "Catch the robbers.", "ɹ ˈɒ b ə z").availableRhymes
        #expect(rhymes == [.consonance, .half, .pararhyme, .alliteration])
    }

    /// All the consonants after the stressed vowel must match, not just some of them: "bend" has "nd", but "ending" has "ndŋ".
    @Test func testConsonanceNeedsAllTheFollowingConsonantsToMatch() {
        #expect(RhymeType.consonance.linesRhyme(pair("Round the bend.", "b ˈɛ n d", "A happy ending.", "ˈɛ n d ɪ ŋ")) == false)
    }

    @Test func testLinesThatDoNotRhyme() {
        #expect(pair("Here is the man.", "m ˈæ n", "He is thirty.", "θ ˈɜː t i").availableRhymes.isEmpty)
    }

    /// A line is only classified when it has the pronunciation of its last word.
    @Test(arguments: RhymeType.allCases)
    func testLinesWithoutPronunciationsNeverRhyme(type: RhymeType) {
        #expect(type.linesRhyme(pair("A zzzzq.", nil, "Another zzzzq.", nil)) == false)
    }

    @Test(arguments: RhymeType.allCases)
    func testALineRhymesWithItself(type: RhymeType) {
        let pair = pair("I will buy.", "b ˈaɪ", "I will buy.", "b ˈaɪ")
        let reversed = LinePair(first: pair.second, second: pair.first)
        #expect(type.linesRhyme(pair) == type.linesRhyme(reversed))
    }
}
