//
//  BalladScoreTests.swift
//  ConnaughtSquareTests
//
//  Created by Michael Scott on 10/12/2026.
//

import Testing
@testable import ConnaughtSquare
import PerformanceMusic

struct BalladScoreTests {

    /// A track of the programs' own instruments playing the stretches.
    private func track(_ programs: [InstrumentName], _ stretches: Stretch...) -> Track {
        Track(programs: programs, stretches: stretches)
    }

    /// A stretch between two times from the start.
    private func seconds(_ start: Double, _ end: Double, volume: Double = 1) -> Stretch {
        Stretch(start: .seconds(start), end: .seconds(end), volume: volume)
    }

    /// The score in the app's assets reads into the ballad's sections, as `Score.md` writes them.
    @Test func testBundledScore() {
        let score = BalladScore.bundled
        #expect(score.title == "The Ballad of Connaught Square")
        #expect(score.balladTitleRest == 2)
        #expect(score.introduction == Intermission(tracks: [track([.violin], seconds(2, 11)),
                                                             track([.viola], seconds(1, 12)),
                                                             track([.cello], seconds(0, 13))],
                                                    seconds: 15))
        #expect(score.cantoTitleRest == 2)
        #expect(score.canto == Intermission(tracks: [track([.violin, .viola, .cello], seconds(0, 11))], seconds: 12))
        #expect(score.stanza == Intermission(tracks: [track([.violin, .viola, .cello], seconds(0, 5))], seconds: 7))
        #expect(score.firstLine == Interlude(recitationStart: 1,
                                             tracks: [track([.violin, .cello], seconds(0, 1)),
                                                      track([.viola], seconds(0, 1), Stretch(start: .seconds(1), end: .afterRecitation(seconds: 1), volume: 0.9))]))
        #expect(score.line.recitationStart == 3)
        #expect(score.part == Interlude(recitationStart: 0.25,
                                        tracks: [Track(programs: [.viola], stretches: [Stretch(start: .seconds(0), end: .endOfRecitation, volume: 0.9)], continues: true)]))
    }

    /// Every section the ballad needs must be in the score.
    @Test func testMissingSectionThrows() throws {
        let markdown = """
            # Short

            ## Ballad

            ### Title

            - Rest: 0s–1s
            """
        let score = try Score(markdown: markdown, notes: .ballad)
        #expect(throws: ScoreError.self) {
            try BalladScore(score: score)
        }
    }

    /// The sections as a score read back as the same sections, so that the score arranged and
    /// warmed up is the one the performance plays.
    @Test func testScoreRoundTrips() throws {
        for score in [BalladScore.bundled, BalladScore.standard] {
            #expect(try BalladScore(score: score.score) == score)
        }
    }

    /// The score's instruments and note selections are those of its sections.
    @Test func testInstrumentsAndNoteSelections() {
        var score = BalladScore.standard
        #expect(score.score.instruments == Set([.violin, .viola, .cello].map(Instrument.init(program:))))
        #expect(score.score.noteSelections == [.ballad])
        let intersection = NoteSelection(patterns: NoteSelection.ballad.patterns, operations: [.intersection])
        score.part = Interlude(tracks: [Track(instruments: [Instrument(program: .flute)], notes: intersection,
                                              stretches: [Stretch(start: .seconds(0), end: .seconds(1))])])
        #expect(score.score.instruments.contains(Instrument(program: .flute)))
        #expect(score.score.noteSelections == [.ballad, intersection])
    }
}
