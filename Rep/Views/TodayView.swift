import SwiftUI

struct TodayView: View {
    @Environment(\.colorScheme) private var scheme
    @EnvironmentObject private var plan: WeeklyPlan
    @State private var selectedLocation: TrainingLocation = .gym
    @AppStorage("rep.lastWorkoutDuration") private var selectedMinutes = 45
    let activeSession: WorkoutSession?
    let start: (String, WorkoutDuration) -> Void
    let resume: (WorkoutSession) -> Void

    private var templates: [WorkoutTemplate] { WorkoutCatalog.templates(for: selectedLocation) }
    private let dayNames = ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"]
    private var todayTemplate: WorkoutTemplate? { WorkoutCatalog.template(plan.todayAssignment.templateID) }
    private var splitSummary: String {
        "\(plan.preferences.gymDaysPerWeek) gym days + \(plan.preferences.homeDaysPerWeek) home days. Change the split anytime in Plan."
    }
    private var duration: WorkoutDuration { WorkoutDuration(rawValue: selectedMinutes) ?? .fortyFive }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("rep.").font(.system(size: 36, weight: .heavy, design: .rounded)).tracking(-2).foregroundStyle(RepTheme.accent(scheme))
                Text("YOUR PLAN").font(.caption2.bold()).tracking(2).foregroundStyle(RepTheme.secondary(scheme))
                Text("Pick today's workout.").font(.system(size: 30, weight: .bold, design: .rounded))

                if let activeSession {
                    RepCard {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("WORKOUT IN PROGRESS")
                                .font(.caption2.bold()).tracking(1.5).foregroundStyle(RepTheme.accent(scheme))
                            Text(WorkoutCatalog.template(activeSession.templateID)?.focus ?? "Workout")
                                .font(.title3.bold())
                            Text("Your exercise, reps, and completed sets are saved.")
                                .font(.subheadline).foregroundStyle(RepTheme.secondary(scheme))
                            RepPrimaryButton(title: "Resume workout") { resume(activeSession) }
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Time available").font(.headline)
                    Picker("Workout duration", selection: $selectedMinutes) {
                        ForEach(WorkoutDuration.allCases) { option in
                            Text("\(option.rawValue)").tag(option.rawValue)
                        }
                    }
                    .pickerStyle(.segmented)
                    Text("Includes warm-up, strength work, and cool down.")
                        .font(.caption).foregroundStyle(RepTheme.secondary(scheme))
                }

                RepCard {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("\(plan.preferences.totalDays) DAYS/WEEK · CHOOSE 30-90 MIN")
                            .font(.caption2.bold()).tracking(1.5).foregroundStyle(RepTheme.accent(scheme))
                        Text(plan.preferences.goal)
                            .font(.title3.bold())
                        Text(splitSummary)
                            .font(.subheadline)
                            .foregroundStyle(RepTheme.secondary(scheme))
                    }
                }

                if plan.todayAssignment.location == .rest {
                    RepCard {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("TODAY · \(dayNames[plan.todayIndex].uppercased())")
                                .font(.caption2.bold())
                                .tracking(1.5)
                                .foregroundStyle(RepTheme.accent(scheme))
                            Text("Recovery day")
                                .font(.title3.bold())
                            Text("Take a walk, stretch lightly, or pick a workout below if your week shifted.")
                                .font(.subheadline)
                                .foregroundStyle(RepTheme.secondary(scheme))
                        }
                    }
                } else if let todayTemplate {
                    RepCard {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("TODAY · \(dayNames[plan.todayIndex].uppercased())")
                                .font(.caption2.bold())
                                .tracking(1.5)
                                .foregroundStyle(RepTheme.accent(scheme))
                            Text("\(todayTemplate.title): \(todayTemplate.focus)")
                                .font(.title3.bold())
                            Text(todayTemplate.whenToUse)
                                .font(.caption)
                                .foregroundStyle(RepTheme.secondary(scheme))
                            Text("\(duration.title) · \(WorkoutPlanBuilder.build(templateID: todayTemplate.id, duration: duration, doorAnchorAvailable: plan.preferences.doorAnchorAvailable ?? false).items.count) video-guided movements")
                                .font(.subheadline)
                                .foregroundStyle(RepTheme.secondary(scheme))
                            RepPrimaryButton(title: "Start today's workout →") {
                                start(todayTemplate.id, duration)
                            }
                        }
                    }
                }

                Picker("Training location", selection: $selectedLocation) {
                    Text("Gym").tag(TrainingLocation.gym)
                    Text("Home").tag(TrainingLocation.home)
                }
                .pickerStyle(.segmented)

                VStack(alignment: .leading, spacing: 12) {
                    Text(selectedLocation == .gym ? "Gym options" : "Home options")
                        .font(.title3.bold())
                    ForEach(templates) { template in
                        WorkoutOptionCard(template: template, doorAnchorAvailable: plan.preferences.doorAnchorAvailable ?? false) {
                            start(template.id, duration)
                        }
                    }
                }

                Text("Use the picker when your day shifts, or update your recurring week in Plan.")
                    .font(.caption)
                    .foregroundStyle(RepTheme.secondary(scheme))
            }.padding(20)
        }
        .background(RepTheme.background(scheme).ignoresSafeArea())
        .onAppear {
            selectedLocation = plan.todayAssignment.location == .rest ? .home : plan.todayAssignment.location
        }
        .toolbar(.hidden, for: .navigationBar)
        .navigationDestination(for: String.self) { id in
            if let exercise = ExerciseLibrary.find(id) { ExerciseDetailView(exercise: exercise) }
        }
    }
}

private struct WorkoutOptionCard: View {
    @Environment(\.colorScheme) private var scheme
    let template: WorkoutTemplate
    let doorAnchorAvailable: Bool
    let start: () -> Void

    private var exercises: [Exercise] {
        WorkoutCatalog.exercises(for: template.id).filter { doorAnchorAvailable || !$0.requiresDoorAnchor }
    }

    var body: some View {
        RepCard {
            VStack(alignment: .leading, spacing: 14) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(template.title.uppercased())
                            .font(.caption2.bold())
                            .tracking(1.5)
                            .foregroundStyle(RepTheme.accent(scheme))
                        Text(template.focus)
                            .font(.title3.bold())
                        Text(template.summary)
                            .font(.caption)
                            .foregroundStyle(RepTheme.secondary(scheme))
                    }
                    Spacer()
                    Text("30-90 min")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(RepTheme.secondary(scheme))
                }

                VStack(spacing: 0) {
                    ForEach(exercises) { exercise in
                        NavigationLink(value: exercise.id) {
                            HStack(spacing: 12) {
                                Image(systemName: exercise.equipment == "Bodyweight" ? "figure.core.training" : "dumbbell")
                                    .frame(width: 34)
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(exercise.name).font(.subheadline.bold())
                                    Text("\(exercise.reps) · video guide")
                                        .font(.caption)
                                        .foregroundStyle(RepTheme.secondary(scheme))
                                }
                                Spacer()
                                Image(systemName: "chevron.right").font(.caption)
                            }
                            .padding(.vertical, 8)
                        }
                        .buttonStyle(.plain)
                        if exercise.id != exercises.last?.id { Divider() }
                    }
                }

                RepPrimaryButton(title: "Start \(template.title) →", action: start)
            }
        }
    }
}
