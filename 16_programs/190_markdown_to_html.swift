// 190: Program: Markdown to HTML
//
// Turns a small part of Markdown into HTML: headings, paragraphs, lists,
// quotes, code blocks, and inside lines **bold**, *italic*, `code` and
// [links](url). It reads a file, or converts a sample. Blocks are found line
// by line with a small state machine; inline markup is done with regex
// replacements (lesson 023). Text is escaped first, so <, > and & are safe.
//
// Run: ./run 190
// Also try: ./run 190 --page > page.html, ./run 190 notes.md

import ArgumentParser
import Foundation

let sampleMarkdown = """
    # Shopping list

    Things to buy **before** the weekend, from *two* shops.

    ## Market

    - apples & pears
    - bread, see [the bakery](https://example.com/bakery)
    - milk

    ## Hardware store

    1. light bulbs
    2. a `3/8"` drill bit

    > Check the receipt <before> leaving.

    ```
    let total = prices.reduce(0, +)
    ```
    """

func escape(_ text: some StringProtocol) -> String {
    text.replacingOccurrences(of: "&", with: "&amp;")
        .replacingOccurrences(of: "<", with: "&lt;")
        .replacingOccurrences(of: ">", with: "&gt;")
        .replacingOccurrences(of: "\"", with: "&quot;")
}

// Markup inside a line. Code spans go first, so nothing inside them changes.
func inline(_ text: some StringProtocol) -> String {
    var pieces: [String] = []
    // Split at backticks: odd pieces are code.
    for (index, piece) in text.split(separator: "`", omittingEmptySubsequences: false).enumerated() {
        if index.isMultiple(of: 2) {
            var html = escape(piece)
            html.replace(/\*\*(.+?)\*\*/) { "<strong>\($0.1)</strong>" }
            html.replace(/\*(.+?)\*/) { "<em>\($0.1)</em>" }
            html.replace(/\[([^\]]+)\]\(([^)\s]+)\)/) { "<a href=\"\($0.2)\">\($0.1)</a>" }
            pieces.append(html)
        } else {
            pieces.append("<code>\(escape(piece))</code>")
        }
    }
    return pieces.joined()
}

enum Block {
    case none, paragraph([String]), list(ordered: Bool, items: [String]), quote([String]), code([String])
}

func convert(_ markdown: String) -> String {
    var output: [String] = []
    var block = Block.none

    // Writes out the block in progress, if any.
    func flush() {
        switch block {
        case .none: break
        case .paragraph(let lines):
            output.append("<p>\(inline(lines.joined(separator: " ")))</p>")
        case .list(let ordered, let items):
            let tag = ordered ? "ol" : "ul"
            output.append("<\(tag)>")
            output += items.map { "  <li>\(inline($0))</li>" }
            output.append("</\(tag)>")
        case .quote(let lines):
            output.append("<blockquote><p>\(inline(lines.joined(separator: " ")))</p></blockquote>")
        case .code(let lines):
            output.append("<pre><code>\(lines.map(escape).joined(separator: "\n"))</code></pre>")
        }
        block = .none
    }

    for line in markdown.split(separator: "\n", omittingEmptySubsequences: false).map(String.init) {
        // Inside a code block, everything is kept as it is until the fence.
        if case .code(let lines) = block {
            if line.hasPrefix("```") { flush() } else { block = .code(lines + [line]) }
            continue
        }
        let trimmed = line.trimmingCharacters(in: .whitespaces)

        if trimmed.isEmpty {
            flush()
        } else if trimmed.hasPrefix("```") {
            flush()
            block = .code([])
        } else if let match = trimmed.wholeMatch(of: /(#{1,6})\s+(.*)/) {
            flush()
            let level = match.1.count
            output.append("<h\(level)>\(inline(match.2))</h\(level)>")
        } else if let match = trimmed.wholeMatch(of: /[-*]\s+(.*)/) {
            if case .list(false, let items) = block {
                block = .list(ordered: false, items: items + [String(match.1)])
            } else {
                flush()
                block = .list(ordered: false, items: [String(match.1)])
            }
        } else if let match = trimmed.wholeMatch(of: /\d+\.\s+(.*)/) {
            if case .list(true, let items) = block {
                block = .list(ordered: true, items: items + [String(match.1)])
            } else {
                flush()
                block = .list(ordered: true, items: [String(match.1)])
            }
        } else if let match = trimmed.wholeMatch(of: />\s?(.*)/) {
            if case .quote(let lines) = block {
                block = .quote(lines + [String(match.1)])
            } else {
                flush()
                block = .quote([String(match.1)])
            }
        } else if case .paragraph(let lines) = block {
            block = .paragraph(lines + [trimmed])
        } else {
            flush()
            block = .paragraph([trimmed])
        }
    }
    flush()
    return output.joined(separator: "\n")
}

struct MarkdownToHTML: ParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "md2html",
        abstract: "Convert a small part of Markdown to HTML."
    )

    @Argument(help: "The Markdown file. Without it, a sample is converted.")
    var file: String?

    @Flag(help: "Wrap the result in a complete HTML page.")
    var page = false

    @Option(help: "The page title, with --page.")
    var title = "Document"

    mutating func run() throws {
        let markdown: String
        if let file {
            guard let text = try? String(contentsOfFile: file, encoding: .utf8) else {
                throw ValidationError("cannot read \(file)")
            }
            markdown = text
        } else {
            markdown = sampleMarkdown
        }
        let body = convert(markdown)
        guard page else { return print(body) }
        print("""
            <!DOCTYPE html>
            <html lang="en">
            <head>
            <meta charset="utf-8">
            <title>\(escape(title))</title>
            </head>
            <body>
            \(body)
            </body>
            </html>
            """)
    }
}

MarkdownToHTML.main()

// ./run 190 prints:
// <h1>Shopping list</h1>
// <p>Things to buy <strong>before</strong> the weekend, from <em>two</em> shops.</p>
// <h2>Market</h2>
// <ul>
//   <li>apples &amp; pears</li>
//   <li>bread, see <a href="https://example.com/bakery">the bakery</a></li>
//   <li>milk</li>
// </ul>
// ... and so on, down to <pre><code>let total = prices.reduce(0, +)</code></pre>

// TRY IT: support horizontal rules: a line of three or more dashes, "---",
// becomes <hr>.
