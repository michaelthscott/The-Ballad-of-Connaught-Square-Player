//
//  BalladScore.swift
//  ConnaughtSquare
//
//  Created by Michael Scott on 10/12/2026.
//

import Foundation
import PerformanceMusic

/// The sections of the score the performance of the ballad plays: the introduction played before
/// the ballad, the short intermissions played between its cantos and between its stanzas, and the
/// interludes that open each line and part, played every time one begins.
///
/// Where one canto ends and the next begins, only the canto intermission is played, not the stanza
/// intermission as well. Nothing is played after the last canto. After the introduction or an
/// intermission, the stanza's first line has an interlude of its own. The ballad's title appears
/// as the performance starts, before the introduction, and each canto's title after any
/// intermission before it, each followed by its rest.
///
/// The sections are looked up once, so that a score missing one fails as the performance is made
/// rather than part-way through.
struct BalladScore: Sendable, Equatable {
    var title: String
    /// The seconds of rest after the ballad's title appears, before the introduction.
    var balladTitleRest: Double = 0
    /// Played before the ballad.
    var introduction: Intermission
    /// Played after each canto, before the next.
    var canto: Intermission
    /// The seconds of rest after each canto's title appears, before its first stanza's music comes in.
    var cantoTitleRest: Double = 0
    /// Played after each stanza, before the next in the same canto.
    var stanza: Intermission
    /// Opens the first part of the first line of each stanza, after the introduction or an intermission.
    var firstLine: Interlude
    /// Opens the first part of each later line of a stanza.
    var line: Interlude
    /// The interlude before each later part of a line.
    var part: Interlude

    init(title: String,
         balladTitleRest: Double = 0,
         introduction: Intermission,
         canto: Intermission,
         cantoTitleRest: Double = 0,
         stanza: Intermission,
         firstLine: Interlude,
         line: Interlude,
         part: Interlude) {
        self.title = title
        self.balladTitleRest = balladTitleRest
        self.introduction = introduction
        self.canto = canto
        self.cantoTitleRest = cantoTitleRest
        self.stanza = stanza
        self.firstLine = firstLine
        self.line = line
        self.part = part
    }

    /// The score's sections for the ballad.
    /// - Throws: A `ScoreError` if a section is missing, or recited where it shouldn't be, or not where it should.
    init(score: Score) throws {
        title = score.title
        balladTitleRest = try score.intermission("Ballad", "Title").seconds
        introduction = try score.intermission("Ballad", "Introduction")
        cantoTitleRest = try score.intermission("Canto", "Title").seconds
        canto = try score.intermission("Canto", "Intermission")
        firstLine = try score.interlude("Stanza", "First line")
        line = try score.interlude("Stanza", "Later line")
        stanza = try score.intermission("Stanza", "Intermission")
        part = try score.interlude("Line", "Later parts")
    }

    /// The score in the app's assets.
    static let bundled: BalladScore = {
        do {
            return try BalladScore(score: .asset(notes: .ballad))
        } catch {
            fatalError("Failed to read the score: \(error)")
        }
    }()

    /// The sections as a score, as the score in the app's assets names them, for arranging and
    /// loading their instruments.
    var score: Score {
        Score(title: title, sections: [
            ScoreSection(name: "Ballad", sections: [
                ScoreSection(name: "Title", rest: balladTitleRest),
                ScoreSection(name: "Introduction", tracks: introduction.tracks, rest: introduction.seconds),
            ]),
            ScoreSection(name: "Canto", sections: [
                ScoreSection(name: "Title", rest: cantoTitleRest),
                ScoreSection(name: "Intermission", tracks: canto.tracks, rest: canto.seconds),
            ]),
            ScoreSection(name: "Stanza", sections: [
                ScoreSection(name: "First line", tracks: firstLine.tracks, recitationStart: firstLine.recitationStart),
                ScoreSection(name: "Later line", tracks: line.tracks, recitationStart: line.recitationStart),
                ScoreSection(name: "Intermission", tracks: stanza.tracks, rest: stanza.seconds),
            ]),
            ScoreSection(name: "Line", sections: [
                ScoreSection(name: "Later parts", tracks: part.tracks, recitationStart: part.recitationStart),
            ]),
        ])
    }

    /// Every intermission in the score, introduction first.
    var intermissions: [Intermission] {
        [introduction, canto, stanza]
    }

    /// Every interlude in the score, the stanza's first line's first.
    var interludes: [Interlude] {
        [firstLine, line, part]
    }
}

// MARK: - The standard score

extension BalladScore {
    /// The score as the performance was first written: the string trio, followed by a second's rest,
    /// introduces the ballad and comes between its cantos and stanzas, and opens each later line of a
    /// stanza, before its first part is recited.
    static let standard = BalladScore(title: "The Ballad of Connaught Square",
                                      introduction: Intermission(tracks: [.stringTrio(seconds: 13)], seconds: 14),
                                      canto: Intermission(tracks: [.stringTrio(seconds: 11)], seconds: 12),
                                      stanza: Intermission(tracks: [.stringTrio(seconds: 7)], seconds: 8),
                                      firstLine: Interlude(),
                                      line: Interlude(recitationStart: 6, tracks: [.stringTrio(seconds: 5)]),
                                      part: Interlude(recitationStart: 1))
}

private extension Track {
    /// The violin, viola and cello play from the start for the seconds.
    static func stringTrio(seconds: Double) -> Track {
        Track(instruments: [.violin, .viola, .cello].map(Instrument.init(program:)),
              notes: .ballad,
              stretches: [Stretch(start: .seconds(0), end: .seconds(seconds))])
    }
}
