import SwiftUI
import SwiftData

struct GymModeView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var scheme
    @Query(sort: \WorkoutSession.startedAt, order: .reverse) private var sessions: [WorkoutSession]
    @Query(sort: \LoggedSet.date, order: .reverse) private var allSets: [LoggedSet]

    let sessionID: UUID
    let doorAnchorAvailable: Bool
    @State private var guide: GuideTab = .setup
    @State private var drafts: [SetDraft] = []
    @State private var statusMessage = ""
    @State private var restEnd: Date?
    @State private var showDiscardConfirmation = false

    enum GuideTab: String, CaseIterable { case setup = "Setup", movement = "Movement", muscles = "Muscles" }
    struct SetDraft: Identifiable {
        let id = UUID()
        var weight: String
        var reps: String
        var isDone: Bool
        var record: LoggedSet?
    }

    private var session: WorkoutSession? { sessions.first { $0.id == sessionID } }
    private var items: [WorkoutItemSnapshot] { session?.snapshot?.items ?? [] }
    private var itemIndex: Int { min(max(session?.currentItemIndex ?? 0, 0), max(items.count - 1, 0)) }
    private var item: WorkoutItemSnapshot? { items.indices.contains(itemIndex) ? items[itemIndex] : nil }
    private var exercise: Exercise? { item.flatMap { ExerciseLibrary.find($0.exerciseID) } }
    private var completion: Int { drafts.filter(\.isDone).count }

    var body: some View {
        Group {
            if let session, let item, let exercise {
                workoutBody(session: session, item: item, exercise: exercise)
            } else {
                ContentUnavailableView("Workout unavailable", systemImage: "figure.strengthtraining.traditional")
            }
        }
        .navigationTitle("Workout")
        .navigationBarTitleDisplayMode(.inline)
        .background(RepTheme.background(scheme).ignoresSafeArea())
        .onAppear(perform: loadDrafts)
        .confirmationDialog("Discard this workout?", isPresented: $showDiscardConfirmation, titleVisibility: .visible) {
            Button("Discard workout", role: .destructive) {
                session?.discard()
                try? modelContext.save()
                dismiss()
            }
            Button("Keep workout", role: .cancel) {}
        } message: {
            Text("The session will leave your active list. Completed history will remain on this iPhone.")
        }
    }

    private func workoutBody(session: WorkoutSession, item: WorkoutItemSnapshot, exercise: Exercise) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                sessionHeader(session: session, item: item, exercise: exercise)
                ExerciseLoopPlayer(mediaName: exercise.mediaName)

                Picker("Guide", selection: $guide) {
                    ForEach(GuideTab.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                }
                .pickerStyle(.segmented)

                RepCard {
                    VStack(alignment: .leading, spacing: 10) {
                        Text(guide.rawValue).font(.headline)
                        ForEach(Array(guideSteps(for: exercise).enumerated()), id: \.offset) { index, step in
                            HStack(alignment: .top, spacing: 10) {
                                Text("\(index + 1)")
                                    .font(.caption.bold()).foregroundStyle(RepTheme.accent(scheme))
                                    .frame(width: 22, height: 22).background(RepTheme.background(scheme), in: Circle())
                                Text(step).font(.subheadline)
                            }
                        }
                    }
                }

                if item.phase == .strength {
                    strengthLogger(session: session, item: item, exercise: exercise)
                    alternatives(session: session, item: item, exercise: exercise)
                    restTimer
                } else {
                    RepPrimaryButton(title: completion > 0 ? "Completed" : "Mark \(item.phase.rawValue) movement done") {
                        toggleSet(0, item: item, exercise: exercise)
                    }
                }

                if !statusMessage.isEmpty {
                    Text(statusMessage).font(.caption).foregroundStyle(RepTheme.secondary(scheme))
                }

                navigationControls(session: session)
                Button("Discard workout", role: .destructive) { showDiscardConfirmation = true }
                    .frame(maxWidth: .infinity)
            }
            .padding(20)
        }
    }

    private func sessionHeader(session: WorkoutSession, item: WorkoutItemSnapshot, exercise: Exercise) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label(item.phase.rawValue.uppercased(), systemImage: phaseSymbol(item.phase))
                    .font(.caption.bold()).foregroundStyle(RepTheme.accent(scheme))
                Spacer()
                TimelineView(.periodic(from: .now, by: 1)) { context in
                    Text(elapsed(from: session.startedAt, to: context.date))
                        .font(.caption.monospacedDigit()).foregroundStyle(RepTheme.secondary(scheme))
                }
            }
            ProgressView(value: Double(itemIndex + 1), total: Double(max(items.count, 1)))
                .tint(RepTheme.accent(scheme))
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(exercise.name).font(.system(size: 30, weight: .bold, design: .rounded))
                    Text(exercise.muscles).font(.subheadline).foregroundStyle(RepTheme.secondary(scheme))
                }
                Spacer()
                Text("\(itemIndex + 1)/\(items.count)").font(.caption.bold())
            }
        }
    }

    private func strengthLogger(session: WorkoutSession, item: WorkoutItemSnapshot, exercise: Exercise) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Log your sets").font(.title3.bold())
                Spacer()
                Text("\(completion)/\(item.setCount) completed").font(.caption).foregroundStyle(RepTheme.secondary(scheme))
            }
            if let target = nextTarget(for: exercise) {
                Label(target, systemImage: "scope")
                    .font(.caption).foregroundStyle(RepTheme.secondary(scheme))
            }
            RepCard {
                VStack(spacing: 12) {
                    HStack {
                        Text("SET").frame(width: 32)
                        Text("LB/BAND").frame(maxWidth: .infinity)
                        Text(exercise.id.contains("plank") ? "SEC" : "REPS").frame(maxWidth: .infinity)
                        Text("DONE").frame(width: 48)
                    }
                    .font(.caption2.bold()).foregroundStyle(RepTheme.secondary(scheme))
                    ForEach(drafts.indices, id: \.self) { index in
                        HStack(spacing: 10) {
                            Text("\(index + 1)").frame(width: 32)
                            TextField("0", text: Binding(
                                get: { drafts[index].weight },
                                set: { drafts[index].weight = $0; persistDraft(index, item: item, exercise: exercise) }
                            ))
                            .keyboardType(.decimalPad).multilineTextAlignment(.center)
                            .padding(.vertical, 10).background(RepTheme.background(scheme), in: RoundedRectangle(cornerRadius: 10))
                            TextField("0", text: Binding(
                                get: { drafts[index].reps },
                                set: { drafts[index].reps = $0; persistDraft(index, item: item, exercise: exercise) }
                            ))
                            .keyboardType(.numberPad).multilineTextAlignment(.center)
                            .padding(.vertical, 10).background(RepTheme.background(scheme), in: RoundedRectangle(cornerRadius: 10))
                            Button { toggleSet(index, item: item, exercise: exercise) } label: {
                                Image(systemName: drafts[index].isDone ? "checkmark.circle.fill" : "circle")
                                    .font(.title2).foregroundStyle(drafts[index].isDone ? RepTheme.accent(scheme) : RepTheme.secondary(scheme))
                                    .frame(width: 48)
                            }
                        }
                    }
                }
            }
        }
    }

    private func alternatives(session: WorkoutSession, item: WorkoutItemSnapshot, exercise: Exercise) -> some View {
        let choices = WorkoutPlanBuilder.alternatives(for: exercise.id, location: session.location, doorAnchorAvailable: doorAnchorAvailable)
        return Group {
            if !choices.isEmpty {
                Menu {
                    ForEach(choices) { choice in
                        Button(choice.name) {
                            session.replace(itemID: item.id, with: choice)
                            try? modelContext.save()
                            guide = .setup
                            loadDrafts()
                        }
                    }
                } label: {
                    Label("Replace exercise", systemImage: "arrow.triangle.2.circlepath")
                        .frame(maxWidth: .infinity).padding(.vertical, 12)
                }
                .buttonStyle(.bordered)
            }
        }
    }

    private var restTimer: some View {
        RepCard {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text("Rest timer").font(.headline)
                    TimelineView(.periodic(from: .now, by: 1)) { context in
                        Text(restText(at: context.date)).font(.title3.monospacedDigit()).foregroundStyle(RepTheme.secondary(scheme))
                    }
                }
                Spacer()
                Button("60s") { restEnd = Date().addingTimeInterval(60) }.buttonStyle(.bordered)
                Button("90s") { restEnd = Date().addingTimeInterval(90) }.buttonStyle(.bordered)
            }
        }
    }

    private func navigationControls(session: WorkoutSession) -> some View {
        HStack(spacing: 12) {
            if itemIndex > 0 {
                Button { move(session, to: itemIndex - 1) } label: { Image(systemName: "chevron.left") }
                    .buttonStyle(.bordered).accessibilityLabel("Previous exercise")
            }
            RepPrimaryButton(title: itemIndex == items.count - 1 ? "Finish workout" : "Next exercise") {
                if itemIndex == items.count - 1 {
                    session.finish()
                    try? modelContext.save()
                    dismiss()
                } else {
                    move(session, to: itemIndex + 1)
                }
            }
        }
    }

    private func move(_ session: WorkoutSession, to index: Int) {
        session.currentItemIndex = index
        try? modelContext.save()
        guide = .setup
        loadDrafts()
    }

    private func loadDrafts() {
        guard let item, let exercise else { drafts = []; return }
        let count = max(item.setCount, 1)
        let matching = allSets.filter { $0.sessionID == sessionID && $0.exerciseID == exercise.id }
        let historic = allSets.first { $0.exerciseID == exercise.id && $0.sessionID != sessionID && $0.isCompleted }
        drafts = (1...count).map { number in
            if let saved = matching.first(where: { $0.setNumber == number }) {
                return SetDraft(weight: saved.weightLB == 0 ? "0" : String(format: "%.1f", saved.weightLB), reps: "\(saved.reps)", isDone: saved.isCompleted, record: saved)
            }
            return SetDraft(weight: historic.map { String(format: "%.1f", $0.weightLB) } ?? "0", reps: historic.map { "\($0.reps)" } ?? defaultReps(for: exercise), isDone: false, record: nil)
        }
    }

    private func persistDraft(_ index: Int, item: WorkoutItemSnapshot, exercise: Exercise) {
        guard drafts.indices.contains(index) else { return }
        let number = index + 1
        let weight = Double(drafts[index].weight.replacingOccurrences(of: ",", with: ".")) ?? 0
        let reps = Int(drafts[index].reps) ?? 0
        if let saved = drafts[index].record {
            saved.weightLB = weight
            saved.reps = reps
            saved.date = Date()
        } else {
            let record = LoggedSet(sessionID: sessionID, exerciseID: exercise.id, setNumber: number, weightLB: weight, reps: reps, isCompleted: drafts[index].isDone)
            modelContext.insert(record)
            drafts[index].record = record
        }
        try? modelContext.save()
    }

    private func toggleSet(_ index: Int, item: WorkoutItemSnapshot, exercise: Exercise) {
        guard drafts.indices.contains(index) else { return }
        let reps = Int(drafts[index].reps) ?? 0
        guard reps > 0 else { statusMessage = "Enter a positive rep or time value"; return }
        drafts[index].isDone.toggle()
        persistDraft(index, item: item, exercise: exercise)
        if let saved = drafts[index].record {
            saved.isCompleted = drafts[index].isDone
            try? modelContext.save()
        }
        statusMessage = drafts[index].isDone ? "Set saved on this iPhone" : "Set marked incomplete"
    }

    private func nextTarget(for exercise: Exercise) -> String? {
        guard let previous = allSets.first(where: { $0.exerciseID == exercise.id && $0.sessionID != sessionID && $0.isCompleted }) else {
            return "First logged session: choose a controlled starting resistance"
        }
        let upper = exercise.reps.split(whereSeparator: { !$0.isNumber }).compactMap { Int($0) }.last ?? previous.reps + 1
        if previous.reps >= upper && previous.weightLB > 0 {
            return "Next target: try \(String(format: "%.1f", previous.weightLB + 5)) lb for \(max(1, upper - 2)) reps"
        }
        return "Next target: \(String(format: "%.1f", previous.weightLB)) lb for \(previous.reps + 1) reps"
    }

    private func guideSteps(for exercise: Exercise) -> [String] {
        switch guide { case .setup: exercise.setup; case .movement: exercise.movement; case .muscles: exercise.musclesExplained }
    }
    private func defaultReps(for exercise: Exercise) -> String { exercise.reps.contains("sec") ? "30" : "10" }
    private func phaseSymbol(_ phase: WorkoutPhase) -> String { switch phase { case .warmup: "flame"; case .strength: "dumbbell"; case .cooldown: "figure.cooldown" } }
    private func elapsed(from start: Date, to now: Date) -> String {
        let seconds = max(0, Int(now.timeIntervalSince(start)))
        return String(format: "%02d:%02d", seconds / 60, seconds % 60)
    }
    private func restText(at date: Date) -> String {
        guard let restEnd else { return "Ready" }
        let remaining = max(0, Int(restEnd.timeIntervalSince(date)))
        return remaining == 0 ? "Ready" : "\(remaining)s"
    }
}
