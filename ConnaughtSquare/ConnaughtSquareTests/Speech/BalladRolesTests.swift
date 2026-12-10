//
//  BalladRolesTests.swift
//  ConnaughtSquareTests
//
//  Created by Michael Scott on 10/12/2026.
//

import Testing
import AVFoundation
@testable import ConnaughtSquare
import PerformanceSpeech

/// The installed voices differ between machines, devices and OS versions, so these check the roles
/// and what follows from them rather than which voices recite them.
///
/// Listing the voices blocks on the accessibility framework, so the tests run on the main actor.
@MainActor
struct BalladRolesTests {

    /// Daniel recites the first role and Arthur the second, both in British English.
    @Test func testRoles() {
        #expect(RoleConfiguration.ballad.map(\.name) == ["First", "Second"])
        #expect(RoleConfiguration.ballad.map(\.preferredVoiceNames) == [["Daniel"], ["Arthur"]])
        #expect(RoleConfiguration.ballad.allSatisfy { $0.language == "en-GB" })
    }

    /// Arthur is slowed to Daniel's pace, and Daniel is turned down to Arthur's loudness.
    @Test func testPacesAndVolumes() {
        #expect(RoleConfiguration.first.pace == 1)
        #expect(RoleConfiguration.second.pace == 0.65)
        #expect(RoleConfiguration.first.standardVolume == 0.63)
        #expect(RoleConfiguration.second.standardVolume == 1)
    }

    /// The pace and standard volume apply only while a role is recited in its preferred voice, as
    /// they were measured for it.
    @Test func testPaceFollowsThePreferredVoice() {
        let speakers = Speakers.cached()
        for (role, configuration) in RoleConfiguration.ballad.enumerated() {
            let voice = speakers.speaker(forRole: role).voice
            let isPreferred = configuration.preferredVoiceNames.contains(Speakers.name(of: voice))
            #expect(speakers.pace(forRole: role) == (isPreferred ? configuration.pace : 1))
            #expect(speakers.volume(forRole: role) == (isPreferred ? configuration.standardVolume : 1))
        }
    }

    /// The first voice stands to the left and the second to the right.
    @Test func testPans() {
        let speakers = Speakers.cached()
        #expect(speakers.pan(forRole: 0) == -Speakers.stereoWidth)
        #expect(speakers.pan(forRole: 1) == Speakers.stereoWidth)
    }
}
