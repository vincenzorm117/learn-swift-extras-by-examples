// swift-tools-version: 6.2

// Each section is a folder holding its lessons, its quiz (quiz.swift) and
// worked answers (quiz_answers.swift). Every lesson is a small program of its
// own. To add a lesson, put its file in the section's folder and add its name
// to the list below: Swift does not look for new files by itself.
//
// Each section also says which packages its lessons may import. A quiz is a
// program too, named after its folder: quiz_05_concurrency. `./quiz 5` runs
// one.
//
// Three kinds of lesson are not a plain program:
//   - every lesson in a section listed in `testSections` is a test target,
//     run with `swift test` (./run does this for you);
//   - a lesson listed in `folderLessons` is a folder: its files make one
//     program, and the folders listed inside it are modules it imports;
//   - a module of kind `.macro` is a compiler plug-in (section 15).

import CompilerPluginSupport
import PackageDescription

// To build faster, list only the sections you are working on, such as
// ["05_concurrency"]. Leave it empty to build everything.
let onlySections: Set<String> = []

// The packages the course uses, and the products each section may import.
let argumentParser: Target.Dependency = .product(name: "ArgumentParser", package: "swift-argument-parser")
let collections: Target.Dependency = .product(name: "Collections", package: "swift-collections")
let algorithms: Target.Dependency = .product(name: "Algorithms", package: "swift-algorithms")
let asyncAlgorithms: Target.Dependency = .product(name: "AsyncAlgorithms", package: "swift-async-algorithms")
let numerics: Target.Dependency = .product(name: "Numerics", package: "swift-numerics")
let logging: Target.Dependency = .product(name: "Logging", package: "swift-log")
let netSupport: Target.Dependency = "NetSupport"
let swiftSyntax: Target.Dependency = .product(name: "SwiftSyntax", package: "swift-syntax")
let swiftParser: Target.Dependency = .product(name: "SwiftParser", package: "swift-syntax")
let swiftSyntaxBuilder: Target.Dependency = .product(name: "SwiftSyntaxBuilder", package: "swift-syntax")

