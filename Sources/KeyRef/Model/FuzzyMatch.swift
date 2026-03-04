import Foundation

struct FuzzyMatchResult {
    let score: Int
    let matchedIndices: [Int]
}

enum FuzzyMatch {
    static func match(pattern: String, in text: String) -> FuzzyMatchResult? {
        let pattern = pattern.lowercased()
        let text = text.lowercased()
        let patternChars = Array(pattern)
        let textChars = Array(text)

        guard !pattern.isEmpty else {
            return FuzzyMatchResult(score: 0, matchedIndices: [])
        }

        var matchedIndices: [Int] = []
        var patternIdx = 0
        var score = 0
        var lastMatchIdx = -1

        for (textIdx, char) in textChars.enumerated() {
            guard patternIdx < patternChars.count else { break }

            if char == patternChars[patternIdx] {
                matchedIndices.append(textIdx)

                // Consecutive match bonus
                if textIdx == lastMatchIdx + 1 {
                    score += 8
                }

                // Word boundary bonus
                if textIdx == 0 {
                    score += 10
                } else {
                    let prev = textChars[textIdx - 1]
                    if prev == " " || prev == "-" || prev == "_" || prev == ":" {
                        score += 10
                    }
                    // Camel case boundary
                    if prev.isLowercase && char.isUppercase {
                        score += 8
                    }
                }

                // Position bonus (earlier matches are better)
                score += max(0, 5 - textIdx)

                // Base match score
                score += 1

                lastMatchIdx = textIdx
                patternIdx += 1
            }
        }

        guard patternIdx == patternChars.count else { return nil }

        return FuzzyMatchResult(score: score, matchedIndices: matchedIndices)
    }

    static func matchBinding(_ binding: Keybinding, query: String) -> FuzzyMatchResult? {
        var bestResult: FuzzyMatchResult?

        // Match against description
        if let result = match(pattern: query, in: binding.description) {
            bestResult = result
        }

        // Match against keys (joined)
        let keysText = binding.keys.joined(separator: " ")
        if let result = match(pattern: query, in: keysText) {
            let boosted = FuzzyMatchResult(
                score: result.score + 5,
                matchedIndices: result.matchedIndices
            )
            if bestResult == nil || boosted.score > bestResult!.score {
                bestResult = boosted
            }
        }

        // Match against tags
        if let tags = binding.tags {
            let tagsText = tags.joined(separator: " ")
            if let result = match(pattern: query, in: tagsText) {
                if bestResult == nil || result.score > bestResult!.score {
                    bestResult = result
                }
            }
        }

        return bestResult
    }
}
