import Foundation
import SwiftUI

enum TrainingLocation: String, Codable, CaseIterable, Identifiable {
    case gym = "Gym", home = "Home", rest = "Rest"
    var id: String { rawValue }
    var symbol: String { switch self { case .gym: "dumbbell"; case .home: "house"; case .rest: "moon.zzz" } }
}

struct ScheduledDay: Codable {
    var location: TrainingLocation
    var templateID: String
}

struct WorkoutTemplate: Identifiable {
    let id: String
    let title: String
    let location: TrainingLocation
    let focus: String
    let duration: String
    let summary: String
    let whenToUse: String
    let exerciseIDs: [String]
}

enum WorkoutCatalog {
    static let templates: [WorkoutTemplate] = [
        .init(id: "gym_lower_push", title: "Gym A", location: .gym, focus: "Balanced Upper", duration: "30-90 min", summary: "Chest, back, shoulders, and arms with equal push and pull work.", whenToUse: "Use as your first gym workout of the week, especially on Wednesday.", exerciseIDs: ["chest_press", "seated_row", "lat_pulldown", "shoulder_press", "dumbbell_incline_press", "dumbbell_row", "lateral_raise", "dumbbell_curl"]),
        .init(id: "gym_pull_legs", title: "Gym B", location: .gym, focus: "Legs + Upper Finish", duration: "30-90 min", summary: "Quad, hamstring, glute, and calf work followed by upper-body accessories.", whenToUse: "Use as your second gym workout of the week, especially on Saturday.", exerciseIDs: ["leg_press", "leg_curl", "goblet_squat", "leg_extension", "band_calf_raise", "seated_row", "chest_press", "cable_triceps_pushdown"]),
        .init(id: "gym_full_body", title: "Gym C", location: .gym, focus: "Full Body Athletic", duration: "30-90 min", summary: "Balanced full-body work when you add a third gym day.", whenToUse: "Use if you switch to three gym days or need one catch-up session.", exerciseIDs: ["leg_press", "chest_press", "seated_row", "leg_curl", "shoulder_press", "lat_pulldown", "band_calf_raise", "plank"]),
        .init(id: "gym_lower_extra", title: "Gym D", location: .gym, focus: "Lower + Calves", duration: "30-90 min", summary: "Extra lower-body volume without neglecting posture and core.", whenToUse: "Use when you move to four gym days or want a leg-priority week.", exerciseIDs: ["goblet_squat", "leg_press", "leg_extension", "leg_curl", "band_calf_raise", "dumbbell_row", "side_plank"]),
        .init(id: "home_legs_core", title: "Home A", location: .home, focus: "Legs + Calves", duration: "30-90 min", summary: "Quad, hamstring, glute, calf, and trunk work at home.", whenToUse: "Use as your dedicated home lower-body day.", exerciseIDs: ["bodyweight_squat", "reverse_lunge", "band_leg_curl", "glute_bridge", "band_calf_raise", "side_plank", "plank"]),
        .init(id: "home_upper_core", title: "Home B", location: .home, focus: "Upper + Core", duration: "30-90 min", summary: "Balanced pushing and band pulling with shoulders, triceps, and core.", whenToUse: "Use after a rest day or before the home lower-body day.", exerciseIDs: ["push_up", "band_seated_row", "incline_push_up", "band_rear_delt_row", "band_overhead_triceps", "plank", "side_plank", "band_pulldown"]),
        .init(id: "home_athletic", title: "Home C", location: .home, focus: "Athletic Full Body", duration: "30-90 min", summary: "A balanced full-body session with conditioning and a calf finish.", whenToUse: "Use as the final home workout of the week.", exerciseIDs: ["reverse_lunge", "push_up", "band_seated_row", "glute_bridge_march", "band_rear_delt_row", "band_calf_raise", "plank", "band_triceps_pushdown"])
    ]
    static func templates(for location: TrainingLocation) -> [WorkoutTemplate] { templates.filter { $0.location == location } }
    static func template(_ id: String) -> WorkoutTemplate? { templates.first { $0.id == id } }
    static func exercises(for id: String) -> [Exercise] { template(id)?.exerciseIDs.compactMap(ExerciseLibrary.find) ?? [] }
}

struct PlanPreferences: Codable {
    var gymDaysPerWeek: Int
    var homeDaysPerWeek: Int
    var duration: String
    var goal: String
    var doorAnchorAvailable: Bool?

    static let personalDefault = PlanPreferences(
        gymDaysPerWeek: 2,
        homeDaysPerWeek: 3,
        duration: "30-90 min",
        goal: "Athletic body + strong quads and calves",
        doorAnchorAvailable: false
    )

    var totalDays: Int { gymDaysPerWeek + homeDaysPerWeek }
}

struct SplitPreset: Identifiable {
    let id: String
    let title: String
    let gymDays: Int
    let homeDays: Int
    let days: [ScheduledDay]

    var subtitle: String {
        "\(gymDays) gym + \(homeDays) home + \(7 - gymDays - homeDays) rest"
    }
}

