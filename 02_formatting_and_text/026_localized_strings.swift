// 026: Localized strings
//
// Text shown to users should be written with String(localized:). Swift looks
// the text up in the app's string catalog for the user's language and falls
// back to the text itself if there is no translation. A plain command-line
// program has no catalog, so here the original text always comes back; the
// code stays the same once translations are added.
//
// Run: ./run 26

import Foundation

let title = String(localized: "Welcome back!")
print(title) // Welcome back!

// A comment tells the translator what the text is for.
let save = String(localized: "Save", comment: "Button that saves the document")
print(save) // Save

// Interpolated values are kept out of the key: this is looked up as
// "%lld new messages", so a translator can move the number around.
let count = 3
print(String(localized: "\(count) new messages")) // 3 new messages

// A key with separate default text, for when the same word means different
// things in different places.
print(String(localized: "menu.file.open", defaultValue: "Open")) // Open

// Automatic grammar: "inflect" picks the singular or plural form.
for n in [1, 4] {
    let text = AttributedString(localized: "^[\(n) file](inflect: true) copied")
    print(String(text.characters)) // 1 file copied, then 4 files copied
}

// A LocalizedStringResource holds the key and looks it up later, for
// example in the user's language rather than the program's.
let resource = LocalizedStringResource("Goodbye", comment: "Shown when quitting")
print(String(localized: resource)) // Goodbye

// TRY IT: use inflect with the words "item" and "person". Do both plurals come
// out right?
