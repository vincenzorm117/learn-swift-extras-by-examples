// 019: AttributedString
//
// An AttributedString is text where parts can carry attributes: a link, bold
// or italic, a language. It is how styled text moves between Foundation and
// the UI frameworks. It can be built in code or read from Markdown. Fonts and
// colours come from SwiftUI or AppKit; Foundation's own attributes are shown
// here.
//
// Run: ./run 19

import Foundation

var text = AttributedString("Read the guide today.")

// Find a part of the text and give it attributes.
if let range = text.range(of: "guide") {
    text[range].link = URL(string: "https://example.com/guide")
    text[range].inlinePresentationIntent = .stronglyEmphasized
}

// The text is split into runs: stretches with the same attributes.
for run in text.runs {
    let words = String(text[run.range].characters)
    print("\"\(words)\"", run.link?.absoluteString ?? "-")
}
// "Read the " -
// "guide" https://example.com/guide
// " today." -

// Markdown is read into the same attributes.
let marked = try AttributedString(markdown: "Plain, **bold**, *italic* and [a link](https://swift.org).")
for run in marked.runs {
    let words = String(marked[run.range].characters)
    if let intent = run.inlinePresentationIntent {
        print(words, intent == .stronglyEmphasized ? "bold" : "italic")
    } else if let link = run.link {
        print(words, "->", link)
    }
}
// bold bold
// italic italic
// a link -> https://swift.org

// The plain characters, without attributes.
print(String(marked.characters)) // Plain, bold, italic and a link.

// Joining keeps each part's attributes.
var joined = AttributedString("Hello, ")
var name = AttributedString("Ada")
name.inlinePresentationIntent = .emphasized
joined += name
print(joined.runs.count) // 2

// TRY IT: read "Visit [the docs](https://swift.org/documentation)" from
// Markdown and print only the link's URL.
