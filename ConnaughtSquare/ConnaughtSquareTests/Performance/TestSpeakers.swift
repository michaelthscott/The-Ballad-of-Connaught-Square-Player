//
//  TestSpeakers.swift
//  ConnaughtSquareTests
//
//  Created by Michael Scott on 10/12/2026.
//

import AVFoundation
import PerformanceMusic
import PerformanceSpeech
@testable import ConnaughtSquare

extension Speakers {
    /// The installed voices, listed once for all the tests. Each listing queries the system's voice
    /// database, which on the simulator logs a burst of errors every time.
    private static let installedVoices = AVSpeechSynthesisVoice.speechVoices()

    /// Speakers for the roles, from the installed voices listed once for all the tests.
    static func cached(roles: [RoleConfiguration] = RoleConfiguration.ballad) -> Speakers {
        Speakers(roles: roles, installedVoices: installedVoices)
    }
}

extension Track {
    /// The programs' own instruments playing the stretches, selecting their notes as the ballad's music does.
    init(programs: [InstrumentName], stretches: [Stretch], continues: Bool = false) {
        self.init(instruments: programs.map(Instrument.init(program:)), notes: .ballad, stretches: stretches, continues: continues)
    }
}
