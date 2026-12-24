//
//  Pronunciation.swift
//  ConnaughtSquare
//
//  Created by Michael Scott on 06/10/2023.
//

/// A pronunciation consists of a number of phonemes.
struct Pronunciation {
    let phonemes: [Phoneme]
	
	/// The phonemes grouped into syllables.
	var syllables: [Syllable] {
		var syllables: [Syllable] = []
		let segments = syllableSegments
		var onset: Onset! = nil
		var nucleus: Nucleus! = nil
		var coda: Coda! = nil
		for index in stride(from: segments.startIndex, to: segments.endIndex, by: 1) {
			switch segments[index] {
			case is Onset:
				onset = segments[index] as? Onset
			case is Nucleus:
				nucleus = segments[index] as? Nucleus
			case is Coda:
				coda = segments[index] as? Coda
			default:
				()
			}
			if nucleus != nil {
				let nextIndex = segments.index(after: index)
				if nextIndex == segments.endIndex {
					syllables.append(Syllable(onset: onset, nucleus: nucleus, coda: coda))
					break
				} else if segments[nextIndex] is Onset || segments[nextIndex] is Nucleus {
					// A following nucleus with no onset between them still starts a new syllable, as in "being".
					syllables.append(Syllable(onset: onset, nucleus: nucleus, coda: coda))
					onset = nil
					nucleus = nil
					coda = nil
				}
			}
		}
		return syllables

	}
	
	/// The phonemes grouped into syllable segments, i.e. onset, nucleus and coda.
	var syllableSegments: [SyllableSegment] {
		var segments: [SyllableSegment] = []
		var index = phonemes.startIndex
		if let segment = phonemes[index..<phonemes.endIndex].onset() {
			segments.append(segment)
		}
		while index < phonemes.count {
			let array = phonemes[index..<phonemes.endIndex].nuclei()
			if array.count > 0 {
				segments.append(contentsOf: array)
			}
			index = segments.reduce(0, { partialResult, segment in
				partialResult + segment.phonemesCount
			})
			guard index < phonemes.count else {
				break
			}
			if phonemes[index..<phonemes.endIndex].containsNoVowel() {
				if let segment = phonemes[index..<phonemes.endIndex].coda() {
					segments.append(segment)
				}
				break
			} else {
				let array = phonemes[index..<phonemes.endIndex].codaAndLegalOnset()
				if array.count > 0 {
					segments.append(contentsOf: array)
				}
			}
		}
		return  segments
	}
}

// MARK: - Equatable
extension Pronunciation: Equatable {}

// MARK: - IPA notation
extension Pronunciation {
    /// Creates a pronunciation from its phonemes' IPA notation separated by spaces, as Britfone writes it, e.g. "s l ˈiː p".
    /// - Parameter notation: The pronunciation's notation.
    /// - Returns: `nil` if there are no phonemes, or any of them isn't valid.
    init?(notation: String) {
        var phonemes: [Phoneme] = []
        for token in notation.split(separator: " ") {
            guard let phoneme = Phoneme(notation: String(token)) else {
                return nil
            }
            phonemes.append(phoneme)
        }
        guard !phonemes.isEmpty else {
            return nil
        }
        self.init(phonemes: phonemes)
    }
}

// MARK: - Codable
extension Pronunciation: Codable {
    /// Encodes the pronunciation as its phonemes' IPA notation separated by spaces, e.g. "s l ˈiː p".
    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(phonemes.map { $0.description }.joined(separator: " "))
    }

    /// Decodes the pronunciation from its phonemes' IPA notation separated by spaces, e.g. "s l ˈiː p".
    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        let notation = try container.decode(String.self)
        guard let pronunciation = Pronunciation(notation: notation) else {
            throw DecodingError.dataCorruptedError(in: container, debugDescription: "\"\(notation)\" isn't a pronunciation in IPA")
        }
        self = pronunciation
    }
}

// MARK: - CustomStringConvertible
extension Pronunciation: CustomStringConvertible {
    var description: String {
        "\(phonemes)"
    }
}

