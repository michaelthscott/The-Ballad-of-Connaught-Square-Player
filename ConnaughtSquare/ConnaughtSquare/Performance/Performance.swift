//
//  Performance.swift
//  ConnaughtSquare
//
//  Created by Michael Scott on 17/01/2024.
//

import Foundation
import os
import PerformanceMusic
import PerformanceSpeech
import PerformanceUtilities

private let logger = Logger(subsystem: Bundle.main.bundleIdentifier ?? "ConnaughtSquare", category: "Performance")

/// A performance of the ballad with musical accompaniment.
///
/// The performance runs as a single cancellable task on the main actor, performing one cue for each
/// part as the score notates it. Any intermission plays in full first. Then the part is recited on
/// the main actor once the cue reaches its recitation, while each instrument plays its stretches in
/// a child task off it, and the cue finishes when they're all done.
///
/// Pausing closes the sound bank's pause gate, which halts the accompaniment at its next note and
/// the recitation at its next part, and pauses the voice and the audio engine in place.
@MainActor @Observable final class Performance {
    enum PlaybackState {
        case stopped
        case playing
        case paused
    }

    var spokenPartCount: Int = 0
    /// Whether the ballad's title has been shown, which happens as the performance starts, before the introduction.
    private(set) var isTitleAnnounced = false
    /// How long the last performance's title stays cleared when the ballad is performed again.
    static let titleClearing: Duration = .seconds(1)
    /// The number of cantos whose titles have been shown, which happens as each canto's first
    /// stanza starts, before it's recited.
    private(set) var announcedCantoCount: Int = 0
    let ballad: Ballad
    let speakers: Speakers
    let score: BalladScore
    let arranger: Arranger
    /// What the melodies are composed with. Each performance of the ballad starts from a copy of
    /// it, so a seeded generator composes the same music every time.
    let randomNumberGenerator: any RandomNumberGenerator
    /// How the parts are declaimed. Each part is shaped as its cue is made, so a change takes
    /// effect from the next part.
    var style = DeclamationStyle.standard
    /// How loud the music is played, from 0 to 1, against the voices. It's heard at once, even
    /// mid-performance. Changes are made in order with the engine's, so the last one set is heard.
    var musicVolume: Float = 1 {
        didSet {
            let volume = musicVolume
            controlEngine { await $0.setVolume(volume) }
        }
    }
    private(set) var state: PlaybackState = .stopped

    private let speech: any SpeechSynthesizing
    private let soundBank: SoundBank
    private var performanceTask: Task<Void, Never>?
    /// The most recent change to the audio engine. Each change waits for the previous one, so the
    /// engine is paused, resumed and stopped in the order they were requested.
    private var engineControlTask: Task<Void, Never>?

    /// Creates a performance of the ballad as the score notates it.
    /// - Parameters:
    ///   - score: The score.
    ///   - ballad: The ballad.
    ///   - speakers: The voices for the roles. By default, a voice is chosen for each of the standard roles.
    ///   - soundBank: The sound bank to play on.
    ///   - speech: What recites the parts. By default, a speech synthesizer.
    ///   - randomNumberGenerator: What the melodies are composed with. By default, the system's.
    init(score: BalladScore = .bundled,
         ballad: Ballad = Ballad(),
         speakers: Speakers? = nil,
         soundBank: SoundBank = .shared,
         speech: (any SpeechSynthesizing)? = nil,
         randomNumberGenerator: any RandomNumberGenerator = SystemRandomNumberGenerator()) {
        self.score = score
        arranger = Arranger(score: score.score)
        self.ballad = ballad
        self.speakers = speakers ?? Speakers(roles: RoleConfiguration.ballad)
        self.soundBank = soundBank
        self.speech = speech ?? SpeechSynthesizer(warmUpText: "Connaught Square")
        self.randomNumberGenerator = randomNumberGenerator
    }

    /// Starts performing the ballad from the beginning, or resumes a paused performance.
    /// Does nothing if the performance is already playing.
    func play() {
        switch state {
        case .stopped:
            let clearsTitle = isTitleAnnounced
            ballad.isRecited = false
            spokenPartCount = 0
            isTitleAnnounced = false
            announcedCantoCount = 0
            soundBank.pauseGate.resume()
            state = .playing
            performanceTask = Task { [weak self] in
                await self?.run(clearingTitle: clearsTitle)
            }
        case .paused:
            resume()
        case .playing:
            break
        }
    }

    /// Pauses the performance in place. Does nothing unless the performance is playing.
    func pause() {
        guard state == .playing else { return }
        soundBank.pauseGate.pause()
        speech.pause()
        controlEngine { await $0.pauseEngine() }
        state = .paused
    }

    /// Resumes a paused performance from where it was paused. Does nothing unless the performance is paused.
    func resume() {
        guard state == .paused else { return }
        controlEngine { soundBank in
            do {
                try await soundBank.resumeEngine()
            } catch {
                logger.error("Couldn't resume the audio engine: \(String(describing: error))")
            }
        }
        speech.resume()
        soundBank.pauseGate.resume()
        state = .playing
    }

    /// Stops the performance, silencing the voices and the accompaniment.
    func stop() {
        performanceTask?.cancel()
        performanceTask = nil
        // Release anything waiting at the gate so that it can see it has been cancelled.
        soundBank.pauseGate.resume()
        speech.stop()
        controlEngine { await $0.stopEngine() }
        state = .stopped
    }

