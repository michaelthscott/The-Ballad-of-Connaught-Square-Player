//
//  TagListView.swift
//  ConnaughtSquare
//
//  Created by Michael Scott on 04/01/2024.
//

import SwiftUI
import PerformanceUtilities

struct TagListView: View {
	@Environment(Ballad.self) var ballad
	@Environment(Performance.self) var performance
	/// The direction the tags are sorted by count, or `nil` when they've been dragged or shuffled into an order of their own.
	@State private var countOrder: TagSortOrder?

	var body: some View {
		VStack {
			List {
				Section {
					// Use the elements array: `WeightedSet`'s `==` ignores order, so SwiftUI wouldn't redraw a reordered set.
					ForEach(ballad.tags.ordering.elements) { tag in
						HStack {
							Text(tag.name)
							Spacer()
							Text(String(tag.weight))
						}
					}
					.onMove { source, destination in
						ballad.tags.move(fromOffsets: source, toOffset: destination)
						countOrder = nil
					}
				} header: {
					header
				}
			}
			.onChange(of: ballad.tags.description) {
				ballad.sortLines()
				// The last performance's cantos no longer match the new order, so clear it rather than leave its headings behind.
				performance.reset()
			}
			.listStyle(.automatic)
		}
	}

	/// Column headings, with buttons to shuffle the tags or sort them by count.
	private var header: some View {
		HStack {
			Text("Tag")
			Spacer()
			Button {
				ballad.tags.orderTags(with: .random)
				countOrder = nil
			} label: {
				Label("Random", systemImage: "shuffle")
			}
			Button {
				// Heaviest first to begin with, then each tap flips the direction.
				let order: TagSortOrder = countOrder == .descending ? .ascending : .descending
				ballad.tags.orderTags(with: order)
				countOrder = order
			} label: {
				HStack(spacing: 4) {
					Text("Count")
					if let countOrder {
						Image(systemName: countOrder == .ascending ? "chevron.up" : "chevron.down")
					}
				}
			}
			.accessibilityLabel("Sort by count")
			.accessibilityValue(countOrder?.description ?? "")
		}
		.buttonStyle(.borderless)
	}
}

#Preview("TagListView", traits: .modifier(PreviewBallad()), .modifier(PreviewPerformance())) {
    TagListView()
}
