//
//  Ballad.swift
//  ConnaughtSquare
//
//  Created by Michael Scott on 06/10/2023.
//

import Foundation
import PerformanceUtilities

/*
 ABAB or ABCB
 Quatrains
 Repetition of lines.
 Iambic tetrameter or iambic triameter.
 Foot is two syllables, one stressed the other unstressed.
 Iamb is unstressed then stressed.
 ˘ ¯
 First and third lines have eight syllables.
 Second and fourth have six syllables.
 */

/// A collection of lines arranged in ballad form and ordered by linguistic tags and rhymes.
@Observable final class Ballad {
    /// The base collection of lines, initially in archived order. They can be reordered by linguistic tag and/or rhyme.
    var lines: [Line]
    /// The linguistic tags, initially ordered by how often they appear in the lines. They can be reordered by the user.
	var tags: LinguisticTagOrder

    /// Create a ballad with the Lines asset, ordering the tags by how often they appear in its lines.
    convenience init() {
        do {
            let lines: [Line] = try decodeAsset("Lines", from: Bundle.main)
            self.init(lines: lines, tags: LinguisticTagOrder(lines: lines))
        } catch {
            fatalError("Failed to decode the ballad: \(error)")
        }
    }
    
    /// Create a ballad with the specified lines and an ordered linguistic tags.
    /// - Parameters:
    ///   - lines: The lines.
    ///   - tags: The ordered linguistic tags.
	init(lines: [Line] = [], tags: LinguisticTagOrder = LinguisticTagOrder(tags: [])) {
        self.lines = lines
        self.tags = tags
		sortLines()
    }
	
	var title: String {
		"The Ballad of Connaught Square"
	}
	
	/// All the parts of the ballad.
	var parts: [Part] {
		var array: [Part] = []
		for canto in cantos {
			for stanza in canto.stanzas {
				for line in stanza.lines {
					for part in line.parts {
						array.append(part)
					}
				}
			}
		}
		return array
	}
	
    /// A ballad is divided into cantos.  Each canto contains all the stanzas that start with a particular linguistic tag. The parts are ordered according to the ordering of the linguistic tags.
    /// Note that this is dependent on the ordering of the lingustic tags, when they change the ordering of the parts will change.
    /// Stanzas starting with a tag that isn't in the ordering follow in cantos of their own, in the order they first appear.
	var cantos: [Canto] {
		let numberOfLines = 4
        let stanzas = stride(from: 0, to: lines.count, by: numberOfLines).map { startIndex in
			let endIndex = min(startIndex + numberOfLines, lines.count)
			let slice = lines[startIndex..<endIndex]
			return Stanza(lines: slice)
		}
		// Group the stanzas by the tag their first line starts with. A stanza with no tags counts as other words.
		var stanzasByTag: [LinguisticTag: [Stanza]] = [:]
		var tagsInOrderOfAppearance: [LinguisticTag] = []
		for stanza in stanzas {
			let tag = stanza.lines.first?.tags.first ?? .otherWord
			if stanzasByTag[tag] == nil {
				tagsInOrderOfAppearance.append(tag)
			}
			stanzasByTag[tag, default: []].append(stanza)
		}
		// Tags missing from the ordering come after the others, so that no stanza is left out.
		let orderedTags = tags.map { $0.rawValue }
		let cantoTags = orderedTags + tagsInOrderOfAppearance.filter { !orderedTags.contains($0) }
		var newCantos: [Canto] = []
		for tag in cantoTags {
			guard let stanzasStartingWithTag = stanzasByTag[tag] else { continue }
			newCantos.append(Canto(tag: tag, stanzas: stanzasStartingWithTag, number: newCantos.count + 1))
		}
		return newCantos
    }
	
	/// Whether the ballad has been recited.
	/// Note that this means that at least one canto has been recited.
	var isRecited: Bool {
		get {
			for canto in cantos {
				if canto.isRecited {
					return true
				}
			}
			return false
		}
		set {
			for canto in cantos {
				canto.isRecited = newValue
			}
		}
	}
	/// The cantos which have been recited.
	var recitedCantos: [Canto] {
		cantos.filter { $0.isRecited }
	}
	
    /// The lines are sorted first by comparing their tags and then by selecting available rhymes.
    func sortLines() {
        lines = linesSortedByTags(tags)
        lines = linesSortedByRhyme()
    }
	
