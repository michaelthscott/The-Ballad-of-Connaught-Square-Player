//
//  PerformanceTests.swift
//  ConnaughtSquareTests
//
//  Created by Michael Scott on 30/03/2025.
//

import Testing
@testable import ConnaughtSquare
import PerformanceMusic
import PerformanceSpeech
import PerformanceTestSupport

@MainActor
struct PerformanceTests {

    @Test func testPerformance() async throws {
        let performance = Performance(score: .standard, ballad: Ballad(), speakers: Speakers.cached())
        var events = EventsSequence(performance: performance)
        let firstCue = events.next()
        let cue = try #require(firstCue)
        #expect(cue.intermission.isEmpty == false)
    }

    /// By default the performance follows the bundled score, with a voice for each of the ballad's roles.
    @Test func testDefaultScore() async throws {
        let performance = Performance(ballad: Ballad(lines: []))
        #expect(performance.score == BalladScore.bundled)
        #expect(performance.speakers.roles == RoleConfiguration.ballad.map(\.name))
    }

    @Test func testEvents() async throws {
        let performance = Performance(score: .standard, ballad: Ballad(), speakers: Speakers.cached())
        var arranger = performance.arranger
        let events = arranger.events(for: BalladScore.standard.line, partDuration: .seconds(1))
        #expect(events.map(\.instrument.program) == [.violin, .viola, .cello])
    }

    /// A performance on a sound bank of its own, so pausing it doesn't pause other tests' notes.
    private func makePerformance() throws -> Performance {
        Performance(score: .standard, ballad: Ballad(), speakers: Speakers.cached(), soundBank: try SoundBank())
    }

    @Test func testInitialState() async throws {
        let performance = try makePerformance()
        #expect(performance.state == .stopped)
        #expect(performance.musicVolume == 1)
    }

    /// The music's volume is set on the sound bank, the last change winning when several are made at once.
    @Test func testMusicVolumeIsSetOnTheSoundBank() async throws {
        let soundBank = try SoundBank()
        let performance = Performance(score: .standard, ballad: Ballad(), speakers: Speakers.cached(), soundBank: soundBank)
        performance.musicVolume = 0.2
        performance.musicVolume = 0.6
        performance.musicVolume = 0.45
        for _ in 0..<100 where await soundBank.volume != 0.45 {
            try await Task.sleep(for: .milliseconds(10))
        }
        #expect(await soundBank.volume == 0.45)
    }

    @Test func testPlayPauseResumeStop() async throws {
        let performance = try makePerformance()
        performance.play()
        #expect(performance.state == .playing)
        performance.pause()
        #expect(performance.state == .paused)
        performance.play()
        #expect(performance.state == .playing)
        performance.stop()
        #expect(performance.state == .stopped)
    }

    @Test func testStopWhilePaused() async throws {
        let performance = try makePerformance()
        performance.play()
        performance.pause()
        performance.stop()
        #expect(performance.state == .stopped)
    }

    @Test func testPauseAndResumeWhileStopped() async throws {
        let performance = try makePerformance()
        performance.pause()
        #expect(performance.state == .stopped)
        performance.resume()
        #expect(performance.state == .stopped)
    }

    @Test func testPlayClearsRecitedParts() async throws {
        let performance = try makePerformance()
        performance.ballad.isRecited = true
        performance.play()
        performance.stop()
        #expect(performance.ballad.isRecited == false)
    }

    /// Resetting stops the performance and clears everything it has shown, so no canto headings are left without their lines.
    @Test func testResetClearsWhatThePerformanceShowed() async throws {
        let performance = try makePerformance()
        performance.play()
        #expect(try await waitUntil { performance.isTitleAnnounced })
        performance.stop()
        performance.ballad.isRecited = true
        performance.reset()
        #expect(performance.state == .stopped)
        #expect(!performance.isTitleAnnounced)
        #expect(performance.announcedCantoCount == 0)
        #expect(performance.spokenPartCount == 0)
        #expect(performance.ballad.isRecited == false)
    }

    /// Resetting a playing performance stops it.
    @Test func testResetWhilePlayingStops() async throws {
        let performance = try makePerformance()
        performance.play()
        performance.reset()
        #expect(performance.state == .stopped)
    }

    /// Waits until the condition holds, checking every 50ms, or until the time runs out.
    /// - Returns: Whether the condition held.
    private func waitUntil(within limit: Duration = .seconds(5), _ condition: () -> Bool) async throws -> Bool {
        let deadline = ContinuousClock.now + limit
        while !condition() {
            guard ContinuousClock.now < deadline else { return false }
            try await Task.sleep(for: .milliseconds(50))
        }
        return true
    }

    /// The ballad's title shows as the performance starts, and performing again after stopping clears
    /// it for a moment before it shows again.
    @Test func testPlayAgainClearsTheTitle() async throws {
        let clock = ManualClock()
        let performance = Performance(score: .standard, ballad: Ballad(), speakers: Speakers.cached(), soundBank: try SoundBank(clock: clock))
        performance.play()
        #expect(try await waitUntil { performance.isTitleAnnounced })
        performance.stop()
        #expect(performance.isTitleAnnounced)
        performance.play()
        #expect(!performance.isTitleAnnounced)
        // The title stays cleared until the clock has moved on by the clearing time.
        await clock.advance(by: Performance.titleClearing / 2)
        #expect(!performance.isTitleAnnounced)
        await clock.advance(by: Performance.titleClearing / 2)
        #expect(try await waitUntil { performance.isTitleAnnounced })
        performance.stop()
    }

    /// A performance stops by itself once it has recited every part.
    @Test func testPerformanceFinishes() async throws {
        let performance = Performance(score: .standard, ballad: Ballad(lines: []), speakers: Speakers.cached(), soundBank: try SoundBank())
        performance.play()
        #expect(performance.state == .playing)
        for _ in 0..<100 where performance.state == .playing {
            try await Task.sleep(for: .milliseconds(10))
        }
        #expect(performance.state == .stopped)
    }

}
