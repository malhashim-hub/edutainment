import Foundation

/// One multiplication question, like "7 × 8", along with its answer.
struct Question: Identifiable {
    let id = UUID()
    let left: Int
    let right: Int

    var text: String { "\(left) × \(right)" }
    var answer: Int { left * right }

    /// Makes `count` random questions using only the chosen times tables.
    ///
    /// Each chosen table is multiplied by 1 through 12. A question won't come
    /// back until every other possible question has been used once.
    static func generate(tables: Set<Int>, count: Int) -> [Question] {
        var allPairs = [(Int, Int)]()

        for table in tables {
            for multiplier in 1...12 {
                // Flip the order sometimes so kids see both 7 × 8 and 8 × 7.
                if Bool.random() {
                    allPairs.append((table, multiplier))
                } else {
                    allPairs.append((multiplier, table))
                }
            }
        }

        guard allPairs.isEmpty == false else { return [] }

        var questions = [Question]()
        var pool = allPairs.shuffled()

        while questions.count < count {
            if pool.isEmpty {
                // Used everything once, so refill. Avoid asking the same
                // question twice in a row across the refill.
                pool = allPairs.shuffled()
                if pool.count > 1, let last = questions.last, pool.last! == (last.left, last.right) {
                    pool.swapAt(0, pool.count - 1)
                }
            }

            let pair = pool.removeLast()
            questions.append(Question(left: pair.0, right: pair.1))
        }

        return questions
    }
}

/// Everything the player chooses on the settings screen.
struct GameSettings {
    static let allTables = Set(2...12)
    static let questionCounts = [5, 10, 20]
    static let buddies = ["🐶", "🐱", "🦁", "🐼", "🐸", "🐵", "🐰", "🦊", "🐧", "🐨"]

    var tables: Set<Int> = [2, 5, 10]
    var questionCount = 10
    var buddy = "🐶"
}
