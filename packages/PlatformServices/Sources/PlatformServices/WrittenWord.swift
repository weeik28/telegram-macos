import Foundation

struct WrittenWord {
    private static let addresses = try? NSRegularExpression(pattern: #"(?:[a-z][a-z0-9+.-]*://|(?<!\w)www\.)[!-~\uFFFC]+|[!-~]*@[!-~]+|(?<![!-~])[#/$][a-z0-9_]+(?!\w)|(?<!\w)(?:[a-z0-9-]+\.)+[a-z]{2,}(?!\w)(?:[/?][!-~\uFFFC]*)?"#)

    let system: WritingSystem
    let text: String
    let length: Int

    static func words(in text: String) -> [WrittenWord] {
        func marksEmoji(_ scalar: Unicode.Scalar) -> Bool {
            !scalar.isASCII && (scalar.properties.isEmojiPresentation || scalar == "\u{FE0F}" || scalar == "\u{20E3}")
        }
        let separated = text.lazy.map { character -> Character in
            let scalars = character.unicodeScalars
            return scalars.first?.properties.isEmoji == true && scalars.contains(where: marksEmoji) ? "\u{FFFC}" : character
        }
        let source = text.unicodeScalars.contains(where: marksEmoji) ? String(separated) : text
        let normalized = source.precomposedStringWithCompatibilityMapping.lowercased()
        let matcher = normalized.utf8.contains { ".@#/$".utf8.contains($0) } ? addresses : nil
        let text = matcher?.stringByReplacingMatches(in: normalized, range: NSRange(location: 0, length: normalized.utf16.count), withTemplate: " ") ?? normalized
        var words: [WrittenWord] = [], letters: [Unicode.Scalar] = [], current: WritingSystem?, repeats = 0, hasDigits = false
        func finish() {
            if let system = current, system != .latin || !hasDigits {
                words.append(WrittenWord(system: system, text: String(String.UnicodeScalarView(letters)), length: letters.count))
            }
            (letters, current, hasDigits) = ([], nil, false)
        }
        for scalar in text.unicodeScalars where !isInvisible(scalar) {
            let category = scalar.properties.generalCategory
            if category == .decimalNumber {
                if current != .latin { finish() }
                hasDigits = true
            } else if let system = WritingSystem(scalar), isLetter(category) {
                if let current = current, current != system { finish() }
                current = system
                repeats = letters.last == scalar ? repeats + 1 : 1
                if repeats < 3 { letters.append(scalar) } else if repeats == 3 { letters.removeLast() }
            } else {
                finish()
            }
        }
        finish()
        return words
    }

    private static func isLetter(_ category: Unicode.GeneralCategory) -> Bool {
        switch category {
        case .uppercaseLetter, .lowercaseLetter, .titlecaseLetter, .modifierLetter, .otherLetter, .nonspacingMark, .spacingMark: return true
        default: return false
        }
    }

    private static func isInvisible(_ scalar: Unicode.Scalar) -> Bool {
        switch scalar.value {
        case 0xAD, 0x300 ... 0x36F, 0x640, 0x64B ... 0x65F, 0x670, 0x200B, 0x200D, 0xFE00 ... 0xFE0F: return true
        default: return false
        }
    }
}
