//
//  TagSortOrder.swift
//  ConnaughtSquare
//
//  Created by Michael Scott on 24/10/2023.
//

import Foundation

// Used to specify ways of ordering tags.
enum TagSortOrder: String, Codable, CaseIterable, Identifiable, CustomStringConvertible {
    case ascending = "Ascending"
    case descending = "Descending"
    case random = "Random"

    var id: Self { self }
    var description: String { rawValue }
}
