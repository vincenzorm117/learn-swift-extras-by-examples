// 036: JSON with several kinds of item
//
// A list in JSON often mixes kinds of item, with a field such as "type"
// saying which one each is. In Swift, model this as an enum with one case per
// kind. Its init(from:) reads the "type" first, then decodes the rest of the
// same object as the matching struct.
//
// Run: ./run 36

import Foundation

struct TextBlock: Codable {
    var body: String
}

struct ImageBlock: Codable {
    var url: String
    var width: Int
}

enum Block: Codable {
    case text(TextBlock)
    case image(ImageBlock)

    enum CodingKeys: String, CodingKey { case type }

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let type = try container.decode(String.self, forKey: .type)
        switch type {
        case "text": self = .text(try TextBlock(from: decoder)) // the same object again
        case "image": self = .image(try ImageBlock(from: decoder))
        default:
            throw DecodingError.dataCorruptedError(forKey: .type, in: container, debugDescription: "unknown block type \(type)")
        }
    }

    func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case .text(let block):
            try container.encode("text", forKey: .type)
            try block.encode(to: encoder) // adds its own keys to the same object
        case .image(let block):
            try container.encode("image", forKey: .type)
            try block.encode(to: encoder)
        }
    }
}

let json = """
[
  {"type": "text", "body": "Hello"},
  {"type": "image", "url": "cat.png", "width": 640},
  {"type": "text", "body": "Bye"}
]
"""

let blocks = try JSONDecoder().decode([Block].self, from: Data(json.utf8))
for block in blocks {
    switch block {
    case .text(let text): print("text:", text.body)
    case .image(let image): print("image:", image.url, image.width)
    }
}
// text: Hello
// image: cat.png 640
// text: Bye

let encoder = JSONEncoder()
encoder.outputFormatting = .sortedKeys
print(String(decoding: try encoder.encode(blocks[1]), as: UTF8.self)) // {"type":"image","url":"cat.png","width":640}

// TRY IT: add a "quote" block with "text" and "author" fields.