@MainActor
final class WeeklyPlan: ObservableObject {
    static let defaultDays: [ScheduledDay] = [
        .init(location: .home, templateID: "home_upper_core"),
        .init(location: .home, templateID: "home_legs_core"),
        .init(location: .gym, templateID: "gym_lower_push"),
        .init(location: .rest, templateID: ""),
        .init(location: .home, templateID: "home_athletic"),
        .init(location: .gym, templateID: "gym_pull_legs"),
        .init(location: .rest, templateID: "")
    ]

    static let splitPresets: [SplitPreset] = [
        .init(
            id: "one_gym_four_home",
            title: "Mostly home",
            gymDays: 1,
            homeDays: 4,
            days: [
                .init(location: .home, templateID: "home_legs_core"),
                .init(location: .home, templateID: "home_upper_core"),
                .init(location: .rest, templateID: ""),
                .init(location: .home, templateID: "home_athletic"),
                .init(location: .home, templateID: "home_legs_core"),
                .init(location: .gym, templateID: "gym_lower_push"),
                .init(location: .rest, templateID: "")
            ]
        ),
        .init(
            id: "two_gym_three_home",
            title: "Current",
            gymDays: 2,
            homeDays: 3,
            days: defaultDays
        ),
        .init(
            id: "three_gym_two_home",
            title: "More gym",
            gymDays: 3,
            homeDays: 2,
            days: [
                .init(location: .home, templateID: "home_legs_core"),
                .init(location: .gym, templateID: "gym_lower_push"),
                .init(location: .home, templateID: "home_upper_core"),
                .init(location: .rest, templateID: ""),
                .init(location: .gym, templateID: "gym_pull_legs"),
                .init(location: .gym, templateID: "gym_full_body"),
                .init(location: .rest, templateID: "")
            ]
        ),
        .init(
            id: "four_gym_one_home",
            title: "Gym focus",
            gymDays: 4,
            homeDays: 1,
            days: [
                .init(location: .gym, templateID: "gym_lower_push"),
                .init(location: .home, templateID: "home_upper_core"),
                .init(location: .gym, templateID: "gym_pull_legs"),
                .init(location: .rest, templateID: ""),
                .init(location: .gym, templateID: "gym_full_body"),
                .init(location: .gym, templateID: "gym_lower_extra"),
                .init(location: .rest, templateID: "")
            ]
        )
    ]

    @Published var preferences: PlanPreferences {
        didSet { savePreferences() }
    }
    @Published var days: [ScheduledDay] {
        didSet { save() }
    }
    private static let key = "rep.weeklyPlan.v4"
    private static let preferencesKey = "rep.planPreferences.v1"
    init() {
        if let data = UserDefaults.standard.data(forKey: Self.preferencesKey),
           let decoded = try? JSONDecoder().decode(PlanPreferences.self, from: data) {
            preferences = decoded
        } else {
            preferences = .personalDefault
        }
        if let data = UserDefaults.standard.data(forKey: Self.key),
           let decoded = try? JSONDecoder().decode([ScheduledDay].self, from: data), decoded.count == 7 {
            days = decoded
        } else {
            days = Self.defaultDays
        }
    }
    var todayIndex: Int {
        (Calendar.current.component(.weekday, from: Date()) + 5) % 7
    }
    var todayAssignment: ScheduledDay {
        days.indices.contains(todayIndex) ? days[todayIndex] : Self.defaultDays[todayIndex]
    }
    func setLocation(_ location: TrainingLocation, for index: Int) {
        guard days.indices.contains(index) else { return }
        days[index] = .init(location: location, templateID: WorkoutCatalog.templates(for: location).first?.id ?? "")
        updatePreferenceCounts()
    }
    func setTemplate(_ id: String, for index: Int) {
        guard days.indices.contains(index), let template = WorkoutCatalog.template(id), template.location == days[index].location else { return }
        days[index].templateID = id
    }
    func applyPreset(_ preset: SplitPreset) {
        days = preset.days
        preferences.gymDaysPerWeek = preset.gymDays
        preferences.homeDaysPerWeek = preset.homeDays
    }
    private func updatePreferenceCounts() {
        preferences.gymDaysPerWeek = days.filter { $0.location == .gym }.count
        preferences.homeDaysPerWeek = days.filter { $0.location == .home }.count
    }
    private func save() { if let data = try? JSONEncoder().encode(days) { UserDefaults.standard.set(data, forKey: Self.key) } }
    private func savePreferences() { if let data = try? JSONEncoder().encode(preferences) { UserDefaults.standard.set(data, forKey: Self.preferencesKey) } }
}

enum MuscleGroup: String, CaseIterable, Identifiable {
    case chest = "Chest", back = "Back", shoulders = "Shoulders", arms = "Arms", legs = "Legs", core = "Core", mobility = "Mobility"
    var id: String { rawValue }
    var symbol: String { switch self { case .chest: "figure.strengthtraining.traditional"; case .back: "figure.rower"; case .shoulders: "figure.boxing"; case .arms: "dumbbell"; case .legs: "figure.walk"; case .core: "figure.core.training"; case .mobility: "figure.cooldown" } }
}
