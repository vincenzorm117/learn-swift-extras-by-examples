// 184: Program: word frequencies
//
// Counts the words in some text and prints the most common ones, with a bar
// for each. It reads the files you name, standard input for "-", or a short
// sample text when given nothing. It brings together ArgumentParser (lesson
// 111), regexes (lesson 020), reading files (lesson 042) and sorting.
//
// Run: ./run 184
// Also try: ./run 184 --top 5 --min-length 4, ./run 184 184_word_frequencies.swift
// (from inside 16_programs), or: echo "a b a" | ./run 184 -

import ArgumentParser
import Foundation

let sampleText = """
    It was the best of times, it was the worst of times, it was the age of
    wisdom, it was the age of foolishness, it was the epoch of belief, it was
    the epoch of incredulity, it was the season of Light, it was the season of
    Darkness, it was the spring of hope, it was the winter of despair.
    """

struct WordFrequencies: ParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "words",
        abstract: "Print the most common words in some text."
    )

    @Argument(help: "Files to read; \"-\" reads standard input. With none, a sample text is used.")
    var files: [String] = []

    @Option(name: .shortAndLong, help: "How many words to show.")
    var top = 10

    @Option(help: "Ignore words shorter than this.")
    var minLength = 1

    @Flag(help: "Count \"The\" and \"the\" as different words.")
    var caseSensitive = false

    @Option(help: "Words to leave out, separated by commas.")
    var ignore = ""

    func validate() throws {
        guard top > 0 else { throw ValidationError("--top must be at least 1") }
        guard minLength > 0 else { throw ValidationError("--min-length must be at least 1") }
    }

    mutating func run() throws {
        let text = try readInput()
        let stopWords = Set(ignore.split(separator: ",").map { normalize(String($0)) })
        let counts = countWords(in: text, skipping: stopWords)

        guard !counts.isEmpty else {
            print("no words found")
            return
        }

        // Most common first; equal counts in alphabetical order, so the
        // output is the same every time.
        let ranked = counts.sorted { a, b in
            a.value != b.value ? a.value > b.value : a.key < b.key
        }
        let shown = ranked.prefix(top)
        let total = counts.values.reduce(0, +)
        let widest = shown.map(\.key.count).max() ?? 0
        let largest = shown.first?.value ?? 1

        print("\(total) words, \(counts.count) different")
        for (word, count) in shown {
            let bar = String(repeating: "#", count: max(1, count * 30 / largest))
            let padded = word.padding(toLength: widest, withPad: " ", startingAt: 0)
            print("\(padded)  \(String(format: "%4d", count))  \(bar)")
        }
        if ranked.count > top {
            print("... and \(ranked.count - top) more")
        }
    }

    func readInput() throws -> String {
        if files.isEmpty { return sampleText }
        var parts: [String] = []
        for file in files {
            if file == "-" {
                let data = FileHandle.standardInput.readDataToEndOfFile()
                parts.append(String(decoding: data, as: UTF8.self))
            } else {
                do {
                    parts.append(try String(contentsOfFile: file, encoding: .utf8))
                } catch {
                    throw ValidationError("cannot read \(file)")
                }
            }
        }
        return parts.joined(separator: "\n")
    }

    func normalize(_ word: String) -> String {
        caseSensitive ? word : word.lowercased()
    }

    func countWords(in text: String, skipping stopWords: Set<String>) -> [String: Int] {
        // A word is letters, possibly with apostrophes inside: "don't".
        let wordPattern = /[\p{L}]+(?:'[\p{L}]+)*/
        var counts: [String: Int] = [:]
        for match in text.matches(of: wordPattern) {
            let word = normalize(String(match.output))
            guard word.count >= minLength, !stopWords.contains(word) else { continue }
            counts[word, default: 0] += 1
        }
        return counts
    }
}

WordFrequencies.main()

// ./run 184                        the ten most common words in the sample:
//                                  "it", "of", "the" and "was" lead with 10 each
// ./run 184 --ignore it,was,the,of the remaining words: "age", "epoch", "season"...
// ./run 184 --top 0                Error: --top must be at least 1

// TRY IT: add a --by-length flag that prints how many words there are of
// each length instead.
