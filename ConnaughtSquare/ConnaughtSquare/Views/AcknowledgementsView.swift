//
//  AcknowledgementsView.swift
//  ConnaughtSquare
//
//  Created by Michael Scott on 06/12/2026.
//

import SwiftUI

/// Third-party material bundled with the app, with the notice its license requires.
///
/// The notices are reproduced here so that they ship inside the app itself, as Britfone's license requires of
/// substantial portions of it. Keep them in step with THIRD_PARTY_NOTICES.md at the root of the repo.
struct Acknowledgement: Identifiable {
	let name: String
	let usage: String
	let url: URL
	let notice: String

	var id: String { name }

	static let all: [Acknowledgement] = [britfone, generalUserGS]

	static let britfone = Acknowledgement(
		name: "Britfone",
		usage: "The pronunciations of the lines' last words, which make them rhyme, are mostly taken from Britfone, a British English pronunciation dictionary by Jose Llarena.",
		url: URL(string: "https://github.com/JoseLlarena/Britfone")!,
		notice: """
			Copyright (c) by 2017 Jose Llarena

			Permission is hereby granted, free of charge, to any person obtaining a copy of \
			this software and associated documentation files (the "Software"), to deal in \
			the Software without restriction, including without limitation the rights to \
			use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of \
			the Software, and to permit persons to whom the Software is furnished to do so, \
			subject to the following conditions:

			The above copyright notice and this permission notice shall be included in all \
			copies or substantial portions of the Software.

			THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR \
			IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS \
			FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR \
			COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER \
			IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN \
			CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.
			"""
	)

	static let generalUserGS = Acknowledgement(
		name: "GeneralUser GS",
		usage: "The instruments are played from the GeneralUser GS SoundFont bank by S. Christian Collins.",
		url: URL(string: "https://www.schristiancollins.com/generaluser.php")!,
		notice: """
			You may use GeneralUser GS without restriction for your own music creation, \
			private or commercial. This SoundFont bank is provided to the community free of \
			charge. Please feel free to use it in your software projects, and to modify the \
			SoundFont bank or its packaging to suit your needs.

			GeneralUser GS inherits the usage rights of the samples contained within, all of \
			which allow full use in music production, including the ability to make profit \
			from musical recordings created with GeneralUser GS.
			"""
	)
}

/// The app's license and the notices for the third-party material it bundles.
struct AcknowledgementsView: View {
	var body: some View {
		Form {
			Section("The Ballad of Connaught Square Player") {
				Text("Copyright © 2023–2026 Michael T. H. Scott. Released under the MIT License.")
			}
			ForEach(Acknowledgement.all) { acknowledgement in
				Section(acknowledgement.name) {
					Text(acknowledgement.usage)
					Link(acknowledgement.url.absoluteString, destination: acknowledgement.url)
					Text(acknowledgement.notice)
						.font(.caption)
						.foregroundStyle(.secondary)
						.textSelection(.enabled)
				}
			}
		}
		.formStyle(.grouped)
	}
}

#Preview("AcknowledgementsView") {
	AcknowledgementsView()
}
