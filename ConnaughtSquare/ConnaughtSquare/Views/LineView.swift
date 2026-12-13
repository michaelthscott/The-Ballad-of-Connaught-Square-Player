//
//  LineView.swift
//  ConnaughtSquare
//
//  Created by Michael Scott on 30/11/2023.
//

import SwiftUI

struct LineView: View {
    let line: Line
    
    /// The inset of wrapped continuation rows, scaled with Dynamic Type.
    @ScaledMetric private var indent: CGFloat = 24
    /// The gap between words, roughly the width of a space in the body font.
    @ScaledMetric private var wordSpacing: CGFloat = 4

    private var text: String {
        line.recitedParts.map({ $0.quotedString }).joined(separator: " ")
    }

    var body: some View {
        // One Text per word so the layout can wrap with a hanging indent.
        let words = text.split(separator: " ").map(String.init)
        HangingIndentLayout(indent: indent, wordSpacing: wordSpacing) {
            ForEach(words.indices, id: \.self) { index in
                Text(words[index])
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(text)
    }
}

#Preview("Unrecited", traits: .modifier(PreviewBallad())) {
    @Previewable @Environment(Ballad.self) var ballad
	let line = ballad.lines.filter { line in
		line.numberOfParts == 3
	}.first!
	line.isRecited = false
	return LineView(line: line)
		.frame(width: 400.0)
}

#Preview("One part recited", traits: .modifier(PreviewBallad())) {
    @Previewable @Environment(Ballad.self) var ballad
	let line = ballad.lines.filter { line in
		line.numberOfParts == 3
	}.first!
	line.parts[0].isRecited = true
	return LineView(line: line)
		.frame(width: 400.0)
}

#Preview("Two parts recited", traits: .modifier(PreviewBallad())) {
    @Previewable @Environment(Ballad.self) var ballad
	let line = ballad.lines.filter { line in
		line.numberOfParts == 3
	}.first!
	line.parts[0].isRecited = true
	line.parts[1].isRecited = true
	return LineView(line: line)
		.frame(width: 400.0)
}

#Preview("Recited", traits: .modifier(PreviewBallad())) {
    @Previewable @Environment(Ballad.self) var ballad
    let line = ballad.lines.filter { line in
        line.numberOfParts == 3
    }.first!
	line.isRecited = true
    return LineView(line: line)
		.frame(width: 400.0)
}

#Preview("Hanging indent", traits: .modifier(PreviewBallad())) {
    @Previewable @Environment(Ballad.self) var ballad
    let line = ballad.lines.filter { line in
        line.string.count > 100
    }.first!
    line.isRecited = true
    return LineView(line: line)
        .frame(width: 400.0)
}
