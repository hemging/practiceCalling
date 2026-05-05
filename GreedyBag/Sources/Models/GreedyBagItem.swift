import Foundation
import SwiftData

@Model
final class GreedyBagItem {
    var id: UUID
    var imagePath: String      // App sandbox local path
    var price: Int             // KRW, user input
    var savedAt: Date          // When recorded
    var purchasedAt: Date?     // nil = resisted, non-nil = purchased
    var createdAt: Date

    init(imagePath: String, price: Int) {
        self.id = UUID()
        self.imagePath = imagePath
        self.price = price
        self.savedAt = Date()
        self.purchasedAt = nil
        self.createdAt = Date()
    }

    var isPurchased: Bool { purchasedAt != nil }

    var monthKey: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy.MM"
        return formatter.string(from: savedAt)
    }

    var displayDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy.MM.dd"
        return formatter.string(from: savedAt)
    }
}

// MARK: - Level system (based on monthly total amount)
func greedyLevel(for amount: Int) -> Int {
    switch amount {
    case 0:           return 0
    case ..<50000:    return 1
    case ..<200000:   return 2
    case ..<500000:   return 3
    default:          return 4
    }
}
