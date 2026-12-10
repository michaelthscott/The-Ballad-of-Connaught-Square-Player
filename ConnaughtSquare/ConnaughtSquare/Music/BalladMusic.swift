//
//  BalladMusic.swift
//  ConnaughtSquare
//
//  Created by Michael Scott on 10/12/2026.
//

import PerformanceMusic

extension NoteSelection {
    /// The ballad's music: patterns three wide from The Sash My Father Wore and The British
    /// Grenadiers, combined in every way, at the standard tempo. The patterns are made privately from
    /// the tunes by PerformanceKit's `performance-patterns` tool, and shipped as the `NotePatterns`
    /// data asset.
    static let ballad: NoteSelection = {
        do {
            return NoteSelection(patterns: try .asset(named: "NotePatterns"))
        } catch {
            fatalError("Failed to read the note patterns: \(error)")
        }
    }()
}
