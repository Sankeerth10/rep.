import SwiftUI

struct PlanView: View {
    @Environment(\.colorScheme) private var scheme
    @EnvironmentObject private var plan: WeeklyPlan

    private let dayNames = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("PLAN")
                        .font(.caption2.bold())
                        .tracking(2)
                        .foregroundStyle(RepTheme.secondary(scheme))
                    Text("Set your week.")
                        .font(.system(size: 30, weight: .bold, design: .rounded))
                    Text("\(plan.preferences.gymDaysPerWeek) gym · \(plan.preferences.homeDaysPerWeek) home · \(7 - plan.preferences.totalDays) rest")
                        .font(.subheadline)
                        .foregroundStyle(RepTheme.secondary(scheme))
                }

                RepCard {
                    VStack(alignment: .leading, spacing: 14) {
                        Text("Split presets")
                            .font(.headline)
                        ForEach(WeeklyPlan.splitPresets) { preset in
                            Button {
                                plan.applyPreset(preset)
                            } label: {
                                HStack(spacing: 12) {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(preset.title)
                                            .font(.subheadline.bold())
                                        Text(preset.subtitle)
                                            .font(.caption)
                                            .foregroundStyle(RepTheme.secondary(scheme))
                                    }
                                    Spacer()
                                    Image(systemName: matchesCurrentPreset(preset) ? "checkmark.circle.fill" : "circle")
                                        .foregroundStyle(matchesCurrentPreset(preset) ? RepTheme.accent(scheme) : RepTheme.secondary(scheme))
                                }
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            if preset.id != WeeklyPlan.splitPresets.last?.id { Divider() }
                        }
                    }
                }

                RepCard {
                    VStack(alignment: .leading, spacing: 8) {
                        Toggle("Door anchor available", isOn: Binding(
                            get: { plan.preferences.doorAnchorAvailable ?? false },
                            set: { plan.preferences.doorAnchorAvailable = $0 }
                        ))
                        Text("Off by default. Anchored band exercises appear only when you enable this after securely testing your anchor.")
                            .font(.caption)
                            .foregroundStyle(RepTheme.secondary(scheme))
                    }
                }

                VStack(alignment: .leading, spacing: 12) {
                    Text("Weekly schedule")
                        .font(.title3.bold())
                    ForEach(plan.days.indices, id: \.self) { index in
                        scheduleRow(index)
                    }
                }

                VStack(alignment: .leading, spacing: 12) {
                    Text("Which workout to use")
                        .font(.title3.bold())
                    ForEach(WorkoutCatalog.templates) { template in
                        workoutGuide(template)
                    }
                }
            }
            .padding(20)
        }
        .navigationTitle("Plan")
        .background(RepTheme.background(scheme).ignoresSafeArea())
    }

    private func scheduleRow(_ index: Int) -> some View {
        let assignment = plan.days[index]
        let template = WorkoutCatalog.template(assignment.templateID)
        return RepCard {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text(dayNames[index])
                        .font(.headline)
                        .frame(width: 44, alignment: .leading)
                    Picker("Location", selection: Binding(
                        get: { plan.days[index].location },
                        set: { plan.setLocation($0, for: index) }
                    )) {
                        ForEach(TrainingLocation.allCases) { location in
                            Label(location.rawValue, systemImage: location.symbol).tag(location)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                if assignment.location == .rest {
                    HStack(spacing: 10) {
                        Image(systemName: "moon.zzz")
                            .foregroundStyle(RepTheme.accent(scheme))
                        Text("Recovery day")
                            .font(.subheadline.weight(.semibold))
                        Spacer()
                    }
                } else {
                    Picker("Workout", selection: Binding(
                        get: { plan.days[index].templateID },
                        set: { plan.setTemplate($0, for: index) }
                    )) {
                        ForEach(WorkoutCatalog.templates(for: assignment.location)) { option in
                            Text("\(option.title) · \(option.focus)").tag(option.id)
                        }
                    }
                    .pickerStyle(.menu)

                    if let template {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(template.summary)
                                .font(.subheadline.weight(.semibold))
                            Text(template.whenToUse)
                                .font(.caption)
                                .foregroundStyle(RepTheme.secondary(scheme))
                        }
                    }
                }
            }
        }
    }

    private func workoutGuide(_ template: WorkoutTemplate) -> some View {
        RepCard {
            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(template.title.uppercased())
                            .font(.caption2.bold())
                            .tracking(1.5)
                            .foregroundStyle(RepTheme.accent(scheme))
                        Text(template.focus)
                            .font(.headline)
                    }
                    Spacer()
                    Label(template.location.rawValue, systemImage: template.location.symbol)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(RepTheme.secondary(scheme))
                }
                Text(template.summary)
                    .font(.subheadline)
                Text(template.whenToUse)
                    .font(.caption)
                    .foregroundStyle(RepTheme.secondary(scheme))
            }
        }
    }

    private func matchesCurrentPreset(_ preset: SplitPreset) -> Bool {
        guard preset.days.count == plan.days.count else { return false }
        return zip(preset.days, plan.days).allSatisfy { lhs, rhs in
            lhs.location == rhs.location && lhs.templateID == rhs.templateID
        }
    }
}
