// 049: The environment and ProcessInfo
//
// Every program starts with a set of environment variables, such as HOME and
// PATH, passed down from whatever started it. ProcessInfo reads them, and also
// tells you about the running program and the machine. Most of what it
// prints differs between computers.
//
// Run: ./run 49

import Foundation

let info = ProcessInfo.processInfo

let environment = info.environment
print(environment["HOME"] ?? "no HOME") // your home folder, such as /Users/ada
print(environment["PATH"]?.split(separator: ":").count ?? 0) // the number of folders searched for commands
print(environment["LESSON_049_COLOR"] ?? "not set") // not set, unless you set it

// Setting a variable for a single run, in the shell:
//   LESSON_049_COLOR=blue ./run 49
// A setting like this is a common way to switch on debug output.
let verbose = environment["VERBOSE"] == "1"
print(verbose) // false

// About this program.
print(info.processName) // 049_environment_and_process_info
print(info.processIdentifier > 0) // true: the process ID, different every run

// About the machine.
let os = info.operatingSystemVersion
print(os.majorVersion >= 26) // true
print(info.activeProcessorCount > 0) // true: such as 10
print(info.physicalMemory / 1_073_741_824, "GB") // such as 16 GB
print(info.systemUptime > 0) // true: seconds since the computer started

// TRY IT: print every environment variable whose name starts with "LC_" or
// "LANG".
