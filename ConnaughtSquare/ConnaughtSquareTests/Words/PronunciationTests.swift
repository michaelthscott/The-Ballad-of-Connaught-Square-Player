//
//  PronunciationTests.swift
//  ConnaughtSquareTests
//
//  Created by Michael Scott on 08/10/2023.
//

import Testing
import NaturalLanguage
#if canImport(AppKit)
import AppKit
#elseif canImport(UIKit)
import UIKit
#endif
@testable import ConnaughtSquare

/// The pronunciations are Britfone's.
final class PronunciationTests {
    /// The pronunciation written in IPA notation.
    func pronunciation(_ notation: String) throws -> Pronunciation {
        try #require(Pronunciation(notation: notation))
    }

    @Test func testDescription() throws {
        #expect(try pronunciation("ə ɡ ɹ ˈiː m ə n t s").description == "[ə, ɡ, ɹ, ˈiː, m, ə, n, t, s]")
    }

    @Test func testNotation() {
        #expect(Pronunciation(notation: "s l ˈiː p") == Pronunciation(phonemes: [Phoneme(sound: .s), Phoneme(sound: .l), Phoneme(sound: .fleece, stress: .primaryStress), Phoneme(sound: .p)]))
    }

    /// A pronunciation needs at least one phoneme, and every one must be valid.
    @Test(arguments: ["", " ", "s l ˈiː x", "s ˈl ˈiː p", "S L IY1 P"])
    func testInvalidNotation(notation: String) {
        #expect(Pronunciation(notation: notation) == nil)
    }

    @Test func testEncode() throws {
        let p = Pronunciation(phonemes: [Phoneme(sound: .palm, stress: .primaryStress), Phoneme(sound: .ch)])
        let data = try JSONEncoder().encode(p)
        #expect(String(decoding: data, as: UTF8.self) == #""ˈɑː tʃ""#)
    }