// MARK: - ArraySlice<Phoneme> Comparable
extension ArraySlice<Phoneme> {
	func onset() -> Onset? {
		let consonants = prefix(while: { $0.isConsonant })
		guard consonants.count > 0 else { return nil }
		return Onset(phonemes: Array(consonants))
	}
	
	func nuclei() -> [Nucleus] {
		let vowels = prefix(while: { $0.isVowel })
		guard vowels.count > 0 else { return [] }
		var nuclei: [Nucleus] = []
		for vowel in vowels {
			nuclei.append(Nucleus(phoneme: vowel))
		}
		return nuclei
	}
	
	func coda() -> Coda? {
		let consonants = prefix(while: { $0.isConsonant })
		guard consonants.count > 0 else { return nil }
		return Coda(phonemes: Array(consonants))
	}

	func codaAndLegalOnset() -> [SyllableSegment] {
		var consonants = prefix(while: { $0.isConsonant })
		var onsetPhonemes: [Phoneme] = Array(consonants)
		var codaPhonemes: [Phoneme] = []
		while consonants.count > 0 {
			if consonants.isLegalOnset() {
				break
			} else {
				codaPhonemes.append(consonants.removeFirst())
				onsetPhonemes.removeFirst()
			}
		}
		var segments: [SyllableSegment] = []
		if codaPhonemes.count > 0 {
			segments.append(Coda(phonemes: codaPhonemes))
		}
		if onsetPhonemes.count > 0 {
			segments.append(Onset(phonemes: onsetPhonemes))
		}
		return segments
	}

    func containsNoVowel() -> Bool {
        allSatisfy { $0.isConsonant }
    }
    
    func isLegalOnset() -> Bool {
        guard count <= 3 else {
            return false
        }
        return legalOnsets.contains(Array(self))
    }
}

