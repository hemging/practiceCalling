import SwiftData
import Foundation

// MARK: - SwiftData 모델

@Model
class PracticeRecord {

    // 시나리오 정보
    var title: String
    var partnerRole: String
    var goal: String
    var mood: String

    // 사용자 설정값
    var tension: Int
    var concerns: [String]
    var mode: String  // "script" or "prompt"

    // WrapUp 노트
    var note: String

    // 저장 시각 (= Practice Complete 완료 시각)
    var createdAt: Date

    init(
        title: String,
        partnerRole: String,
        goal: String,
        mood: String,
        tension: Int,
        concerns: [String],
        mode: String,
        note: String
    ) {
        self.title = title
        self.partnerRole = partnerRole
        self.goal = goal
        self.mood = mood
        self.tension = tension
        self.concerns = concerns
        self.mode = mode
        self.note = note
        self.createdAt = Date()
    }
}
