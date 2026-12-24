//
//  RhymeType.swift
//  ConnaughtSquare
//
//  Created by Michael Scott on 30/12/2023.
//

import Accessibility

enum RhymeType: String {
	// Perfect rhymes
	case single = "Single"
	case double = "Double"
	case dactylic = "Dactylic"
	// General rhymes
	case syllabic = "Syllabic"
	case imperfect = "Imperfect"
	case weak = "Weak"
	case semi = "Semirhyme"
	// There's no forced (oblique) rhyme, an imperfect match in sound such as "green" and "fiend",
	// as there's no clear rule for how close the sounds must be.
	case assonance = "Assonance"
	case consonance = "Consonance"
	case half = "Half Rhyme"
	case pararhyme = "Pararhyme"
	case alliteration = "Alliteration"
}

extension RhymeType: CaseIterable {
	
}

extension RhymeType: CustomStringConvertible {
	var description: String {
		rawValue
	}
}

extension RhymeType {
	func linesRhyme(_ lines: LinePair) -> Bool {
		switch self {
		case .single:
			return isSingleRhyme(lines)
		case .double:
			return isDoubleRhyme(lines)
		case .dactylic:
			return isDactylicRhyme(lines)
		case .syllabic:
			return isSyllabicRhyme(lines)
		case .imperfect:
			return isImperfectRhyme(lines)
		case .weak:
			return isWeakRhyme(lines)
		case .semi:
			return isSemiRhyme(lines)
		case .assonance:
			return isAssonanceRhyme(lines)
		case .consonance:
			return isConsonanceRhyme(lines)
		case .half:
			return isHalfRhyme(lines)
		case .pararhyme:
			return isParaRhyme(lines)
		case .alliteration:
			return isAlliterationRhyme(lines)
		}
	}
	
	/// A rhyme in which the stress is on the final syllable.
	func isSingleRhyme(_ pair: LinePair) -> Bool {
		isPerfectRhyme(pair, syllablesFromEnd: 1)
	}

	/// A rhyme in which the stress is on the penultimate (second from last) syllable.
	func isDoubleRhyme(_ pair: LinePair) -> Bool {
		isPerfectRhyme(pair, syllablesFromEnd: 2)
	}

	/// A rhyme in which the stress is on the antepenultimate (third from last) syllable.
	func isDactylicRhyme(_ pair: LinePair) -> Bool {
		isPerfectRhyme(pair, syllablesFromEnd: 3)
	}

	/// Whether the last words match from the stressed vowel to the end, with the stress the specified number of syllables from the end.
	private func isPerfectRhyme(_ pair: LinePair, syllablesFromEnd count: Int) -> Bool {
		guard let first = pair.first.lastWord?.perfectRhyme(syllablesFromEnd: count), let second = pair.second.lastWord?.perfectRhyme(syllablesFromEnd: count) else {
			return false
		}
		return first == second
	}
	
	// A rhyme in which the last syllable of each word sounds the same but does not necessarily contain stressed vowels.
	func isSyllabicRhyme(_ pair: LinePair) -> Bool {
		guard let first = pair.first.lastWord?.finalSyllable, let second = pair.second.lastWord?.finalSyllable else {
			return false
		}
		return first == second
	}
	
	/// A rhyme between a stressed and an unstressed final syllable, as in "wing" and "caring".
	func isImperfectRhyme(_ pair: LinePair) -> Bool {
		guard let first = pair.first.lastWord?.finalSyllable, let second = pair.second.lastWord?.finalSyllable else {
			return false
		}
		return first.isStressed != second.isStressed && soundsMatch(first, second)
	}

	/// A rhyme between two unstressed final syllables, as in "hammer" and "carpenter".
	func isWeakRhyme(_ pair: LinePair) -> Bool {
		guard let first = pair.first.lastWord?.finalSyllable, let second = pair.second.lastWord?.finalSyllable else {
			return false
		}
		return !first.isStressed && !second.isStressed && soundsMatch(first, second)
	}

	/// A single rhyme with an extra syllable at the end of one word, as in "bend" and "ending".
	func isSemiRhyme(_ pair: LinePair) -> Bool {
		guard let first = pair.first.lastWord, let second = pair.second.lastWord else {
			return false
		}
		func rhymes(_ shorter: Word, _ longer: Word) -> Bool {
			guard let rhyme = shorter.perfectRhyme(syllablesFromEnd: 1) else { return false }
			return rhyme == longer.semirhymeStem
		}
		return rhymes(first, second) || rhymes(second, first)
	}

	/// The stressed vowels match, as in "shake" and "hate".
	func isAssonanceRhyme(_ pair: LinePair) -> Bool {
		guard let first = pair.first.lastWord?.stressedVowel, let second = pair.second.lastWord?.stressedVowel else {
			return false
		}
		return first == second
	}

	/// The consonants after the stressed vowel match, as in "rabies" and "robbers".
	/// Unlike a half rhyme, all of them must match, not just the last, and unlike a pararhyme, those before the stressed vowel don't count.
	func isConsonanceRhyme(_ pair: LinePair) -> Bool {
		guard let first = pair.first.lastWord?.consonantsAfterStressedVowel, let second = pair.second.lastWord?.consonantsAfterStressedVowel else {
			return false
		}
		// Words ending in their stressed vowel have no consonants to match.
		return !first.isEmpty && first == second
	}

	/// Whether the syllables' vowels and the consonants after them sound the same, whatever their stress.
	private func soundsMatch(_ first: Syllable, _ second: Syllable) -> Bool {
		func sounds(_ syllable: Syllable) -> [SpeechSound] {
			([syllable.nucleus.phoneme] + (syllable.coda?.phonemes ?? [])).map(\.sound)
		}
		return sounds(first) == sounds(second)
	}
	
	// Matching final consonants.
	func isHalfRhyme(_ pair: LinePair) -> Bool {
		guard let first = pair.first.lastWord?.consonants.last, let second = pair.second.lastWord?.consonants.last else {
			return false
		}
		return first == second
	}
	
	// All consonants match.
	func isParaRhyme(_ pair: LinePair) -> Bool {
		guard let first = pair.first.lastWord?.consonants, let second = pair.second.lastWord?.consonants else {
			return false
		}
		return first == second
	}
	
	// Matching initial consonants.
	func isAlliterationRhyme(_ pair: LinePair) -> Bool {
		guard let first = pair.first.lastWord?.consonants.first, let second = pair.second.lastWord?.consonants.first else {
			return false
		}
		return first == second
	}
}

