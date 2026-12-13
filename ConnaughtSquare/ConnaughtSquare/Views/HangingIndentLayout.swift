//
//  HangingIndentLayout.swift
//  ConnaughtSquare
//
//  Created by Michael Scott on 13/12/2026.
//

import SwiftUI

/// A layout that flows its subviews (typically one `Text` per word) into rows
/// like wrapped text, with a hanging indent.
///
/// The first row starts at the leading edge; every continuation row starts
/// `indent` points in, so a long line that wraps is visibly one line.
struct HangingIndentLayout: Layout {
    /// The inset applied to every row after the first.
    var indent: CGFloat
    /// The horizontal gap between adjacent subviews in a row.
    var wordSpacing: CGFloat
    /// The vertical gap between rows.
    var lineSpacing: CGFloat = 0

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let placements = placements(maxWidth: proposal.width, subviews: subviews)
        let width = placements.map { $0.origin.x + $0.size.width }.max() ?? 0
        let height = placements.map { $0.origin.y + $0.size.height }.max() ?? 0
        return CGSize(width: width, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let placements = placements(maxWidth: bounds.width, subviews: subviews)
        for (subview, placement) in zip(subviews, placements) {
            subview.place(
                at: CGPoint(x: bounds.minX + placement.origin.x, y: bounds.minY + placement.origin.y),
                anchor: .topLeading,
                proposal: ProposedViewSize(placement.size)
            )
        }
    }

    /// Computes the frame of each subview, relative to the layout's origin.
    ///
    /// A subview moves to a new row when it would overflow `maxWidth`, unless
    /// it is the first in its row (so an over-long word still gets placed).
    /// A nil or infinite `maxWidth` keeps everything on one row.
    private func placements(maxWidth: CGFloat?, subviews: Subviews) -> [CGRect] {
        let limit = (maxWidth?.isFinite == true) ? maxWidth ?? .infinity : .infinity
        var placements: [CGRect] = []
        var rowStart = 0
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            let isFirstInRow = placements.count == rowStart
            let proposedX = isFirstInRow ? x : x + wordSpacing

            if !isFirstInRow && proposedX + size.width > limit {
                // Wrap: continuation rows begin at the hanging indent.
                y += rowHeight + lineSpacing
                x = indent
                rowHeight = 0
                rowStart = placements.count
                placements.append(CGRect(origin: CGPoint(x: x, y: y), size: size))
            } else {
                placements.append(CGRect(origin: CGPoint(x: proposedX, y: y), size: size))
            }
            x = placements[placements.count - 1].maxX
            rowHeight = max(rowHeight, size.height)
        }
        return placements
    }
}
