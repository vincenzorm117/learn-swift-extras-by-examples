# Learn Swift extras by examples

190 small Swift programs, in order, about what comes after the core language: Foundation, concurrency, testing, macros, and Apple's open-source packages. Each one teaches a single new thing, and builds only on the ones before it. After each section, a quiz of small coding challenges lets you test yourself.

This course follows on from [Learn Swift by examples](https://github.com/vincenzorm117/learn-swift-by-examples), which covers the language itself. It uses modern Swift (Swift 6.2 or later, in the Swift 6 language mode) on a Mac.

## Getting started

Install Swift from [swift.org](https://www.swift.org/install/). On a Mac, Xcode or the Command Line Tools (`xcode-select --install`) include it. Then run a lesson by its number:

```sh
./run 1
./run 54
```

The first run downloads the packages the course uses and builds every lesson, which takes several minutes (the macros in section 15 need swift-syntax, which is large). After that, runs are quick. To build faster while you work on one part, list only the sections you want in `onlySections` at the top of `Package.swift`.

Without the script, use the full name:

```sh
swift run 054_async_functions
```

The lessons need macOS 26 or later. Some use frameworks that exist only on Apple platforms: Combine (section 12), CryptoKit and the Keychain (section 13), os.Logger (section 14) and Network.framework (the local server in section 7). XCTest needs Xcode, so the testing section uses Swift Testing, which the Command Line Tools include.

## Packages used

| Package | Sections |
|---|---|
| [swift-async-algorithms](https://github.com/apple/swift-async-algorithms) | 6 Async sequences |
| [swift-argument-parser](https://github.com/apple/swift-argument-parser) | 9 Command-line tools |
| [swift-collections](https://github.com/apple/swift-collections) | 10 More collections |
| [swift-algorithms](https://github.com/apple/swift-algorithms), [swift-numerics](https://github.com/apple/swift-numerics) | 11 Algorithms and numerics |
| [swift-log](https://github.com/apple/swift-log) | 14 Logging |
| [swift-syntax](https://github.com/swiftlang/swift-syntax) | 15 Macros |

Each section's entry in `Package.swift` lists the packages its lessons may import.

## Layout

Each section has its own folder, holding its lessons in order, followed by its quiz and the worked answers:

```text
01_foundation/
    001_date_now.swift
    ...
    quiz.swift            # ./quiz 1
    quiz_answers.swift
...
08_testing/               # lessons here are tests: ./run 99 runs `swift test`
15_macros/
    177_first_macro/      # a lesson in several modules
        main.swift
        StringifyMacros/  # the compiler plug-in
        Stringify/        # the library that declares the macro
NetSupport/               # a tiny local web server, for section 7
QuizSupport/              # the checker the quizzes use
Package.swift             # one program for each lesson and quiz
```

Each lesson is a program of its own, listed in `Package.swift`. To add a lesson of your own, put the file in a section folder and add its name to that section's list in `Package.swift`.

## How to use a lesson

1. Open the file and read the comment at the top, then the code.
2. Guess what it prints, then run it.
3. Uncomment the lines marked `ERROR`, one at a time, and read what the compiler says. Each shows a mistake that Swift catches, and the comment gives the compiler's message.
4. Do the `TRY IT` exercise at the bottom.

## Quizzes

Each section but the last ends with a quiz.

```sh
./quiz 5      # check quiz 5
./quiz 5 3    # check only challenge 3, with everything it prints
```

1. Open the quiz file in the section folder, such as `05_concurrency/quiz.swift`.
2. Replace each `todo()` with your own code. Every challenge names the lesson to go back to if you are stuck.
3. Run the quiz as often as you like. It lists each challenge as `ok`, `todo` or `FAILED`, and shows your score. Each challenge runs on its own, so one that crashes does not stop the others.

Worked answers are next to each quiz, in `quiz_answers.swift`. To start a quiz again, run `git restore 05_concurrency/quiz.swift`.

## Debugging in VS Code

With the Swift and CodeLLDB extensions (the editor suggests them), open a lesson or quiz, pick a configuration in the Run and Debug view and press F5. For a quiz, it asks which challenge to run.

## Lessons

- [Foundation](#foundation) (001-012)
- [Formatting and text](#formatting-and-text) (013-026)
- [Codable](#codable) (027-040)
- [Files and processes](#files-and-processes) (041-053)
- [Concurrency](#concurrency) (054-073)
- [Async sequences](#async-sequences) (074-086)
- [Networking](#networking) (087-098)
- [Testing](#testing) (099-110)
- [Command-line tools](#command-line-tools) (111-121)
- [More collections](#more-collections) (122-131)
- [Algorithms and numerics](#algorithms-and-numerics) (132-145)
- [Observation and Combine](#observation-and-combine) (146-157)
- [Crypto and security](#crypto-and-security) (158-167)
- [Logging and diagnostics](#logging-and-diagnostics) (168-175)
- [Macros](#macros) (176-183)
- [Programs](#programs) (184-190)

### Foundation

- [001](01_foundation/001_date_now.swift) The current moment: Date
- [002](01_foundation/002_time_intervals.swift) Time intervals
- [003](01_foundation/003_calendar_components.swift) Calendar components
- [004](01_foundation/004_date_arithmetic.swift) Date arithmetic with a Calendar
- [005](01_foundation/005_time_zones.swift) Time zones
- [006](01_foundation/006_locale.swift) Locale
- [007](01_foundation/007_uuid.swift) UUID
- [008](01_foundation/008_url_components.swift) Building and reading URLs with URLComponents
- [009](01_foundation/009_data_and_bytes.swift) Data and bytes
- [010](01_foundation/010_base64_and_hex.swift) Base64 and hex
- [011](01_foundation/011_measurement.swift) Measurement
- [012](01_foundation/012_decimal.swift) Decimal

**Quiz 1:** [21 challenges](01_foundation/quiz.swift) ([answers](01_foundation/quiz_answers.swift))

### Formatting and text

- [013](02_formatting_and_text/013_format_style_numbers.swift) Formatting numbers
- [014](02_formatting_and_text/014_format_style_dates.swift) Formatting dates
- [015](02_formatting_and_text/015_format_style_lists_and_durations.swift) Formatting lists and durations
- [016](02_formatting_and_text/016_relative_dates.swift) Relative dates
- [017](02_formatting_and_text/017_parsing_with_format_styles.swift) Parsing text with format styles
- [018](02_formatting_and_text/018_byte_counts_and_measurements.swift) Formatting byte counts and measurements
- [019](02_formatting_and_text/019_attributed_string.swift) AttributedString
- [020](02_formatting_and_text/020_regex_literals.swift) Regex literals
- [021](02_formatting_and_text/021_regex_captures.swift) Regex captures
- [022](02_formatting_and_text/022_regex_builder.swift) RegexBuilder
- [023](02_formatting_and_text/023_regex_transforms.swift) Turning captures into values
- [024](02_formatting_and_text/024_searching_and_replacing.swift) Searching and replacing
- [025](02_formatting_and_text/025_comparing_text.swift) Comparing and sorting text
- [026](02_formatting_and_text/026_localized_strings.swift) Localized strings

**Quiz 2:** [25 challenges](02_formatting_and_text/quiz.swift) ([answers](02_formatting_and_text/quiz_answers.swift))

### Codable

- [027](03_codable/027_encoding_json.swift) Encoding JSON
- [028](03_codable/028_decoding_json.swift) Decoding JSON
- [029](03_codable/029_coding_keys.swift) CodingKeys: choosing the JSON names
- [030](03_codable/030_key_strategies.swift) Key strategies
- [031](03_codable/031_date_strategies.swift) Dates in JSON
- [032](03_codable/032_missing_and_default_values.swift) Missing values and defaults
- [033](03_codable/033_nested_containers.swift) Nested containers
- [034](03_codable/034_custom_encode_and_decode.swift) Writing encode and decode yourself
- [035](03_codable/035_enums_in_json.swift) Enums in JSON
- [036](03_codable/036_polymorphic_json.swift) JSON with several kinds of item
- [037](03_codable/037_decoding_errors.swift) Reading decoding errors
- [038](03_codable/038_property_lists.swift) Property lists
- [039](03_codable/039_untyped_json.swift) JSON without a fixed type
- [040](03_codable/040_codable_property_wrappers.swift) Property wrappers for Codable

**Quiz 3:** [23 challenges](03_codable/quiz.swift) ([answers](03_codable/quiz_answers.swift))

### Files and processes

- [041](04_files_and_processes/041_file_paths.swift) File paths with URL
- [042](04_files_and_processes/042_reading_and_writing_files.swift) Reading and writing files
- [043](04_files_and_processes/043_directories.swift) Directories
- [044](04_files_and_processes/044_file_attributes.swift) File attributes
- [045](04_files_and_processes/045_temporary_files.swift) Temporary files
- [046](04_files_and_processes/046_reading_line_by_line.swift) Reading a file line by line
- [047](04_files_and_processes/047_file_handle.swift) FileHandle
- [048](04_files_and_processes/048_command_line_arguments.swift) Command-line arguments
- [049](04_files_and_processes/049_environment_and_process_info.swift) The environment and ProcessInfo
- [050](04_files_and_processes/050_running_processes.swift) Running another program
- [051](04_files_and_processes/051_capturing_output.swift) Capturing a program's output
- [052](04_files_and_processes/052_pipes_between_processes.swift) Connecting programs with pipes
- [053](04_files_and_processes/053_exit_codes_and_signals.swift) Exit codes and signals

**Quiz 4:** [19 challenges](04_files_and_processes/quiz.swift) ([answers](04_files_and_processes/quiz_answers.swift))

### Concurrency

- [054](05_concurrency/054_async_functions.swift) async functions
- [055](05_concurrency/055_suspension_points.swift) Suspension points
- [056](05_concurrency/056_async_let.swift) async let: starting work side by side
- [057](05_concurrency/057_tasks.swift) Task: starting work that runs on its own
- [058](05_concurrency/058_task_groups.swift) Task groups: any number of child tasks
- [059](05_concurrency/059_cancellation.swift) Cancellation
- [060](05_concurrency/060_sleep_and_timeouts.swift) Sleeping, clocks and timeouts
- [061](05_concurrency/061_actors.swift) Actors
- [062](05_concurrency/062_actor_reentrancy.swift) Actor reentrancy
- [063](05_concurrency/063_sendable.swift) Sendable: what may cross between tasks
- [064](05_concurrency/064_main_actor.swift) The main actor
- [065](05_concurrency/065_global_actors.swift) Global actors
- [066](05_concurrency/066_isolation.swift) Isolation: nonisolated, isolated parameters and #isolation
- [067](05_concurrency/067_task_local_values.swift) Task-local values
- [068](05_concurrency/068_continuations.swift) Continuations: wrapping callback code
- [069](05_concurrency/069_mutex_and_atomics.swift) Mutex and Atomic
- [070](05_concurrency/070_detached_tasks_and_priority.swift) Detached tasks and priority
- [071](05_concurrency/071_structured_and_unstructured.swift) Structured and unstructured concurrency
- [072](05_concurrency/072_where_async_code_runs.swift) Where async code runs: nonisolated(nonsending) and @concurrent
- [073](05_concurrency/073_parallel_work.swift) Parallel work: putting it together

**Quiz 5:** [23 challenges](05_concurrency/quiz.swift) ([answers](05_concurrency/quiz_answers.swift))

### Async sequences

- [074](06_async_sequences/074_async_sequence.swift) AsyncSequence and for await
- [075](06_async_sequences/075_custom_async_sequence.swift) Writing your own AsyncSequence
- [076](06_async_sequences/076_async_stream.swift) AsyncStream
- [077](06_async_sequences/077_async_throwing_stream.swift) AsyncThrowingStream
- [078](06_async_sequences/078_stream_buffering.swift) Stream buffering policies
- [079](06_async_sequences/079_async_sequence_operators.swift) Operators on async sequences
- [080](06_async_sequences/080_merge.swift) merge: several sequences as one
- [081](06_async_sequences/081_zip_and_combine_latest.swift) zip and combineLatest
- [082](06_async_sequences/082_debounce_and_throttle.swift) debounce and throttle
- [083](06_async_sequences/083_async_channel.swift) AsyncChannel: back pressure
- [084](06_async_sequences/084_chunks_and_timers.swift) Chunks and timers
- [085](06_async_sequences/085_async_bytes_and_lines.swift) Async bytes and lines
- [086](06_async_sequences/086_event_pipeline.swift) An event pipeline: putting it together

**Quiz 6:** [21 challenges](06_async_sequences/quiz.swift) ([answers](06_async_sequences/quiz_answers.swift))

### Networking

- [087](07_networking/087_urls_and_requests.swift) URLs and URLRequest
- [088](07_networking/088_local_test_server.swift) A local test server
- [089](07_networking/089_url_session_data.swift) URLSession: fetching data
- [090](07_networking/090_status_codes_and_errors.swift) Status codes and errors
- [091](07_networking/091_getting_json.swift) GET JSON
- [092](07_networking/092_posting_json.swift) POST JSON
- [093](07_networking/093_headers_and_query.swift) Headers and query items
- [094](07_networking/094_downloads_and_progress.swift) Downloads and progress
- [095](07_networking/095_streaming_bytes.swift) Streaming responses
- [096](07_networking/096_timeouts_and_retries.swift) Timeouts and retries
- [097](07_networking/097_api_client.swift) A small API client
- [098](07_networking/098_cancelling_requests.swift) Cancelling requests

**Quiz 7:** [22 challenges](07_networking/quiz.swift) ([answers](07_networking/quiz_answers.swift))

### Testing

- [099](08_testing/099_first_test.swift) A first test
- [100](08_testing/100_expect_and_require.swift) #expect and #require
- [101](08_testing/101_test_suites.swift) Grouping tests in suites
- [102](08_testing/102_parameterized_tests.swift) One test, many inputs: arguments
- [103](08_testing/103_testing_errors.swift) Testing that code throws
- [104](08_testing/104_async_tests.swift) Async tests
- [105](08_testing/105_traits_and_tags.swift) Traits and tags
- [106](08_testing/106_disabled_and_known_issues.swift) Disabled tests and known issues
- [107](08_testing/107_setup_and_teardown.swift) Setup and teardown: init and deinit
- [108](08_testing/108_testing_with_fakes.swift) Testing with fakes
- [109](08_testing/109_confirmations.swift) Confirmations: checking that something happened
- [110](08_testing/110_exit_tests.swift) Exit tests: code that stops the program

**Quiz 8:** [15 challenges](08_testing/quiz.swift) ([answers](08_testing/quiz_answers.swift))

### Command-line tools

- [111](09_argument_parser/111_parsable_command.swift) A command-line tool: ParsableCommand
- [112](09_argument_parser/112_arguments.swift) Positional arguments: @Argument
- [113](09_argument_parser/113_options.swift) Named options: @Option
- [114](09_argument_parser/114_flags.swift) On and off: @Flag
- [115](09_argument_parser/115_validation.swift) Checking the input: validate()
- [116](09_argument_parser/116_custom_types.swift) Your own types as arguments: ExpressibleByArgument
- [117](09_argument_parser/117_help_text.swift) Help text
- [118](09_argument_parser/118_subcommands.swift) Subcommands
- [119](09_argument_parser/119_async_commands.swift) Async commands
- [120](09_argument_parser/120_option_groups.swift) Sharing options: @OptionGroup
- [121](09_argument_parser/121_errors_and_exit_codes.swift) Errors and exit codes

**Quiz 9:** [15 challenges](09_argument_parser/quiz.swift) ([answers](09_argument_parser/quiz_answers.swift))

### More collections

- [122](10_collections_package/122_deque.swift) Deque: a double-ended queue
- [123](10_collections_package/123_ordered_set.swift) OrderedSet: unique, and in order
- [124](10_collections_package/124_ordered_dictionary.swift) OrderedDictionary: keys in insertion order
- [125](10_collections_package/125_heap.swift) Heap: always know the smallest (and largest)
- [126](10_collections_package/126_bit_set.swift) BitSet: a set of small integers
- [127](10_collections_package/127_bit_array.swift) BitArray: a compact array of Bools
- [128](10_collections_package/128_tree_set.swift) TreeSet: a set that is cheap to copy and change
- [129](10_collections_package/129_tree_dictionary.swift) TreeDictionary: a dictionary that is cheap to copy and change
- [130](10_collections_package/130_scheduling_with_a_heap.swift) Putting it together: a scheduler built on a heap
- [131](10_collections_package/131_lru_cache.swift) Putting it together: an LRU cache with OrderedDictionary

**Quiz 10:** [18 challenges](10_collections_package/quiz.swift) ([answers](10_collections_package/quiz_answers.swift))

### Algorithms and numerics

- [132](11_algorithms_and_numerics/132_chunks_and_windows.swift) Chunks and windows
- [133](11_algorithms_and_numerics/133_combinations_and_permutations.swift) Combinations and permutations
- [134](11_algorithms_and_numerics/134_uniqued.swift) Removing duplicates: uniqued()
- [135](11_algorithms_and_numerics/135_chain_and_product.swift) chain and product
- [136](11_algorithms_and_numerics/136_cycle_and_striding.swift) cycled() and striding(by:)
- [137](11_algorithms_and_numerics/137_min_max_and_samples.swift) The smallest few, the largest few, and random samples
- [138](11_algorithms_and_numerics/138_indexed_and_adjacent_pairs.swift) indexed() and adjacentPairs()
- [139](11_algorithms_and_numerics/139_split_and_trim.swift) Splitting and trimming
- [140](11_algorithms_and_numerics/140_partition_and_rotate.swift) Partitioning and rotating
- [141](11_algorithms_and_numerics/141_real_functions.swift) Maths functions for any floating-point type: Real
- [142](11_algorithms_and_numerics/142_complex_numbers.swift) Complex numbers
- [143](11_algorithms_and_numerics/143_approximate_equality.swift) Comparing floating-point numbers: isApproximatelyEqual
- [144](11_algorithms_and_numerics/144_seeded_random_numbers.swift) Random numbers you can repeat: a seeded generator
- [145](11_algorithms_and_numerics/145_statistics_pipeline.swift) Putting it together: a statistics pipeline

**Quiz 11:** [22 challenges](11_algorithms_and_numerics/quiz.swift) ([answers](11_algorithms_and_numerics/quiz_answers.swift))

### Observation and Combine

- [146](12_observation_and_combine/146_observable.swift) @Observable without SwiftUI
- [147](12_observation_and_combine/147_observation_tracking.swift) Being told about a change: withObservationTracking
- [148](12_observation_and_combine/148_observations_as_a_sequence.swift) Every new value: Observations
- [149](12_observation_and_combine/149_publishers.swift) Combine: publishers
- [150](12_observation_and_combine/150_subscribers_and_cancellables.swift) Subscribers and AnyCancellable
- [151](12_observation_and_combine/151_subjects.swift) Subjects: publishers you send to by hand
- [152](12_observation_and_combine/152_combine_operators.swift) Operators: changing what a publisher sends
- [153](12_observation_and_combine/153_combining_publishers.swift) Combining publishers: merge, combineLatest, zip
- [154](12_observation_and_combine/154_schedulers_and_timing.swift) Schedulers and timing
- [155](12_observation_and_combine/155_errors_in_combine.swift) Errors in Combine
- [156](12_observation_and_combine/156_combine_and_async.swift) Combine and async/await
- [157](12_observation_and_combine/157_notification_center.swift) NotificationCenter

**Quiz 12:** [20 challenges](12_observation_and_combine/quiz.swift) ([answers](12_observation_and_combine/quiz_answers.swift))

### Crypto and security

- [158](13_crypto_and_security/158_hashing.swift) Hashing: SHA256 and friends
- [159](13_crypto_and_security/159_hmac.swift) HMAC: a hash only the key holders can make
- [160](13_crypto_and_security/160_symmetric_keys.swift) Symmetric keys
- [161](13_crypto_and_security/161_aes_gcm.swift) Encrypting with AES-GCM
- [162](13_crypto_and_security/162_chacha_poly.swift) ChaChaPoly: the other cipher
- [163](13_crypto_and_security/163_signatures.swift) Signatures: Curve25519 and P256
- [164](13_crypto_and_security/164_key_agreement.swift) Key agreement: a shared secret over an open line
- [165](13_crypto_and_security/165_secure_random.swift) Secure random numbers
- [166](13_crypto_and_security/166_key_derivation.swift) Deriving keys with HKDF
- [167](13_crypto_and_security/167_keychain.swift) The Keychain

**Quiz 13:** [20 challenges](13_crypto_and_security/quiz.swift) ([answers](13_crypto_and_security/quiz_answers.swift))

### Logging and diagnostics

- [168](14_logging_and_diagnostics/168_swift_log.swift) swift-log: a Logger
- [169](14_logging_and_diagnostics/169_levels_and_metadata.swift) Levels and metadata
- [170](14_logging_and_diagnostics/170_custom_log_handler.swift) A LogHandler of your own, and bootstrapping
- [171](14_logging_and_diagnostics/171_os_logger.swift) os.Logger: the system log
- [172](14_logging_and_diagnostics/172_privacy_in_logs.swift) Privacy in logs
- [173](14_logging_and_diagnostics/173_signposts.swift) Signposts: marking intervals for tools
- [174](14_logging_and_diagnostics/174_measuring_time.swift) Measuring time: ContinuousClock and Duration
- [175](14_logging_and_diagnostics/175_dump_and_mirror.swift) Looking inside values: dump and Mirror

**Quiz 14:** [18 challenges](14_logging_and_diagnostics/quiz.swift) ([answers](14_logging_and_diagnostics/quiz_answers.swift))

### Macros

- [176](15_macros/176_using_macros.swift) Using macros
- [177](15_macros/177_first_macro/main.swift) A first macro of your own: #stringify
- [178](15_macros/178_macro_diagnostics/main.swift) Macro diagnostics: errors and fix-its
- [179](15_macros/179_macro_arguments/main.swift) Macro arguments
- [180](15_macros/180_peer_macros/main.swift) Peer macros: adding a declaration beside one
- [181](15_macros/181_member_macros/main.swift) Member macros: adding members to a type
- [182](15_macros/182_accessor_macros/main.swift) Accessor macros: get and set written for you
- [183](15_macros/183_extension_macros/main.swift) Extension macros: adding a conformance

**Quiz 15:** [19 challenges](15_macros/quiz.swift) ([answers](15_macros/quiz_answers.swift))

### Programs

- [184](16_programs/184_word_frequencies.swift) Program: word frequencies
- [185](16_programs/185_json_query.swift) Program: a JSON query tool
- [186](16_programs/186_file_organizer.swift) Program: a file organizer
- [187](16_programs/187_concurrent_downloader.swift) Program: a concurrent downloader
- [188](16_programs/188_todo_list.swift) Program: a todo list
- [189](16_programs/189_log_analyzer.swift) Program: a log analyzer
- [190](16_programs/190_markdown_to_html.swift) Program: Markdown to HTML
