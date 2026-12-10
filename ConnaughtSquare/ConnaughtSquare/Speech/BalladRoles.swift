//
//  BalladRoles.swift
//  ConnaughtSquare
//
//  Created by Michael Scott on 10/12/2026.
//

import PerformanceSpeech

/// The roles that recite the ballad in turn: the enhanced downloads of Daniel and Arthur. Until
/// they're installed, other British English voices stand in.
///
/// The paces bring the voices to the same pace. Arthur speaks the same lines in about five sixths of
/// Daniel's time at any rate. Slowing the rate slows the voices much less than in proportion, 70%
/// making speech only about a sixth longer, so it takes about two thirds of Daniel's rate to bring
/// Arthur to his pace.
///
/// The standard volumes make the voices sound equally loud. Arthur's speech is about 4 dB quieter
/// than Daniel's, but peaks nearly as high, so Daniel is turned down rather than Arthur up, which
/// would distort him.
///
/// Both were measured on 11/11/2026 with the enhanced downloads, so they apply only while a role is
/// recited in its preferred voice.
extension RoleConfiguration {
    static let first = RoleConfiguration(name: "First", language: "en-GB", preferredVoiceNames: ["Daniel"],
                                         pace: 1, standardVolume: 0.63)

    static let second = RoleConfiguration(name: "Second", language: "en-GB", preferredVoiceNames: ["Arthur"],
                                          pace: 0.65, standardVolume: 1)

    /// The ballad's roles, in turn.
    static let ballad = [first, second]
}
