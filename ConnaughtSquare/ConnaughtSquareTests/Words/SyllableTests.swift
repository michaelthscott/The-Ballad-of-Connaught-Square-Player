//
//  SyllableTests.swift
//  ConnaughtSquareTests
//
//  Created by Michael Scott on 08/10/2023.
//

import Foundation
import Testing
@testable import ConnaughtSquare

struct SyllableTests {
    /// The final syllable of "man", "m ˈæ n".
    func man() throws -> Syllable {
        try #require(Pronunciation(notation: "m ˈæ n")?.syllables.last)
    }

    @Test func testInit() throws {
        #expect(try man().ipa == "mæn")
    }

    @Test func testDescription() throws {
        #expect(try man().description == "m-ˈæ-n")
    }

    @Test func testRhyme() throws {
        #expect(try man().rhyme == Rhyme(phonemes: [Phoneme(sound: .trap, stress: .primaryStress), Phoneme(sound: .n)]))
    }

    @Test func testIsStressed() throws {
        #expect(try man().isStressed)
    }
}