	/// Sorts the lines using the specified tag order.
	/// - Parameter linguisticTagOrder: The tag order.
	/// - Returns: The sorted lines.
	func linesSortedByTags(_ linguisticTagOrder: LinguisticTagOrder) -> [Line] {
		let positions = linguisticTagOrder.positions
		return lines.sorted(by: { lhs, rhs in
			LinguisticTagOrder.areOrdered(lhs.tags, rhs.tags, positions: positions)
		})
	}
	
	/// Sorts the lines so that they rhyme as much as possible.
	/// - Returns: The sorted lines.
	func linesSortedByRhyme() -> [Line] {
		var unused = UnusedLines(rhymes: lines.map(\.rhyme))
		var sorted: [Line] = []
		sorted.reserveCapacity(lines.count)
		/// Moves the line at the index to the sorted lines, returning its rhyme.
		func use(_ index: Int) -> Rhyme? {
			sorted.append(lines[index])
			unused.use(index)
			return unused.rhymes[index]
		}
		var firstRhyme: Rhyme? = nil
		var secondRhyme: Rhyme? = nil
		// Each pass places up to four lines, ABAB: the second line avoids the first line's rhyme,
		// and the third and fourth lines prefer the first and second lines' rhymes.
		while true {
			// First line.
			if let nextIndex = unused.firstIndex() {
				firstRhyme = use(nextIndex)
			}
			// Second line
			if let nextIndex = unused.firstIndex(avoiding: firstRhyme) {
				secondRhyme = use(nextIndex)
			}
			if unused.isEmpty {
				break
			}
			// Third line
			if let nextIndex = unused.firstIndex(preferring: firstRhyme) {
				_ = use(nextIndex)
			}
			if unused.isEmpty {
				break
			}
			// Fourth line
			if let nextIndex = unused.firstIndex(preferring: secondRhyme) {
				_ = use(nextIndex)
			}
			if unused.isEmpty {
				break
			}
		}
		return sorted
	}
}

/// The lines that ``Ballad/linesSortedByRhyme()`` hasn't placed yet, by index.
/// It finds the next line, with or without a particular rhyme, without searching all the lines each time,
/// as each search would otherwise start again from the first line.
private struct UnusedLines {
	/// The rhyme of each line.
	let rhymes: [Rhyme?]
	private var isUnused: [Bool]
	private var unusedCount: Int
	/// No unused line comes before this index.
	private var earliest = 0
	/// The indices of the lines with each rhyme, in order.
	private let indicesByRhyme: [Rhyme: [Int]]
	/// For each rhyme, no unused line with that rhyme comes before this position in its indices.
	private var earliestByRhyme: [Rhyme: Int] = [:]

	init(rhymes: [Rhyme?]) {
		self.rhymes = rhymes
		isUnused = Array(repeating: true, count: rhymes.count)
		unusedCount = rhymes.count
		var indicesByRhyme: [Rhyme: [Int]] = [:]
		for (index, rhyme) in rhymes.enumerated() {
			if let rhyme {
				indicesByRhyme[rhyme, default: []].append(index)
			}
		}
		self.indicesByRhyme = indicesByRhyme
	}

	var isEmpty: Bool {
		unusedCount == 0
	}

	mutating func use(_ index: Int) {
		isUnused[index] = false
		unusedCount -= 1
	}

	/// The first unused line.
	mutating func firstIndex() -> Int? {
		while earliest < isUnused.count && !isUnused[earliest] {
			earliest += 1
		}
		return earliest < isUnused.count ? earliest : nil
	}

	/// The first unused line with the rhyme, or else the first unused line.
	mutating func firstIndex(preferring rhyme: Rhyme?) -> Int? {
		guard let rhyme, let indices = indicesByRhyme[rhyme] else {
			return firstIndex()
		}
		var position = earliestByRhyme[rhyme, default: 0]
		while position < indices.count && !isUnused[indices[position]] {
			position += 1
		}
		earliestByRhyme[rhyme] = position
		return position < indices.count ? indices[position] : firstIndex()
	}

	/// The first unused line without the rhyme, or else the first unused line.
	/// Lines that don't rhyme at all count as being without it.
	mutating func firstIndex(avoiding rhyme: Rhyme?) -> Int? {
		guard let rhyme, let first = firstIndex() else {
			return firstIndex()
		}
		// Usually the first unused line already has a different rhyme, so this rarely goes far.
		for index in first..<isUnused.count where isUnused[index] && rhymes[index] != rhyme {
			return index
		}
		return first
	}
}
