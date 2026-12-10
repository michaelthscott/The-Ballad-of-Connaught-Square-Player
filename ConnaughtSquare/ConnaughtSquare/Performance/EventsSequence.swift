//
//  EventsSequence.swift
//  ConnaughtSquare
//
//  Created by Michael Scott on 10/04/2025.
//

import Foundation
import PerformanceMusic
import PerformanceSpeech
import PerformanceUtilities

/// Everything performed for one part of the ballad: any intermission played before it, when the
/// part starts being recited, what the instruments play around it, and the part and the speaker
/// who recites it.
struct Cue {
    /// Played in full before the rest of the cue starts.
    let intermission: [Event]
    /// The length of the intermission, which lasts at least as long as its events.
    let intermissionLength: Duration
    /// From the start of the cue to the start of the recitation.
    let recitationStart: Duration
    let events: [Event]
    let part: Part
    /// The part as it's to be recited, its pitch centred on the note its music plays most often.
    let declamation: Declamation
    let speaker: Speaker
    /// What the speaker's rate is multiplied by, so that the voices recite at the same pace.
    var pace: Float = 1
    /// Where the speaker stands in stereo, from -1 on the left to 1 on the right.
    var pan: Float = 0
    /// How loud the speaker's role is played, from 0 to 1.
    var volume: Float = 1
    /// Whether the part begins the ballad, so its title appears before anything else, even the intermission.
    var beginsBallad = false
    /// The rest after the ballad's title appears, before the intermission.
    var balladTitleRest: Duration = .zero
    /// The index of the canto the part begins, or `nil` if it doesn't begin a canto.
    var cantoIndex: Int? = nil
    /// The rest after the canto's title appears, before the rest of the cue starts.
    var cantoTitleRest: Duration = .zero
}

extension Cue: CustomStringConvertible {
    var description: String {
        "intermission(\(intermissionLength)): \(intermission.map(\.description).joined(separator: "; ")); \(events.map(\.description).joined(separator: "; ")); speak(\(speaker.name) at \(recitationStart), pan \(pan):\(part.string))"
    }
}

/// Produces the cues that make up a performance, one cue per part of the ballad, as the score notates them.
///
/// This is main-actor isolated because it reads the ballad and the speakers, so it can't conform
/// to `IteratorProtocol`; the performance drives it by calling `next()` directly.
@MainActor
struct EventsSequence {
    let performance: Performance
    var balladCursorSequence: BalladCursorSequence
    /// The voices' turns start afresh with each sequence, and so with each performance.
    private var voiceTurns: VoiceTurns
    /// The melodies are composed with a copy of the performance's random number generator, so a
    /// seeded generator composes the same music for every sequence of the performance.
    private var generator: AnyRandomNumberGenerator
    /// The melodies are arranged with a copy of the performance's arranger, so the composers' initial
    /// notes start afresh with each sequence too.
    private var arranger: Arranger

    init(performance: Performance) {
        self.performance = performance
        balladCursorSequence = BalladCursorSequence(ballad: performance.ballad)
        voiceTurns = VoiceTurns(notation: VoiceNotation(roles: performance.speakers.roles))
        generator = AnyRandomNumberGenerator(performance.randomNumberGenerator)
        arranger = performance.arranger
    }

    /// The cue for the next part of the ballad, or `nil` once every part has been recited.
    /// - Parameter melodies: Where each instrument's melody stopped in the part before, for the
    ///   instruments that continue theirs. An intermission starts them all afresh.
    mutating func next(continuing melodies: [String: Cycle<Note>] = [:]) -> Cue? {
        guard let part = balladCursorSequence.currentPart else { return nil }
        let intermission = currentIntermission
        let interlude = currentInterlude
        let role = voiceTurns.nextRole()
        let isStartOfBallad = balladCursorSequence.isStartOfBallad
        let isStartOfCanto = balladCursorSequence.isStartOfCanto
        var intermissionEvents: [Event] = []
        if let intermission {
            intermissionEvents = arranger.events(for: intermission.interlude, partDuration: .zero, using: &generator)
        }
        // The music is composed to last about as long as the part is expected to take to recite, and
        // the recitation's pitch then centres on the note the music plays most often.
        var declamation = Declamation(string: part.string,
                                      pronunciations: part.pronunciations,
                                      position: balladCursorSequence.remainingParts == 0 ? .end : .caesura,
                                      style: performance.style)
        let events = arranger.events(for: interlude, partDuration: declamation.expectedDuration,
                                     continuing: intermission == nil ? melodies : [:], using: &generator)
        declamation.baseline = Declamation.baseline(for: events)
        let cue = Cue(intermission: intermissionEvents,
                      intermissionLength: .seconds(intermission?.seconds ?? 0),
                      recitationStart: .seconds(interlude.recitationStart),
                      events: events,
                      part: part,
                      declamation: declamation,
                      speaker: performance.speakers.speaker(forRole: role),
                      pace: performance.speakers.pace(forRole: role),
                      pan: performance.speakers.pan(forRole: role),
                      volume: performance.speakers.volume(forRole: role),
                      beginsBallad: isStartOfBallad,
                      balladTitleRest: isStartOfBallad ? .seconds(performance.score.balladTitleRest) : .zero,
                      cantoIndex: isStartOfCanto ? balladCursorSequence.cursor?.cantoIndex : nil,
                      cantoTitleRest: isStartOfCanto ? .seconds(performance.score.cantoTitleRest) : .zero)
        _ = balladCursorSequence.next()
        return cue
    }

    /// The introduction before the ballad, or the intermission after the canto or stanza that ends
    /// before the current part, the canto's taking the place of the stanza's,
    /// or `nil` if the part doesn't begin a stanza.
    private var currentIntermission: Intermission? {
        let score = performance.score
        if balladCursorSequence.isStartOfBallad {
            return score.introduction
        } else if balladCursorSequence.isStartOfCanto {
            return score.canto
        } else if balladCursorSequence.isStartOfStanza {
            return score.stanza
        } else {
            return nil
        }
    }

    /// The interlude that opens the current part: the stanza's first line's if it begins a stanza,
    /// the line's if it begins a later line, otherwise the part's.
    private var currentInterlude: Interlude {
        let score = performance.score
        if balladCursorSequence.isStartOfStanza {
            return score.firstLine
        } else if balladCursorSequence.isStartOfLine {
            return score.line
        } else {
            return score.part
        }
    }
}