let sections: [(folder: String, uses: [Target.Dependency], lessons: [String])] = [
    ("01_foundation", [], [
        "001_date_now",
        "002_time_intervals",
        "003_calendar_components",
        "004_date_arithmetic",
        "005_time_zones",
        "006_locale",
        "007_uuid",
        "008_url_components",
        "009_data_and_bytes",
        "010_base64_and_hex",
        "011_measurement",
        "012_decimal",
    ]),
    ("02_formatting_and_text", [], [
        "013_format_style_numbers",
        "014_format_style_dates",
        "015_format_style_lists_and_durations",
        "016_relative_dates",
        "017_parsing_with_format_styles",
        "018_byte_counts_and_measurements",
        "019_attributed_string",
        "020_regex_literals",
        "021_regex_captures",
        "022_regex_builder",
        "023_regex_transforms",
        "024_searching_and_replacing",
        "025_comparing_text",
        "026_localized_strings",
    ]),
    ("03_codable", [], [
        "027_encoding_json",
        "028_decoding_json",
        "029_coding_keys",
        "030_key_strategies",
        "031_date_strategies",
        "032_missing_and_default_values",
        "033_nested_containers",
        "034_custom_encode_and_decode",
        "035_enums_in_json",
        "036_polymorphic_json",
        "037_decoding_errors",
        "038_property_lists",
        "039_untyped_json",
        "040_codable_property_wrappers",
    ]),
    ("04_files_and_processes", [], [
        "041_file_paths",
        "042_reading_and_writing_files",
        "043_directories",
        "044_file_attributes",
        "045_temporary_files",
        "046_reading_line_by_line",
        "047_file_handle",
        "048_command_line_arguments",
        "049_environment_and_process_info",
        "050_running_processes",
        "051_capturing_output",
        "052_pipes_between_processes",
        "053_exit_codes_and_signals",
    ]),
    ("05_concurrency", [], [
        "054_async_functions",
        "055_suspension_points",
        "056_async_let",
        "057_tasks",
        "058_task_groups",
        "059_cancellation",
        "060_sleep_and_timeouts",
        "061_actors",
        "062_actor_reentrancy",
        "063_sendable",
        "064_main_actor",
        "065_global_actors",
        "066_isolation",
        "067_task_local_values",
        "068_continuations",
        "069_mutex_and_atomics",
        "070_detached_tasks_and_priority",
        "071_structured_and_unstructured",
        "072_where_async_code_runs",
        "073_parallel_work",
    ]),
    ("06_async_sequences", [asyncAlgorithms], [
        "074_async_sequence",
        "075_custom_async_sequence",
        "076_async_stream",
        "077_async_throwing_stream",
        "078_stream_buffering",
        "079_async_sequence_operators",
        "080_merge",
        "081_zip_and_combine_latest",
        "082_debounce_and_throttle",
        "083_async_channel",
        "084_chunks_and_timers",
        "085_async_bytes_and_lines",
        "086_event_pipeline",
    ]),
    ("07_networking", [netSupport], [
        "087_urls_and_requests",
        "088_local_test_server",
        "089_url_session_data",
        "090_status_codes_and_errors",
        "091_getting_json",
        "092_posting_json",
        "093_headers_and_query",
        "094_downloads_and_progress",
        "095_streaming_bytes",
        "096_timeouts_and_retries",
        "097_api_client",
        "098_cancelling_requests",
    ]),
    ("08_testing", [], [
        "099_first_test",
        "100_expect_and_require",
        "101_test_suites",
        "102_parameterized_tests",
        "103_testing_errors",
        "104_async_tests",
        "105_traits_and_tags",
        "106_disabled_and_known_issues",
        "107_setup_and_teardown",
        "108_testing_with_fakes",
        "109_confirmations",
        "110_exit_tests",
    ]),
    ("09_argument_parser", [argumentParser], [
        "111_parsable_command",
        "112_arguments",
        "113_options",
        "114_flags",
        "115_validation",
        "116_custom_types",
        "117_help_text",
        "118_subcommands",
        "119_async_commands",
        "120_option_groups",
        "121_errors_and_exit_codes",
    ]),
    ("10_collections_package", [collections], [
        "122_deque",
        "123_ordered_set",
        "124_ordered_dictionary",
        "125_heap",
        "126_bit_set",
        "127_bit_array",
        "128_tree_set",
        "129_tree_dictionary",
        "130_scheduling_with_a_heap",
        "131_lru_cache",
    ]),
    ("11_algorithms_and_numerics", [algorithms, numerics], [
        "132_chunks_and_windows",
        "133_combinations_and_permutations",
        "134_uniqued",
        "135_chain_and_product",
        "136_cycle_and_striding",
        "137_min_max_and_samples",
        "138_indexed_and_adjacent_pairs",
        "139_split_and_trim",
        "140_partition_and_rotate",
        "141_real_functions",
        "142_complex_numbers",
        "143_approximate_equality",
        "144_seeded_random_numbers",
        "145_statistics_pipeline",
    ]),
    ("12_observation_and_combine", [], [
        "146_observable",
        "147_observation_tracking",
        "148_observations_as_a_sequence",
        "149_publishers",
        "150_subscribers_and_cancellables",
        "151_subjects",
        "152_combine_operators",
        "153_combining_publishers",
        "154_schedulers_and_timing",
        "155_errors_in_combine",
        "156_combine_and_async",
        "157_notification_center",
    ]),
    ("13_crypto_and_security", [], [
        "158_hashing",
        "159_hmac",
        "160_symmetric_keys",
        "161_aes_gcm",
        "162_chacha_poly",
        "163_signatures",
        "164_key_agreement",
        "165_secure_random",
        "166_key_derivation",
        "167_keychain",
    ]),
    ("14_logging_and_diagnostics", [logging], [
        "168_swift_log",
        "169_levels_and_metadata",
        "170_custom_log_handler",
        "171_os_logger",
        "172_privacy_in_logs",
        "173_signposts",
        "174_measuring_time",
        "175_dump_and_mirror",
    ]),
    ("15_macros", [swiftSyntax, swiftParser, swiftSyntaxBuilder], [
        "176_using_macros",
        "177_first_macro",
        "178_macro_diagnostics",
        "179_macro_arguments",
        "180_peer_macros",
        "181_member_macros",
        "182_accessor_macros",
        "183_extension_macros",
    ]),
    ("16_programs", [argumentParser, collections, algorithms, asyncAlgorithms, logging], [
        "184_word_frequencies",
        "185_json_query",
        "186_file_organizer",
        "187_concurrent_downloader",
        "188_todo_list",
        "189_log_analyzer",
        "190_markdown_to_html",
    ]),
]

enum ModuleKind {
    case library // an ordinary module the lesson imports
    case macro   // a compiler plug-in that implements macros
}

