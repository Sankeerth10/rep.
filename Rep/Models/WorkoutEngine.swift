import Foundation

enum WorkoutDuration: Int, Codable, CaseIterable, Identifiable {
    case thirty = 30
    case fortyFive = 45
    case sixty = 60
    case seventyFive = 75
    case ninety = 90

    var id: Int { rawValue }
    var title: String { "\(rawValue) min" }

    var strengthExerciseCount: Int {
        switch self {
        case .thirty: 4
        case .fortyFive: 5
        case .sixty: 6
        case .seventyFive: 7
        case .ninety: 8
        }
    }

    var workingSets: Int {
        switch self {
        case .thirty: 2
        case .fortyFive, .sixty: 3
        case .seventyFive, .ninety: 4
        }
    }
}

struct WorkoutItemSnapshot: Codable, Identifiable, Hashable {
    var id: UUID
    var exerciseID: String
    var phase: WorkoutPhase
    var setCount: Int
    var reps: String
    var estimatedSeconds: Int

    init(exerciseID: String, phase: WorkoutPhase, setCount: Int, reps: String, estimatedSeconds: Int) {
        self.id = UUID()
        self.exerciseID = exerciseID
        self.phase = phase
        self.setCount = setCount
        self.reps = reps
        self.estimatedSeconds = estimatedSeconds
    }
}

struct WorkoutPlanSnapshot: Codable, Hashable {
    var templateID: String
    var duration: WorkoutDuration
    var createdAt: Date
    var items: [WorkoutItemSnapshot]

    var totalSets: Int { items.reduce(0) { $0 + $1.setCount } }
}

enum WorkoutPlanBuilder {
    static func build(templateID: String, duration: WorkoutDuration, doorAnchorAvailable: Bool) -> WorkoutPlanSnapshot {
        let template = WorkoutCatalog.template(templateID)
        let strengthPool = (template?.exerciseIDs ?? [])
            .compactMap(ExerciseLibrary.find)
            .filter { doorAnchorAvailable || !$0.requiresDoorAnchor }

        let strength = Array(strengthPool.prefix(duration.strengthExerciseCount)).map { exercise in
            WorkoutItemSnapshot(
                exerciseID: exercise.id,
                phase: .strength,
                setCount: duration.workingSets,
                reps: exercise.reps,
                estimatedSeconds: max(150, duration.workingSets * 105)
            )
        }

        let upperFocused = strengthPool.contains { [.push, .pull].contains($0.resolvedPattern) }
        let lowerFocused = strengthPool.contains { [.squat, .hinge, .lunge, .calves].contains($0.resolvedPattern) }
        var warmupIDs = ["jumping_jack"]
        if upperFocused { warmupIDs.append("band_shoulder_warmup") }
        if lowerFocused { warmupIDs.append("hip_circles") }
        if duration.rawValue >= 60 && upperFocused { warmupIDs.append("dynamic_chest_stretch") }

        var cooldownIDs: [String] = []
        if lowerFocused { cooldownIDs += ["quad_stretch", "hamstring_stretch", "calf_stretch"] }
        if upperFocused { cooldownIDs += ["lat_stretch"] }
        let cooldownLimit = duration == .thirty ? 2 : (duration == .fortyFive ? 3 : 4)

        let warmup = warmupIDs.compactMap(ExerciseLibrary.find).map {
            WorkoutItemSnapshot(exerciseID: $0.id, phase: .warmup, setCount: 1, reps: $0.reps, estimatedSeconds: $0.estimatedSeconds)
        }
        let cooldown = cooldownIDs.prefix(cooldownLimit).compactMap(ExerciseLibrary.find).map {
            WorkoutItemSnapshot(exerciseID: $0.id, phase: .cooldown, setCount: 1, reps: $0.reps, estimatedSeconds: $0.estimatedSeconds)
        }
        return WorkoutPlanSnapshot(templateID: templateID, duration: duration, createdAt: Date(), items: warmup + strength + cooldown)
    }

    static func alternatives(for exerciseID: String, location: TrainingLocation, doorAnchorAvailable: Bool) -> [Exercise] {
        guard let exercise = ExerciseLibrary.find(exerciseID) else { return [] }
        let candidates = exercise.alternativeIDs.isEmpty
            ? ExerciseLibrary.all.filter { $0.id != exercise.id && $0.resolvedPattern == exercise.resolvedPattern && $0.defaultPhase == .strength }
            : exercise.alternativeIDs.compactMap(ExerciseLibrary.find)
        return candidates
            .filter { candidate in
                let locationMatches = location == .gym || candidate.equipment == "Bodyweight" || candidate.equipment.contains("resistance band")
                return locationMatches && (doorAnchorAvailable || !candidate.requiresDoorAnchor) && candidate.mediaName != nil
            }
    }
}
