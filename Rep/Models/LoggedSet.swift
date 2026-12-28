import Foundation
import SwiftData

@Model
final class LoggedSet {
    var id: UUID
    var date: Date
    var sessionID: UUID
    var exerciseID: String
    var setNumber: Int
    var weightLB: Double
    var reps: Int
    var isCompleted: Bool = true

    init(sessionID: UUID, exerciseID: String, setNumber: Int, weightLB: Double, reps: Int, isCompleted: Bool = true) {
        self.id = UUID()
        self.date = Date()
        self.sessionID = sessionID
        self.exerciseID = exerciseID
        self.setNumber = setNumber
        self.weightLB = weightLB
        self.reps = reps
        self.isCompleted = isCompleted
    }
}
