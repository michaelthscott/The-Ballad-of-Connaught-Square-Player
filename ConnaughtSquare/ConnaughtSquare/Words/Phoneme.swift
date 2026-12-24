//
//  Phoneme.swift
//  ConnaughtSquare
//
//  Created by Michael Scott on 06/10/2023.
//

import Foundation

/// The type of articulation of a phoneme.
enum Articulation {
    case affricate
    case aspirate
    case fricative
    case liquid
    case nasal
    case semivowel
    case stop
    case vowel
}

// The sounds are Britfone's, a British English (Standard Southern British) pronunciation dictionary:
// https://github.com/JoseLlarena/Britfone
// The vowels are named after John Wells's lexical sets, the words that are commonly used to identify them.

/// A phoneme's sound, whose raw value is its International Phonetic Alphabet (IPA) symbol.
enum SpeechSound: String, CaseIterable, Codable {
    // Short vowels.
    case kit = "ɪ"
    case dress = "ɛ"
    case trap = "æ"
    case strut = "ɐ"
    case lot = "ɒ"
    case foot = "ʊ"
    // Long vowels.
    case fleece = "iː"
    case goose = "uː"
    case nurse = "ɜː"
    case thought = "ɔː"
    case palm = "ɑː"
    // Diphthongs.
    case face = "eɪ"
    case price = "aɪ"
    case choice = "ɔɪ"
    case goat = "əʊ"
    case mouth = "aʊ"
    case near = "ɪə"
    case square = "ɛə"
    case cure = "ʊə"
    // Weak vowels.
    case comma = "ə"
    case happy = "i"
    // Consonants.
    case b = "b"
    case ch = "tʃ"
    case d = "d"
    case dh = "ð"
    case f = "f"
    case g = "ɡ"
    case h = "h"
    case jh = "dʒ"
    case k = "k"
    case l = "l"
    case m = "m"
    case n = "n"
    case ng = "ŋ"
    case p = "p"
    case r = "ɹ"
    case s = "s"
    case sh = "ʃ"
    case t = "t"
    case th = "θ"
    case v = "v"
    case w = "w"
    case y = "j"
    case z = "z"
    case zh = "ʒ"
}

/// The types of stress used in a phoneme.
enum LexicalStress: Int, Codable {
    case noStress
    case primaryStress
    case secondaryStress

    /// The IPA mark written before a stressed vowel, or `nil` if the vowel is unstressed.
    var mark: Character? {
        switch self {
        case .noStress:
            return nil
        case .primaryStress:
            return "ˈ"
        case .secondaryStress:
            return "ˌ"
        }
    }
}

/// A unit of speech.
struct Phoneme {
    static func articulation(for sound: SpeechSound) -> Articulation {
        switch sound {
        case .kit, .dress, .trap, .strut, .lot, .foot,
             .fleece, .goose, .nurse, .thought, .palm,
             .face, .price, .choice, .goat, .mouth, .near, .square, .cure,
             .comma, .happy:
            return .vowel
        case .b, .d, .g, .k, .p, .t:
            return .stop
        case .ch, .jh:
            return .affricate
        case .dh, .f, .s, .sh, .th, .v, .z, .zh:
            return .fricative
        case .h:
            return .aspirate
        case .l, .r:
            return .liquid
        case .m, .n, .ng:
            return .nasal
        case .w, .y:
            return .semivowel
        }
    }

    let sound: SpeechSound
    /// The stress of a vowel, which is `noStress` unless it's given, or `nil` for a consonant.
    let stress: LexicalStress?

    init(sound: SpeechSound, stress: LexicalStress? = nil) {
        self.sound = sound
        if Phoneme.articulation(for: sound) == .vowel {
            self.stress = stress ?? .noStress
        } else {
            self.stress = nil
        }
    }

    var articulation: Articulation {
        return Phoneme.articulation(for: sound)
    }

    var isVowel: Bool {
        return articulation == .vowel
    }

    var isConsonant: Bool {
        return !isVowel
    }

    /// The phoneme's IPA symbol, without its stress.
    var ipa: String {
        sound.rawValue
    }
}

// MARK: - IPA notation
extension Phoneme {
    /// Creates a phoneme from its IPA notation, as Britfone writes it, e.g. "ˈiː" or "tʃ".
    /// A stressed vowel has its stress mark in front of it, and a vowel without one is unstressed.
    /// - Parameter notation: The phoneme's notation.
    /// - Returns: `nil` if the sound is unknown, or a consonant is stressed.
    init?(notation: String) {
        var sound = Substring(notation)
        var stress: LexicalStress?
        if let first = sound.first, let lexicalStress = [LexicalStress.primaryStress, .secondaryStress].first(where: { $0.mark == first }) {
            stress = lexicalStress
            sound = sound.dropFirst()
        }
        guard let speechSound = SpeechSound(rawValue: String(sound)),
              stress == nil || Phoneme.articulation(for: speechSound) == .vowel else {
            return nil
        }
        self.init(sound: speechSound, stress: stress)
    }
}

// MARK: - Codable
extension Phoneme: Codable {
    /// Encodes the phoneme as its IPA notation, e.g. "ˈiː".
    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(description)
    }

    /// Decodes the phoneme from its IPA notation, e.g. "ˈiː".
    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        let notation = try container.decode(String.self)
        guard let phoneme = Phoneme(notation: notation) else {
            throw DecodingError.dataCorruptedError(in: container, debugDescription: "\"\(notation)\" isn't a phoneme")
        }
        self = phoneme
    }
}

// MARK: - Equatable
extension Phoneme: Equatable {}

// MARK: - Hashable
extension Phoneme: Hashable {}

// MARK: - CustomStringConvertible
extension Phoneme: CustomStringConvertible {
    /// The phoneme's IPA notation, with the stress mark of a stressed vowel in front of it, e.g. "ˈiː".
    var description: String {
        guard let mark = stress?.mark else {
            return sound.rawValue
        }
        return String(mark) + sound.rawValue
    }
}
