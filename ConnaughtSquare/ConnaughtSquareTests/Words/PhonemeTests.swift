//
//  PhonemeTests.swift
//  ConnaughtSquareTests
//
//  Created by Michael Scott on 08/10/2023.
//

import Testing
import NaturalLanguage
@testable import ConnaughtSquare

struct PhonemeTests {

    @Test func testEquatable() {
        let palm1 = Phoneme(sound: .palm, stress: .primaryStress)
        let palm2 = Phoneme(sound: .palm, stress: .primaryStress)
        let palm3 = Phoneme(sound: .palm, stress: .secondaryStress)
        let b = Phoneme(sound: .b, stress: nil)
        #expect(palm1 == palm2)
        #expect(palm1 != palm3)
        #expect(palm1 != b)
    }

    @Test func testStress() {
        let consonant = Phoneme(sound: .b, stress: .primaryStress)
        #expect(consonant.stress == nil)
        // A vowel is unstressed unless its stress is given.
        let vowel = Phoneme(sound: .comma)
        #expect(vowel.stress == .noStress)
    }

    @Test func testDescription() {
        let palm = Phoneme(sound: .palm, stress: .primaryStress)
        #expect(palm.description == "ˈɑː")
    }

    @Test func testIPA() {
        let jh = Phoneme(sound: .jh)
        #expect(jh.ipa == "dʒ")
        // The IPA doesn't include the stress.
        #expect(Phoneme(sound: .palm, stress: .primaryStress).ipa == "ɑː")
    }

    /// Every sound is either a vowel or a consonant in Britfone's inventory of 21 vowels and 24 consonants.
    @Test func testInventory() {
        let vowels = SpeechSound.allCases.filter { Phoneme(sound: $0).isVowel }
        #expect(vowels.count == 21)
        #expect(SpeechSound.allCases.count - vowels.count == 24)
    }

    @Test func testCodable() {
        let phoneme = Phoneme(sound: .palm, stress: .primaryStress)
        let encoder = JSONEncoder()
        guard let data = try? encoder.encode(phoneme) else {
            Issue.record("Failed to encode")
            return
        }
        let decoder = JSONDecoder()
        guard let copy = try? decoder.decode(Phoneme.self, from: data) else {
            Issue.record("Failed to decode")
            return
        }
        #expect(phoneme == copy)
    }

    /// Phonemes are written in IPA, as Britfone writes them, with a stressed vowel's stress mark in front of it.
    @Test(arguments: [
        ("ə", Phoneme(sound: .comma, stress: .noStress)),
        ("ˈɑː", Phoneme(sound: .palm, stress: .primaryStress)),
        ("ˌeɪ", Phoneme(sound: .face, stress: .secondaryStress)),
        ("ɜː", Phoneme(sound: .nurse)),
        ("tʃ", Phoneme(sound: .ch)),
        ("ɡ", Phoneme(sound: .g)),
    ])
    func testNotation(notation: String, phoneme: Phoneme) throws {
        #expect(Phoneme(notation: notation) == phoneme)
        #expect(String(decoding: try JSONEncoder().encode(phoneme), as: UTF8.self) == "\"\(notation)\"")
        #expect(try JSONDecoder().decode(Phoneme.self, from: Data("\"\(notation)\"".utf8)) == phoneme)
    }

    /// A stressed consonant, an unknown sound, a misplaced stress mark or ARPABET isn't a phoneme.
    /// An ASCII "g" isn't either, as IPA's is "ɡ".
    @Test(arguments: ["ˈtʃ", "x", "ɑːˈ", "ˈˈɑː", "g", "AA1", "", "ˈ"])
    func testInvalidNotation(notation: String) {
        #expect(Phoneme(notation: notation) == nil)
        #expect(throws: DecodingError.self) {
            try JSONDecoder().decode(Phoneme.self, from: Data("\"\(notation)\"".utf8))
        }
    }
}