    /// Stops the performance and clears what it has shown — the title, the canto headings and the
    /// recited lines — as when the ballad is rearranged and the last performance no longer matches it.
    func reset() {
        stop()
        ballad.isRecited = false
        spokenPartCount = 0
        isTitleAnnounced = false
        announcedCantoCount = 0
    }

    /// Changes the audio engine after any earlier change has been made.
    private func controlEngine(_ change: @escaping @Sendable (SoundBank) async -> Void) {
        let previous = engineControlTask
        let soundBank = soundBank
        engineControlTask = Task {
            await previous?.value
            await change(soundBank)
        }
    }

    /// Performs the ballad from the beginning.
    /// - Parameter clearingTitle: Whether the last performance's title was showing, so it's left
    ///   cleared for a moment, while the performance gets ready, to be seen to go before it appears again.
    private func run(clearingTitle: Bool = false) async {
        let soundBank = soundBank
        async let titleCleared: Void = {
            if clearingTitle {
                try? await soundBank.pauseGate.sleep(for: Self.titleClearing)
            }
        }()
        // The accompaniment starts the engine itself, outside the queue of engine changes, so let
        // the last performance's stop take effect first; otherwise it could stop this one's engine.
        await engineControlTask?.value
        // Ready the voices while the introduction plays, so that none starts its first part stuttering.
        speech.warmUp(speakers.voices.map(\.voice))
        // Load every instrument before the introduction, so that none loads its preset while others
        // play. It's queued with the engine changes, so a stop meanwhile takes effect after it.
        let instruments = score.score.instruments
        controlEngine { soundBank in
            do {
                try await soundBank.warmUp(instruments)
            } catch {
                logger.error("Couldn't warm up the instruments: \(String(describing: error))")
            }
        }
        await engineControlTask?.value
        await titleCleared
        var events = EventsSequence(performance: self)
        // Where each instrument's melody stopped in the last part, for the next to carry on.
        var melodies: [String: Cycle<Note>] = [:]
        while !Task.isCancelled, let cue = events.next(continuing: melodies) {
            await soundBank.pauseGate.wait()
            guard !Task.isCancelled else { break }
            melodies = await perform(cue)
        }
        // A cancelled performance was stopped, and `stop()` has already tidied up — possibly
        // before a new performance started, which this mustn't disturb.
        guard !Task.isCancelled else { return }
        performanceTask = nil
        controlEngine { await $0.stopEngine() }
        state = .stopped
    }

    /// Performs one cue, returning when the recitation and every instrument have finished.
    /// - Returns: Where each instrument's melody stopped, not counting the intermission's.
    private func perform(_ cue: Cue) async -> [String: Cycle<Note>] {
        logger.debug("\(cue.description)")
        let soundBank = soundBank
        // Show the ballad's title as the performance starts, and rest after it as the score says
        // before the introduction. Time paused doesn't count towards a rest.
        if cue.beginsBallad {
            isTitleAnnounced = true
            if cue.balladTitleRest > .zero {
                try? await soundBank.pauseGate.sleep(for: cue.balladTitleRest)
                guard !Task.isCancelled else { return [:] }
            }
        }
        await EventPlayer.playIntermission(cue.intermission, lasting: cue.intermissionLength, on: soundBank)
        guard !Task.isCancelled else { return [:] }
        // Show the canto's title before its first stanza is recited, and rest after it as the
        // score says before the stanza's music comes in.
        if let cantoIndex = cue.cantoIndex {
            announcedCantoCount = max(announcedCantoCount, cantoIndex + 1)
            if cue.cantoTitleRest > .zero {
                try? await soundBank.pauseGate.sleep(for: cue.cantoTitleRest)
                guard !Task.isCancelled else { return [:] }
            }
        }
        // The recitation is a task of its own, so that instruments playing until it finishes can wait
        // for it. It runs on the main actor, as this does. Time paused doesn't count towards its start.
        let part = cue.part
        let declamation = cue.declamation
        let speaker = cue.speaker
        let pace = cue.pace
        let pan = cue.pan
        let volume = cue.volume
        let recitationStart = cue.recitationStart
        let recitation = Task {
            try? await soundBank.pauseGate.sleep(for: recitationStart)
            await soundBank.pauseGate.wait()
            guard !Task.isCancelled else { return }
            await self.recite(part, as: declamation, by: speaker, pace: pace, at: pan, volume: volume)
        }
        // The events are `Sendable`, so they play off the main actor while the part — which isn't —
        // is recited on it. Take them out of the cue first, so the child task doesn't capture its part.
        let events = cue.events
        async let melodies = EventPlayer.play(events, on: soundBank, alongside: recitation)
        await withTaskCancellationHandler {
            await recitation.value
        } onCancel: {
            recitation.cancel()
        }
        return await melodies
    }

    /// Recites the part as its declamation shapes it, in the speaker's voice at the role's pace, from
    /// where the speaker stands in stereo and as loud as the speaker's role is played.
    ///
    /// The part is marked as recited before speech begins so that the text appears as it is spoken.
    private func recite(_ part: Part, as declamation: Declamation, by speaker: Speaker, pace: Float, at pan: Float, volume: Float) async {
        part.isRecited = true
        spokenPartCount += 1
        await speech.speak(declamation, in: speaker.voice, pace: pace, pan: pan, volume: volume)
    }
}