/// The consonant clusters that can start a syllable. These were found in the words of the CMU Pronouncing Dictionary,
/// whose consonants are the same as Britfone's.
/// They are built once, as syllabifying a word checks them repeatedly.
private let legalOnsets: Set<[Phoneme]> = [
    [Phoneme(sound: .b)],
    [Phoneme(sound: .b), Phoneme(sound: .l)],
    [Phoneme(sound: .b), Phoneme(sound: .l), Phoneme(sound: .w)],
    [Phoneme(sound: .b), Phoneme(sound: .r)],
    [Phoneme(sound: .b), Phoneme(sound: .r), Phoneme(sound: .w)],
    [Phoneme(sound: .b), Phoneme(sound: .w)],
    [Phoneme(sound: .b), Phoneme(sound: .y)],
    [Phoneme(sound: .ch)],
    [Phoneme(sound: .ch), Phoneme(sound: .l)],
    [Phoneme(sound: .ch), Phoneme(sound: .r)],
    [Phoneme(sound: .ch), Phoneme(sound: .w)],
    [Phoneme(sound: .ch), Phoneme(sound: .y)],
    [Phoneme(sound: .d)],
    [Phoneme(sound: .d), Phoneme(sound: .h)],
    [Phoneme(sound: .d), Phoneme(sound: .m)],
    [Phoneme(sound: .d), Phoneme(sound: .n)],
    [Phoneme(sound: .d), Phoneme(sound: .r)],
    [Phoneme(sound: .d), Phoneme(sound: .r), Phoneme(sound: .w)],
    [Phoneme(sound: .d), Phoneme(sound: .v)],
    [Phoneme(sound: .d), Phoneme(sound: .w)],
    [Phoneme(sound: .d), Phoneme(sound: .y)],
    [Phoneme(sound: .d), Phoneme(sound: .z)],
    [Phoneme(sound: .dh)],
    [Phoneme(sound: .dh), Phoneme(sound: .y)],
    [Phoneme(sound: .f)],
    [Phoneme(sound: .f), Phoneme(sound: .l)],
    [Phoneme(sound: .f), Phoneme(sound: .n)],
    [Phoneme(sound: .f), Phoneme(sound: .r)],
    [Phoneme(sound: .f), Phoneme(sound: .s)],
    [Phoneme(sound: .f), Phoneme(sound: .th)],
    [Phoneme(sound: .f), Phoneme(sound: .w)],
    [Phoneme(sound: .f), Phoneme(sound: .y)],
    [Phoneme(sound: .g)],
    [Phoneme(sound: .g), Phoneme(sound: .d)],
    [Phoneme(sound: .g), Phoneme(sound: .l)],
    [Phoneme(sound: .g), Phoneme(sound: .r)],
    [Phoneme(sound: .g), Phoneme(sound: .w)],
    [Phoneme(sound: .g), Phoneme(sound: .y)],
    [Phoneme(sound: .h)],
    [Phoneme(sound: .h), Phoneme(sound: .l)],
    [Phoneme(sound: .h), Phoneme(sound: .m)],
    [Phoneme(sound: .h), Phoneme(sound: .n)],
    [Phoneme(sound: .h), Phoneme(sound: .r)],
    [Phoneme(sound: .h), Phoneme(sound: .w)],
    [Phoneme(sound: .h), Phoneme(sound: .y)],
    [Phoneme(sound: .jh)],
    [Phoneme(sound: .jh), Phoneme(sound: .f)],
    [Phoneme(sound: .jh), Phoneme(sound: .w)],
    [Phoneme(sound: .jh), Phoneme(sound: .y)],
    [Phoneme(sound: .k)],
    [Phoneme(sound: .k), Phoneme(sound: .l)],
    [Phoneme(sound: .k), Phoneme(sound: .m)],
    [Phoneme(sound: .k), Phoneme(sound: .n)],
    [Phoneme(sound: .k), Phoneme(sound: .r)],
    [Phoneme(sound: .k), Phoneme(sound: .s), Phoneme(sound: .y)],
    [Phoneme(sound: .k), Phoneme(sound: .v)],
    [Phoneme(sound: .k), Phoneme(sound: .w)],
    [Phoneme(sound: .k), Phoneme(sound: .y)],
    [Phoneme(sound: .l)],
    [Phoneme(sound: .l), Phoneme(sound: .h), Phoneme(sound: .y)],
    [Phoneme(sound: .l), Phoneme(sound: .k), Phoneme(sound: .s)],
    [Phoneme(sound: .l), Phoneme(sound: .w)],
    [Phoneme(sound: .l), Phoneme(sound: .y)],
    [Phoneme(sound: .m)],
    [Phoneme(sound: .m), Phoneme(sound: .b)],
    [Phoneme(sound: .m), Phoneme(sound: .h)],
    [Phoneme(sound: .m), Phoneme(sound: .l)],
    [Phoneme(sound: .m), Phoneme(sound: .n)],
    [Phoneme(sound: .m), Phoneme(sound: .r)],
    [Phoneme(sound: .m), Phoneme(sound: .w)],
    [Phoneme(sound: .m), Phoneme(sound: .y)],
    [Phoneme(sound: .n)],
    [Phoneme(sound: .n), Phoneme(sound: .d)],
    [Phoneme(sound: .n), Phoneme(sound: .d), Phoneme(sound: .y)],
    [Phoneme(sound: .n), Phoneme(sound: .w)],
    [Phoneme(sound: .n), Phoneme(sound: .y)],
    [Phoneme(sound: .p)],
    [Phoneme(sound: .p), Phoneme(sound: .l)],
    [Phoneme(sound: .p), Phoneme(sound: .r)],
    [Phoneme(sound: .p), Phoneme(sound: .sh)],
    [Phoneme(sound: .p), Phoneme(sound: .w)],
    [Phoneme(sound: .p), Phoneme(sound: .y)],
    [Phoneme(sound: .r)],
    [Phoneme(sound: .r), Phoneme(sound: .w)],
    [Phoneme(sound: .r), Phoneme(sound: .y)],
    [Phoneme(sound: .s)],
    [Phoneme(sound: .s), Phoneme(sound: .b)],
    [Phoneme(sound: .s), Phoneme(sound: .f)],
    [Phoneme(sound: .s), Phoneme(sound: .h)],
    [Phoneme(sound: .s), Phoneme(sound: .k)],
    [Phoneme(sound: .s), Phoneme(sound: .k), Phoneme(sound: .l)],
    [Phoneme(sound: .s), Phoneme(sound: .k), Phoneme(sound: .r)],
    [Phoneme(sound: .s), Phoneme(sound: .k), Phoneme(sound: .w)],
    [Phoneme(sound: .s), Phoneme(sound: .k), Phoneme(sound: .y)],
    [Phoneme(sound: .s), Phoneme(sound: .l)],
    [Phoneme(sound: .s), Phoneme(sound: .m)],
    [Phoneme(sound: .s), Phoneme(sound: .m), Phoneme(sound: .r)],
    [Phoneme(sound: .s), Phoneme(sound: .n)],
    [Phoneme(sound: .s), Phoneme(sound: .p)],
    [Phoneme(sound: .s), Phoneme(sound: .p), Phoneme(sound: .l)],
    [Phoneme(sound: .s), Phoneme(sound: .p), Phoneme(sound: .r)],
    [Phoneme(sound: .s), Phoneme(sound: .p), Phoneme(sound: .y)],
    [Phoneme(sound: .s), Phoneme(sound: .r)],
    [Phoneme(sound: .s), Phoneme(sound: .t)],
    [Phoneme(sound: .s), Phoneme(sound: .t), Phoneme(sound: .r)],
    [Phoneme(sound: .s), Phoneme(sound: .t), Phoneme(sound: .y)],
    [Phoneme(sound: .s), Phoneme(sound: .v)],
    [Phoneme(sound: .s), Phoneme(sound: .w)],
    [Phoneme(sound: .s), Phoneme(sound: .y)],
    [Phoneme(sound: .sh)],
    [Phoneme(sound: .sh), Phoneme(sound: .l)],
    [Phoneme(sound: .sh), Phoneme(sound: .m)],
    [Phoneme(sound: .sh), Phoneme(sound: .n)],
    [Phoneme(sound: .sh), Phoneme(sound: .r)],
    [Phoneme(sound: .sh), Phoneme(sound: .t)],
    [Phoneme(sound: .sh), Phoneme(sound: .v)],
    [Phoneme(sound: .sh), Phoneme(sound: .w)],
    [Phoneme(sound: .sh), Phoneme(sound: .y)],
    [Phoneme(sound: .t)],
    [Phoneme(sound: .t), Phoneme(sound: .l)],
    [Phoneme(sound: .t), Phoneme(sound: .r)],
    [Phoneme(sound: .t), Phoneme(sound: .s)],
    [Phoneme(sound: .t), Phoneme(sound: .s), Phoneme(sound: .y)],
    [Phoneme(sound: .t), Phoneme(sound: .v)],
    [Phoneme(sound: .t), Phoneme(sound: .w)],
    [Phoneme(sound: .t), Phoneme(sound: .y)],
    [Phoneme(sound: .th)],
    [Phoneme(sound: .th), Phoneme(sound: .r)],
    [Phoneme(sound: .th), Phoneme(sound: .w)],
    [Phoneme(sound: .th), Phoneme(sound: .y)],
    [Phoneme(sound: .v)],
    [Phoneme(sound: .v), Phoneme(sound: .l)],
    [Phoneme(sound: .v), Phoneme(sound: .r)],
    [Phoneme(sound: .v), Phoneme(sound: .w)],
    [Phoneme(sound: .v), Phoneme(sound: .y)],
    [Phoneme(sound: .w)],
    [Phoneme(sound: .w), Phoneme(sound: .n)],
    [Phoneme(sound: .y)],
    [Phoneme(sound: .y), Phoneme(sound: .w)],
    [Phoneme(sound: .z)],
    [Phoneme(sound: .z), Phoneme(sound: .b)],
    [Phoneme(sound: .z), Phoneme(sound: .d), Phoneme(sound: .r)],
    [Phoneme(sound: .z), Phoneme(sound: .l)],
    [Phoneme(sound: .z), Phoneme(sound: .m)],
    [Phoneme(sound: .z), Phoneme(sound: .v)],
    [Phoneme(sound: .z), Phoneme(sound: .w)],
    [Phoneme(sound: .z), Phoneme(sound: .y)],
    [Phoneme(sound: .zh)],
    [Phoneme(sound: .zh), Phoneme(sound: .w)]
]
