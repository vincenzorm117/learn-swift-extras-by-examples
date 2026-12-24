// 116: Your own types as arguments: ExpressibleByArgument
//
// Any type that conforms to ExpressibleByArgument can be an argument or an
// option. A String-backed enum gets the conformance almost for free, and if
// it is also CaseIterable, --help lists its values. For other types, write
// init?(argument:) and return nil for text you cannot read.
//
// Run: ./run 116
// Also try: ./run 116 1920x1080 --unit cm and ./run 116 big

import ArgumentParser

enum Unit: String, ExpressibleByArgument, CaseIterable {
    case px, cm, inch
}

struct Size: ExpressibleByArgument {
    let width: Int
    let height: Int

    // Reads text such as "800x600".
    init?(argument: String) {
        let parts = argument.split(separator: "x")
        guard parts.count == 2,
              let width = Int(parts[0]), let height = Int(parts[1]),
              width > 0, height > 0
        else { return nil }
        self.width = width
        self.height = height
    }

    // The default value is shown in help with this text.
    var defaultValueDescription: String { "\(width)x\(height)" }

    init(width: Int, height: Int) {
        self.width = width
        self.height = height
    }
}

struct Screen: ParsableCommand {
    @Argument var size = Size(width: 800, height: 600)
    @Option var unit: Unit = .px
    @Option var dpi = 96.0 // Double already conforms

    mutating func run() {
        let factor = switch unit {
        case .px: 1.0
        case .inch: 1 / dpi
        case .cm: 2.54 / dpi
        }
        let width = Double(size.width) * factor
        let height = Double(size.height) * factor
        print("\(width.rounded(toPlaces: 1)) x \(height.rounded(toPlaces: 1)) \(unit.rawValue)")
    }
}

extension Double {
    func rounded(toPlaces places: Int) -> Double {
        var scale = 1.0
        for _ in 0..<places { scale *= 10 }
        return (self * scale).rounded() / scale
    }
}

Screen.main()

// ./run 116                         800.0 x 600.0 px
// ./run 116 1920x1080 --unit cm     50.8 x 28.6 cm
// ./run 116 960x480 --unit inch     10.0 x 5.0 inch
// ./run 116 big                     Error: The value 'big' is invalid for '<size>'
// ./run 116 --unit mm               Error: The value 'mm' is invalid for '--unit <unit>'.
//                                   Please provide one of 'px', 'cm' or 'inch'.
// ./run 116 --help                  lists the units: (values: px, cm, inch; default: px)

// TRY IT: add a case `mm` to Unit. What else has to change for it to work?
