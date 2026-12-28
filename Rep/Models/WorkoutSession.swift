import Foundation
import SwiftData

@Model
final class WorkoutSession {
    var id: UUID
    var templateID: String
    var locationRaw: String
    var durationMinutes: Int
    var snapshotData: Data
    var currentItemIndex: Int
    var startedAt: Date
    var completedAt: Date?
    var statusRaw: String

    init(templateID: String, location: TrainingLocation, snapshot: WorkoutPlanSnapshot) {
        self.id = UUID()
        self.templateID = templateID
        self.locationRaw = location.rawValue
        self.durationMinutes = snapshot.duration.rawValue
        self.snapshotData = (try? JSONEncoder().encode(snapshot)) ?? Data()
        self.currentItemIndex = 0
        self.startedAt = Date()
        self.completedAt = nil
        self.statusRaw = "active"
    }

    var location: TrainingLocation { TrainingLocation(rawValue: locationRaw) ?? .home }
    var isActive: Bool { statusRaw == "active" }
    var snapshot: WorkoutPlanSnapshot? { try? JSONDecoder().decode(WorkoutPlanSnapshot.self, from: snapshotData) }

    func replace(itemID: UUID, with exercise: Exercise) {
        guard var snapshot, let index = snapshot.items.firstIndex(where: { $0.id == itemID }) else { return }
        snapshot.items[index].exerciseID = exercise.id
        snapshot.items[index].reps = exercise.reps
        snapshotData = (try? JSONEncoder().encode(snapshot)) ?? snapshotData
    }

    func finish() {
        statusRaw = "completed"
        completedAt = Date()
    }

    func discard() {
        statusRaw = "discarded"
        completedAt = Date()
    }
}
