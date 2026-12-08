//
//  SettingsTab.swift
//  ConnaughtSquare
//
//  Created by Michael Scott on 18/12/2023.
//

import SwiftUI

struct SettingsTab: View {
	@Environment(Ballad.self) var ballad
	@State private var isShowingSheet = false
	@State private var isShowingAcknowledgements = false
	
	func didDismiss() {
		// Handle the dismissing action.
	}

	var body: some View {
		VStack(spacing: 0) {
			Form {
				Section {
					SpeakersView()
				} header: {
					Text("Speakers")
						.font(.largeTitle)
				}
				MusicSettingsView()
				RecitationSettingsView()
				Section {
					TagOrderView()
				} header: {
					Text("Tags Order")
						.font(.largeTitle)
				}
				Section {
					TagListView()
				} header: {
					Text("Reorder Tags")
						.font(.largeTitle)
				}
				Section {
					VersionView()
					Button("Acknowledgements") {
						isShowingAcknowledgements = true
					}
				}
			}
		}
		.sheet(isPresented: $isShowingAcknowledgements) {
			NavigationStack {
				AcknowledgementsView()
					.navigationTitle("Acknowledgements")
					.toolbar {
						ToolbarItem(placement: .confirmationAction) {
							Button("Done") {
								isShowingAcknowledgements = false
							}
						}
					}
			}
		}
	}
}

#Preview("Settings", traits: .modifier(PreviewBallad()), .modifier(PreviewSpeakers()), .modifier(PreviewPerformance())) {
	SettingsTab()
}