// Lessons that are a folder rather than a single file. All the files directly
// inside the folder make one program; each folder listed here inside it is a
// separate module. A library module may use the macros of any macro module
// listed before it in the same lesson.
let folderLessons: [String: [(name: String, kind: ModuleKind)]] = [
    "177_first_macro": [("StringifyMacros", .macro), ("Stringify", .library)],
    "178_macro_diagnostics": [("CheckedURLMacros", .macro), ("CheckedURL", .library)],
    "179_macro_arguments": [("CompileTimeMacros", .macro), ("CompileTime", .library)],
    "180_peer_macros": [("AddAsyncMacros", .macro), ("AddAsync", .library)],
    "181_member_macros": [("CaseChecksMacros", .macro), ("CaseChecks", .library)],
    "182_accessor_macros": [("SettingMacros", .macro), ("Setting", .library)],
    "183_extension_macros": [("AutoDescriptionMacros", .macro), ("AutoDescription", .library)],
]

let swiftSyntaxMacros: [Target.Dependency] = [
    .product(name: "SwiftSyntax", package: "swift-syntax"),
    .product(name: "SwiftSyntaxBuilder", package: "swift-syntax"),
    .product(name: "SwiftSyntaxMacros", package: "swift-syntax"),
    .product(name: "SwiftCompilerPlugin", package: "swift-syntax"),
    .product(name: "SwiftDiagnostics", package: "swift-syntax"),
]

var targets: [Target] = [
    .target(name: "QuizSupport", path: "QuizSupport"),
    .target(name: "NetSupport", path: "NetSupport"),
]

// Sections whose lessons are tests rather than programs.
let testSections: Set<String> = ["08_testing"]

// Sections without a quiz.
let noQuiz: Set<String> = ["16_programs"]

for (folder, uses, lessons) in sections where onlySections.isEmpty || onlySections.contains(folder) {
    let hasQuiz = !noQuiz.contains(folder)

    // Every file is in exactly one target, so each target leaves out the files
    // that belong to the others.
    let everything = lessons.map { folderLessons[$0] != nil ? $0 : "\($0).swift" }
        + (hasQuiz ? ["quiz.swift", "quiz_answers.swift"] : [])

    for lesson in lessons {
        if let modules = folderLessons[lesson] {
            let path = "\(folder)/\(lesson)"
            var macros: [Target.Dependency] = []
            for module in modules {
                switch module.kind {
                case .macro:
                    targets.append(.macro(
                        name: module.name,
                        dependencies: swiftSyntaxMacros,
                        path: "\(path)/\(module.name)"
                    ))
                    macros.append(.target(name: module.name))
                case .library:
                    targets.append(.target(
                        name: module.name,
                        dependencies: uses + macros,
                        path: "\(path)/\(module.name)"
                    ))
                }
            }
            let libraries: [Target.Dependency] = modules
                .filter { $0.kind == ModuleKind.library }
                .map { .target(name: $0.name) }
            targets.append(.executableTarget(
                name: lesson,
                dependencies: uses + libraries,
                path: path,
                exclude: modules.map { $0.name }
            ))
        } else {
            let file = "\(lesson).swift"
            let exclude = everything.filter { $0 != file }
            if testSections.contains(folder) {
                targets.append(.testTarget(
                    name: lesson,
                    dependencies: uses,
                    path: folder,
                    exclude: exclude,
                    sources: [file]
                ))
            } else {
                targets.append(.executableTarget(
                    name: lesson,
                    dependencies: uses,
                    path: folder,
                    exclude: exclude,
                    sources: [file]
                ))
            }
        }
    }

    if hasQuiz {
        targets.append(.executableTarget(
            name: "quiz_\(folder)",
            dependencies: ["QuizSupport"] + uses,
            path: folder,
            exclude: everything.filter { $0 != "quiz.swift" },
            sources: ["quiz.swift"]
        ))
    }
}

let package = Package(
    name: "LearnSwiftExtrasByExamples",
    platforms: [.macOS(.v26), .iOS(.v26)],
    dependencies: [
        .package(url: "https://github.com/apple/swift-argument-parser", from: "1.8.0"),
        .package(url: "https://github.com/apple/swift-collections", from: "1.7.0"),
        .package(url: "https://github.com/apple/swift-algorithms", from: "1.2.0"),
        .package(url: "https://github.com/apple/swift-async-algorithms", from: "1.1.0"),
        .package(url: "https://github.com/apple/swift-numerics", from: "1.1.0"),
        .package(url: "https://github.com/apple/swift-log", from: "1.18.0"),
        .package(url: "https://github.com/swiftlang/swift-syntax", from: "604.0.0"),
    ],
    targets: targets
)
