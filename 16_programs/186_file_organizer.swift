// 186: Program: a file organizer
//
// Sorts a folder's files into subfolders by kind: images, documents, music
// and so on. To be safe it only ever works in a practice folder that it makes
// itself in the temporary directory, filled with sample files, and it deletes
// that folder at the end. By default it is a dry run that only prints the
// plan; --apply really moves the files. It uses FileManager (lessons 043 and
// 044), an OrderedDictionary (lesson 124) and ArgumentParser.
//
// Run: ./run 186
// Also try: ./run 186 --apply, ./run 186 --apply --by extension, ./run 186 --apply --keep

import ArgumentParser
import Collections
import Foundation

let kinds: OrderedDictionary<String, Set<String>> = [
    "Images": ["jpg", "jpeg", "png", "gif", "heic"],
    "Documents": ["pdf", "txt", "md", "docx", "pages"],
    "Music": ["mp3", "m4a", "wav", "flac"],
    "Archives": ["zip", "tar", "gz"],
    "Code": ["swift", "py", "js", "c"],
]

let sampleFiles = [
    "holiday.jpg", "Scan 0001.PDF", "notes.txt", "song.mp3", "backup.zip",
    "main.swift", "screenshot.png", "README.md", "mystery", "voice memo.m4a",
]

enum Grouping: String, ExpressibleByArgument, CaseIterable {
    case kind, `extension`
}

struct Move {
    let file: URL
    let folder: String
}

struct FileOrganizer: ParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "organize",
        abstract: "Sort files into folders, in a practice folder of sample files."
    )

    @Flag(help: "Really move the files. Without it, only the plan is printed.")
    var apply = false

    @Option(help: "How to group the files: \(Grouping.allCases.map(\.rawValue).joined(separator: " or ")).")
    var by: Grouping = .kind

    @Flag(help: "Keep the practice folder afterwards, and print where it is.")
    var keep = false

    mutating func run() throws {
        let fileManager = FileManager.default
        let root = fileManager.temporaryDirectory
            .appending(path: "learn-swift-extras-organizer-\(UUID().uuidString)")
        try makePracticeFolder(at: root)
        defer {
            if keep {
                print("kept: \(root.path())")
            } else {
                try? fileManager.removeItem(at: root)
            }
        }

        let moves = try plan(for: root)
        print(apply ? "Moving \(moves.count) files:" : "Dry run: \(moves.count) files would move (use --apply)")
        for move in moves {
            print("  \(move.file.lastPathComponent)  ->  \(move.folder)/")
        }

        guard apply else { return }
        for move in moves {
            let folder = root.appending(path: move.folder, directoryHint: .isDirectory)
            try fileManager.createDirectory(at: folder, withIntermediateDirectories: true)
            var target = folder.appending(path: move.file.lastPathComponent)
            target = uniqueName(for: target)
            try fileManager.moveItem(at: move.file, to: target)
        }
        print("\nThe folder now holds:")
        printTree(at: root, indent: "  ")
    }

    func makePracticeFolder(at root: URL) throws {
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        for (index, name) in sampleFiles.enumerated() {
            let contents = String(repeating: "sample \(index)\n", count: index + 1)
            try contents.write(to: root.appending(path: name), atomically: true, encoding: .utf8)
        }
    }

    // Decide where each file goes; nothing is changed here.
    func plan(for root: URL) throws -> [Move] {
        let files = try FileManager.default.contentsOfDirectory(
            at: root, includingPropertiesForKeys: [.isRegularFileKey], options: [.skipsHiddenFiles])
        return try files
            .filter { try $0.resourceValues(forKeys: [.isRegularFileKey]).isRegularFile == true }
            .sorted { $0.lastPathComponent.lowercased() < $1.lastPathComponent.lowercased() }
            .map { Move(file: $0, folder: folder(for: $0)) }
    }

    func folder(for file: URL) -> String {
        let ext = file.pathExtension.lowercased()
        switch by {
        case .extension:
            return ext.isEmpty ? "No extension" : ext.uppercased()
        case .kind:
            return kinds.first { $0.value.contains(ext) }?.key ?? "Other"
        }
    }

    // "a.txt" -> "a 2.txt" if a.txt is already there.
    func uniqueName(for url: URL) -> URL {
        var candidate = url
        var number = 2
        while FileManager.default.fileExists(atPath: candidate.path()) {
            let base = url.deletingPathExtension().lastPathComponent
            let name = url.pathExtension.isEmpty ? "\(base) \(number)" : "\(base) \(number).\(url.pathExtension)"
            candidate = url.deletingLastPathComponent().appending(path: name)
            number += 1
        }
        return candidate
    }

    func printTree(at url: URL, indent: String) {
        let items = (try? FileManager.default.contentsOfDirectory(at: url, includingPropertiesForKeys: nil)) ?? []
        for item in items.sorted(by: { $0.lastPathComponent < $1.lastPathComponent }) {
            if item.hasDirectoryPath {
                print("\(indent)\(item.lastPathComponent)/")
                printTree(at: item, indent: indent + "  ")
            } else {
                print("\(indent)\(item.lastPathComponent)")
            }
        }
    }
}

FileOrganizer.main()

// ./run 186              Dry run: 10 files would move (use --apply)
//                          backup.zip  ->  Archives/
//                          holiday.jpg  ->  Images/   ... and so on
// ./run 186 --apply      moves them, then prints the folders and their files

// TRY IT: add --by size, with folders "Small" (under 50 bytes) and "Large".
