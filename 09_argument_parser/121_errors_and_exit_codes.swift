// 121: Errors and exit codes
//
// A program tells the shell how it went with its exit code: 0 for success,
// anything else for a problem. main() picks the code for you: 64 for bad
// input, 1 for an error thrown from run(), 0 for --help. Throw ExitCode(n)
// to choose one yourself, or CleanExit.message to stop early with success.
// parse(_:) and message(for:) handle errors without leaving the program.
//
// Run: ./run 121
// Also try: ./run 121 40 75 90, ./run 121 30 --strict, ./run 121 101

import ArgumentParser

struct ScoreError: Error, CustomStringConvertible {
    let score: Int
    var description: String { "\(score) is not a score from 0 to 100" }
}

struct Grade: ParsableCommand {
    @Argument var scores: [Int] = [72, 85, 64]
    @Flag(help: "Exit with code 2 if any score is below 50.")
    var strict = false
    @Flag var about = false

    mutating func run() throws {
        if about {
            throw CleanExit.message("grade: prints a grade for each score")
        }
        for score in scores {
            guard (0...100).contains(score) else {
                throw ScoreError(score: score) // printed as "Error: ...", exit code 1
            }
            print("\(score): \(score >= 50 ? "pass" : "fail")")
        }
        if strict && scores.contains(where: { $0 < 50 }) {
            throw ExitCode(2) // no message, just the code
        }
    }
}

// Parsing by hand, as a test or a quiz can. Nothing here exits.
do {
    let grade = try Grade.parse(["90", "--strict"])
    print(grade.scores, grade.strict) // [90] true
} catch {
    print("unexpected:", error)
}
do {
    _ = try Grade.parse(["ninety"])
} catch {
    print(Grade.message(for: error))         // The value 'ninety' is invalid for '<scores>'
    print(Grade.exitCode(for: error).rawValue) // 64
}
print("---")

Grade.main()

// ./run 121              the two parsing examples, ---, then 72: pass,
//                        85: pass, 64: pass (exit code 0)
// ./run 121 30 --strict  30: fail, then exit code 2
// ./run 121 101          Error: 101 is not a score from 0 to 100 (exit code 1)
// ./run 121 --about      grade: prints a grade for each score (exit code 0)
// After a run, `echo $?` in the shell shows the exit code.

// TRY IT: give ScoreError its own exit code by throwing ExitCode(3) after
// printing the message yourself.
