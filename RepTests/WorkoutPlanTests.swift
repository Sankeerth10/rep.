import XCTest
@testable import Rep

final class WorkoutPlanTests: XCTestCase {
    func testEveryTemplateAndDurationHasAllThreePhases() {
        for template in WorkoutCatalog.templates {
            for duration in WorkoutDuration.allCases {
                let plan = WorkoutPlanBuilder.build(templateID: template.id, duration: duration, doorAnchorAvailable: false)
                XCTAssertTrue(plan.items.contains { $0.phase == .warmup }, "Missing warm-up for \(template.id) at \(duration.rawValue)")
                XCTAssertTrue(plan.items.contains { $0.phase == .strength }, "Missing strength for \(template.id) at \(duration.rawValue)")
                XCTAssertTrue(plan.items.contains { $0.phase == .cooldown }, "Missing cool down for \(template.id) at \(duration.rawValue)")
                XCTAssertLessThanOrEqual(plan.items.filter { $0.phase == .strength }.count, duration.strengthExerciseCount)
            }
        }
    }

    func testDoorAnchorExercisesAreOptIn() {
        for template in WorkoutCatalog.templates where template.location == .home {
            let plan = WorkoutPlanBuilder.build(templateID: template.id, duration: .ninety, doorAnchorAvailable: false)
            let exercises = plan.items.compactMap { ExerciseLibrary.find($0.exerciseID) }
            XCTAssertFalse(exercises.contains(where: \.requiresDoorAnchor))
        }
        let enabled = WorkoutPlanBuilder.build(templateID: "home_upper_core", duration: .ninety, doorAnchorAvailable: true)
        XCTAssertTrue(enabled.items.contains { $0.exerciseID == "band_pulldown" })
    }

    func testDefaultWeekKeepsGymHomeSplitAndRecovery() {
        XCTAssertEqual(WeeklyPlan.defaultDays.map(\.location), [.home, .home, .gym, .rest, .home, .gym, .rest])
        XCTAssertEqual(WeeklyPlan.defaultDays.first?.templateID, "home_upper_core")
        XCTAssertEqual(WeeklyPlan.defaultDays[1].templateID, "home_legs_core")
    }

    func testEveryCatalogExerciseHasBundledVideo() {
        for exercise in ExerciseLibrary.all {
            guard let mediaName = exercise.mediaName else {
                XCTFail("Missing media name for \(exercise.id)")
                continue
            }
            XCTAssertNotNil(Bundle.main.url(forResource: mediaName, withExtension: "mp4"), "Missing bundled video for \(exercise.id)")
        }
    }

    func testBalancedUpperPlanContainsPushAndPull() {
        for templateID in ["gym_lower_push", "home_upper_core"] {
            let patterns = Set(WorkoutCatalog.exercises(for: templateID).map(\.resolvedPattern))
            XCTAssertTrue(patterns.contains(.push))
            XCTAssertTrue(patterns.contains(.pull))
        }
    }
}