    @Test func testDecodeNotation() throws {
        let p = try JSONDecoder().decode(Pronunciation.self, from: Data(#""s l ˈiː p""#.utf8))
        #expect(p == Pronunciation(phonemes: [Phoneme(sound: .s), Phoneme(sound: .l), Phoneme(sound: .fleece, stress: .primaryStress), Phoneme(sound: .p)]))
    }

    /// A pronunciation needs at least one phoneme, and every one must be valid.
    @Test(arguments: [#""""#, #"" ""#, #""s l ˈiː x""#, #""s ˈl ˈiː p""#])
    func testDecodeInvalidNotation(json: String) {
        #expect(throws: DecodingError.self) {
            try JSONDecoder().decode(Pronunciation.self, from: Data(json.utf8))
        }
    }

    @Test func testDecode() {
        let resource = "Pronunciation"
        guard let asset = NSDataAsset(name: "\(resource)", bundle: Bundle(for: Self.self)) else {
            Issue.record("failed to find \(resource)")
            return
        }
        let decoder = JSONDecoder()
        do {
            // "ɪ n k w ˈaɪ ə ɹ i z", inquiries.
            let pronuciation = try decoder.decode(Pronunciation.self, from: asset.data)
            // Update if the asset changes.
            #expect(pronuciation.phonemes.count == 9)
            if let first = pronuciation.phonemes.first {
                #expect(first.sound == .kit)
                #expect(first.stress == .noStress)
            } else {
                Issue.record("failed to get first phoneme")
            }
            if let last = pronuciation.phonemes.last {
                #expect(last.sound == .z)
            } else {
                Issue.record("failed to get last phoneme")
            }
        } catch {
            Issue.record("failed to read \(resource): \(error)")
        }
    }

    @Test func testEquatable() {
        let p1 = Pronunciation(phonemes: [Phoneme(sound: .palm, stress: .primaryStress)])
        let p2 = Pronunciation(phonemes: [Phoneme(sound: .ch)])
        #expect(p1 == p1)
        #expect(p2 == p2)
        #expect(p1 != p2)
    }

    @Test func testIsLegalOnset() {
        let array = [Phoneme(sound: .b), Phoneme(sound: .l), Phoneme(sound: .w)]
        #expect(array[...].isLegalOnset())
    }

    @Test func testCodable() {
        let pronunciation = Pronunciation(phonemes: [Phoneme(sound: .s), Phoneme(sound: .l), Phoneme(sound: .fleece, stress: .primaryStress), Phoneme(sound: .p)])
        let encoder = JSONEncoder()
        guard let data = try? encoder.encode(pronunciation) else {
            Issue.record("Failed to encode")
            return
        }
        let decoder = JSONDecoder()
        guard let copy = try? decoder.decode(Pronunciation.self, from: data) else {
            Issue.record("Failed to decode")
            return
        }
        #expect(pronunciation == copy)
    }

    @Test func testSyllableSegments() throws {
        // eventually
        #expect("\(try pronunciation("ɪ v ˈɛ n tʃ ʊə l i").syllableSegments)" == "[N[ɪ], O[v], N[ˈɛ], C[n], O[tʃ], N[ʊə], O[l], N[i]]")
        // exceptionally
        #expect("\(try pronunciation("ɪ k s ˈɛ p ʃ n ə l i").syllableSegments)" == "[N[ɪ], C[k], O[s], N[ˈɛ], C[p], O[ʃ, n], N[ə], O[l], N[i]]")
        // investigating
        #expect("\(try pronunciation("ɪ n v ˈɛ s t ɪ ɡ ˌeɪ t ɪ ŋ").syllableSegments)" == "[N[ɪ], C[n], O[v], N[ˈɛ], O[s, t], N[ɪ], O[ɡ], N[ˌeɪ], O[t], N[ɪ], C[ŋ]]")
        // investigator
        #expect("\(try pronunciation("ɪ n v ˈɛ s t ɪ ɡ ˌeɪ t ə").syllableSegments)" == "[N[ɪ], C[n], O[v], N[ˈɛ], O[s, t], N[ɪ], O[ɡ], N[ˌeɪ], O[t], N[ə]]")
        // occasionally
        #expect("\(try pronunciation("ə k ˈeɪ ʒ n ə l i").syllableSegments)" == "[N[ə], O[k], N[ˈeɪ], C[ʒ], O[n], N[ə], O[l], N[i]]")
        // unfortunately
        #expect("\(try pronunciation("ɐ n f ˈɔː tʃ ə n ɪ t l i").syllableSegments)" == "[N[ɐ], C[n], O[f], N[ˈɔː], O[tʃ], N[ə], O[n], N[ɪ], O[t, l], N[i]]")
    }

    @Test func testSyllables() throws {
        // eventually
        #expect("\(try pronunciation("ɪ v ˈɛ n tʃ ʊə l i").syllables)" == "[ɪ, v-ˈɛ-n, tʃ-ʊə, l-i]")
        // exceptionally
        #expect("\(try pronunciation("ɪ k s ˈɛ p ʃ n ə l i").syllables)" == "[ɪ-k, s-ˈɛ-p, ʃn-ə, l-i]")
        // investigating
        #expect("\(try pronunciation("ɪ n v ˈɛ s t ɪ ɡ ˌeɪ t ɪ ŋ").syllables)" == "[ɪ-n, v-ˈɛ, st-ɪ, ɡ-ˌeɪ, t-ɪ-ŋ]")
        // investigator
        #expect("\(try pronunciation("ɪ n v ˈɛ s t ɪ ɡ ˌeɪ t ə").syllables)" == "[ɪ-n, v-ˈɛ, st-ɪ, ɡ-ˌeɪ, t-ə]")
        // occasionally
        #expect("\(try pronunciation("ə k ˈeɪ ʒ n ə l i").syllables)" == "[ə, k-ˈeɪ-ʒ, n-ə, l-i]")
        // unfortunately
        #expect("\(try pronunciation("ɐ n f ˈɔː tʃ ə n ɪ t l i").syllables)" == "[ɐ-n, f-ˈɔː, tʃ-ə, n-ɪ, tl-i]")
    }

    /// Vowels with no consonants between them belong to separate syllables.
    @Test func testSyllablesOfAdjacentVowels() throws {
        // being, area, appreciate
        #expect("\(try pronunciation("b ˈiː ɪ ŋ").syllables)" == "[b-ˈiː, ɪ-ŋ]")
        #expect("\(try pronunciation("ˈɛə ɹ ɪə").syllables)" == "[ˈɛə, ɹ-ɪə]")
        #expect("\(try pronunciation("ə p ɹ ˈiː ʃ ɪ ˌeɪ t").syllables)" == "[ə, pɹ-ˈiː, ʃ-ɪ, ˌeɪ-t]")
        // A coda followed directly by a vowel, with no legal onset between them: singer.
        #expect("\(try pronunciation("s ˈɪ ŋ ə").syllables)" == "[s-ˈɪ-ŋ, ə]")
    }

    /// Long runs of consonants at the start, middle and end of a word.
    @Test func testSyllablesOfLongConsonantClusters() throws {
        // strengths: a three-consonant onset and a four-consonant coda.
        #expect("\(try pronunciation("s t ɹ ˈɛ ŋ k θ s").syllableSegments)" == "[O[s, t, ɹ], N[ˈɛ], C[ŋ, k, θ, s]]")
        #expect("\(try pronunciation("s t ɹ ˈɛ ŋ k θ s").syllables)" == "[stɹ-ˈɛ-ŋkθs]")
        // extra: the middle cluster splits with the longest legal onset going to the second syllable.
        #expect("\(try pronunciation("ˈɛ k s t ɹ ə").syllableSegments)" == "[N[ˈɛ], C[k], O[s, t, ɹ], N[ə]]")
        #expect("\(try pronunciation("ˈɛ k s t ɹ ə").syllables)" == "[ˈɛ-k, stɹ-ə]")
        // exploits
        #expect("\(try pronunciation("ˈɛ k s p l ɔɪ t s").syllables)" == "[ˈɛ-k, spl-ɔɪ-ts]")
        // glimpsed
        #expect("\(try pronunciation("ɡ l ˈɪ m p s t").syllables)" == "[ɡl-ˈɪ-mpst]")
    }

    /// A word with no vowel, such as "hmm", has no syllables, so it has no rhyme and its line doesn't rhyme.
    @Test(arguments: ["h m", "ʃ", "p s t"])
    func testWordWithoutAVowel(notation: String) throws {
        let pronunciation = try pronunciation(notation)
        #expect(pronunciation.syllables.isEmpty)
        #expect(Word(string: "hmm", pronunciation: pronunciation).rhyme == nil)
        let line = Line(parts: [Part(string: "Hmm")], tags: [.interjection], lastWordPronunciation: pronunciation)
        #expect(line.rhyme == nil)
    }
}
