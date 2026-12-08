//
//  AcknowledgementsView.swift
//  ConnaughtSquare
//
//  Created by Michael Scott on 06/12/2026.
//

import SwiftUI

/// Third-party material bundled with the app, with the notice its license requires.
///
/// The notices are reproduced here so that they ship inside the app itself, as the CMU Pronouncing Dictionary's
/// license requires of binary redistributions. Keep them in step with THIRD_PARTY_NOTICES.md at the root of the repo.
struct Acknowledgement: Identifiable {
	let name: String
	let usage: String
	let url: URL
	let notice: String

	var id: String { name }

	static let all: [Acknowledgement] = [cmuPronouncingDictionary, generalUserGS]

	static let cmuPronouncingDictionary = Acknowledgement(
		name: "CMU Pronouncing Dictionary",
		usage: "The pronunciations in the lexicon are derived from the CMU Pronouncing Dictionary, with additions.",
		url: URL(string: "https://github.com/cmusphinx/cmudict")!,
		notice: """
			Copyright (C) 1993-2015 Carnegie Mellon University. All rights reserved.

			Redistribution and use in source and binary forms, with or without \
			modification, are permitted provided that the following conditions \
			are met:

			1. Redistributions of source code must retain the above copyright \
			notice, this list of conditions and the following disclaimer. \
			The contents of this file are deemed to be source code.

			2. Redistributions in binary form must reproduce the above copyright \
			notice, this list of conditions and the following disclaimer in \
			the documentation and/or other materials provided with the \
			distribution.

			This work was supported in part by funding from the Defense Advanced \
			Research Projects Agency, the Office of Naval Research and the National \
			Science Foundation of the United States of America, and by member \
			companies of the Carnegie Mellon Sphinx Speech Consortium. We acknowledge \
			the contributions of many volunteers to the expansion and improvement of \
			this dictionary.

			THIS SOFTWARE IS PROVIDED BY CARNEGIE MELLON UNIVERSITY ``AS IS'' AND \
			ANY EXPRESSED OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, \
			THE IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR \
			PURPOSE ARE DISCLAIMED.  IN NO EVENT SHALL CARNEGIE MELLON UNIVERSITY \
			NOR ITS EMPLOYEES BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, \
			SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT \
			LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES; LOSS OF USE, \
			DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND ON ANY \
			THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT \
			(INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE \
			OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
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
