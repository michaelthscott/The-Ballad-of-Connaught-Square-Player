//
//  LineTests.swift
//  ConnaughtSquareTests
//
//  Created by Michael Scott on 08/10/2023.
//

import Foundation
import Testing
import NaturalLanguage
#if canImport(AppKit)
import AppKit
#elseif canImport(UIKit)
import UIKit
#endif
@testable import ConnaughtSquare

final class LineTests {
    func parts(_ speakers: [String]) -> [Part] {
        speakers.map { Part(string: $0) }
    }

    /// A line that isn't tagged, for tests that don't depend on the tags.
    /// - Parameters:
    ///   - speakers: The parts' strings.
    ///   - lastWord: The pronunciation of the last word in IPA notation, if it has one.
    func line(_ speakers: String..., lastWord: String? = nil) -> Line {
        Line(parts: parts(speakers), tags: [], lastWordPronunciation: lastWord.flatMap { Pronunciation(notation: $0) })
    }

    /// A line tagged by the linguistic tagger.
    func taggedLine(_ speakers: String...) throws -> Line {
        try Line(parts: parts(speakers))
    }
    
    @Test func testEquatable() {
        #expect(line("Cow") == line("Cow"))
    }
    
    @Test func testComparable() {
        #expect(line("Cow") < line("Milking"))
    }
    
    @Test(.enabled(if: LinguisticTagger().isTagSchemeAvailable)) func testStartsWith() throws {
        #expect(try taggedLine("Cow", "Milking").startsWith(tag: .noun))
    }
    
    @Test func testEndsWith() {
        #expect(line("Good morning", lastWord: "m ˈɔː n ɪ ŋ").endsWith(rhyme: Rhyme(phonemes: [Phoneme(sound: .kit, stress: .noStress), Phoneme(sound: .ng)])))
        // A line without the pronunciation of its last word never rhymes.
        #expect(line("Good morning").endsWith(rhyme: Rhyme(phonemes: [Phoneme(sound: .kit, stress: .noStress), Phoneme(sound: .ng)])) == false)
    }
    
    @Test func testAsset() {
        let resource = "LineTest"
        guard let asset = NSDataAsset(name: resource, bundle: Bundle(for: Self.self)) else {
            Issue.record("failed to find \(resource)")
            return
        }
        let decoder = JSONDecoder()
        do {
            let line = try decoder.decode(Line.self, from: asset.data)
            // Update if the asset changes.
            #expect(line.parts.count == 2)
            #expect(line.string == "Won't get me out. You don't drink, you're a weirdo.")
            #expect(line.lastWordPronunciation?.description == "[w, ˈɪə, d, əʊ]")
        } catch let error {
            Issue.record("failed to read \(resource): \(error)")
        }
    }
    
    @Test(.enabled(if: LinguisticTagger().isTagSchemeAvailable)) func testLineTags() throws {
        #expect(try taggedLine("The cat sat on the mat.").tags == [.determiner, .noun, .verb, .preposition, .determiner, .noun])
        #expect(try taggedLine("How is the brown horse?").tags == [.pronoun, .verb, .determiner, .adjective, .noun])
        #expect(try taggedLine("Mike likes coffee.").tags == [.personalName, .verb, .noun])
    }
    
    @Test func testLastWord() {
        guard let last = line("I liked him, he was.", "He is isn't he, he's over thirty.", lastWord: "θ ˈɜː t i").lastWord else {
            Issue.record("Failed to get last word.")
            return
        }
        #expect(last.string == "thirty")
        #expect(last.pronunciation.description == "[θ, ˈɜː, t, i]")
        // Without its pronunciation, the line has no last word.
        #expect(line("I liked him, he was.", "He is isn't he, he's over thirty.").lastWord == nil)
    }

    @Test func testRhymesWith() {
        #expect(line("I liked him, he was.", "Yeah, we do.", lastWord: "d ˈuː").rhymesWith(line: line("I liked him, he was.", "Four nine six two two.", lastWord: "t ˈuː")))
        #expect(line("Yeah, we do.", lastWord: "d ˈuː").rhymesWith(line: line("Four nine six two two.")) == false)
    }

    @Test func testCodable() {
        let line = line("I liked him, he was.", "Yeah, we do.", lastWord: "d ˈuː")
        let encoder = JSONEncoder()
        guard let data = try? encoder.encode(line) else {
            Issue.record("Failed to encode")
            return
        }
        let decoder = JSONDecoder()
        guard let copy = try? decoder.decode(Line.self, from: data) else {
            Issue.record("Failed to decode")
            return
        }
        #expect(line == copy)
        #expect(line.lastWordPronunciation == copy.lastWordPronunciation)
    }

    /// The string isn't encoded, as it's the joined parts, and the pronunciation of the last word only when there is one.
    @Test func testCodableOmitsString() throws {
        let data = try JSONEncoder().encode(line("I liked him, he was.", "Yeah, we do."))
        let object = try #require(try JSONSerialization.jsonObject(with: data) as? [String: Any])
        #expect(Set(object.keys) == ["parts", "tags"])
        let copy = try JSONDecoder().decode(Line.self, from: data)
        #expect(copy.string == "I liked him, he was. Yeah, we do.")
        #expect(copy.lastWordPronunciation == nil)
    }

    @Test func testCodableLastWord() throws {
        let data = try JSONEncoder().encode(line("Yeah, we do.", lastWord: "d ˈuː"))
        let object = try #require(try JSONSerialization.jsonObject(with: data) as? [String: Any])
        #expect(Set(object.keys) == ["parts", "tags", "lastWord"])
        #expect(object["lastWord"] as? String == "d ˈuː")
    }

    /// A line whose last word's pronunciation isn't valid IPA can't be decoded.
    @Test func testDecodeInvalidLastWord() {
        let json = #"{"parts" : [{"string" : "Yeah, we do."}], "tags" : [], "lastWord" : "D UW1"}"#
        #expect(throws: DecodingError.self) {
            try JSONDecoder().decode(Line.self, from: Data(json.utf8))
        }
    }

    @Test func testRecitedParts() {
		let line = line("I liked him, he was.", "Yeah, we do.")
        #expect(line.parts.count == 2)
        #expect(line.recitedParts.count == 0)
		line.parts[0].isRecited = true
        #expect(line.recitedParts.count == 1)
		line.parts[1].isRecited = true
        #expect(line.recitedParts.count == 2)
	}
	
    @Test func testIsRecited() {
		let line = line("I liked him, he was.", "Yeah, we do.")
        #expect(line.isRecited == false)
		line.isRecited = true
        #expect(line.isRecited)
		line.isRecited = false
        #expect(line.isRecited == false)
	}
}
