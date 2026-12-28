import SwiftUI
import SwiftData

struct RootView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.colorScheme) private var scheme
    @Query(sort: \WorkoutSession.startedAt, order: .reverse) private var sessions: [WorkoutSession]
    @StateObject private var plan = WeeklyPlan()
    @State private var openSession = false
    @State private var sessionID = UUID()
    @State private var pendingTemplateID: String?
    @State private var pendingDuration: WorkoutDuration = .fortyFive
    @State private var showActiveWorkoutPrompt = false
    @State private var appearance: Appearance = .system

    enum Appearance: String, CaseIterable, Identifiable {
        case system = "System", light = "Light", dark = "Dark"
        var id: String { rawValue }
        var mode: ColorScheme? {
            switch self { case .system: nil; case .light: .light; case .dark: .dark }
        }
    }

    private var activeSession: WorkoutSession? { sessions.first(where: \.isActive) }

    var body: some View {
        TabView {
            NavigationStack {
                TodayView(activeSession: activeSession, start: requestStart, resume: resume)
                    .navigationDestination(isPresented: $openSession) {
                        GymModeView(sessionID: sessionID, doorAnchorAvailable: plan.preferences.doorAnchorAvailable ?? false)
                    }
                    .toolbar {
                        ToolbarItem(placement: .topBarTrailing) {
                            Menu {
                                Picker("Appearance", selection: $appearance) {
                                    ForEach(Appearance.allCases) { value in Text(value.rawValue).tag(value) }
                                }
                            } label: {
                                Image(systemName: "paintpalette")
                                    .accessibilityLabel("Appearance")
                            }
                        }
                    }
            }
            .tabItem { Label("Today", systemImage: "house") }

            NavigationStack { LibraryView() }
                .tabItem { Label("Exercises", systemImage: "dumbbell") }

            NavigationStack { PlanView() }
                .tabItem { Label("Plan", systemImage: "calendar") }
        }
        // Inject at the TabView level so every pushed destination (e.g. MuscleExercisesView)
        // inherits WeeklyPlan. Objects attached inside a NavigationStack's root content are
        // not visible to views pushed onto that stack, which crashed the muscle-group screens.
        .environmentObject(plan)
        .tint(RepTheme.accent(scheme))
        .preferredColorScheme(appearance.mode)
        .confirmationDialog("Workout already in progress", isPresented: $showActiveWorkoutPrompt, titleVisibility: .visible) {
            Button("Resume current workout") {
                if let activeSession { resume(activeSession) }
            }
            Button("Discard and start new", role: .destructive) {
                activeSession?.discard()
                try? modelContext.save()
                createPendingSession()
            }
            Button("Cancel", role: .cancel) { pendingTemplateID = nil }
        } message: {
            Text("Your entered sets and current position are saved.")
        }
    }

    private func requestStart(_ templateID: String, _ duration: WorkoutDuration) {
        pendingTemplateID = templateID
        pendingDuration = duration
        if activeSession == nil { createPendingSession() }
        else { showActiveWorkoutPrompt = true }
    }

    private func createPendingSession() {
        guard let pendingTemplateID, let template = WorkoutCatalog.template(pendingTemplateID) else { return }
        let snapshot = WorkoutPlanBuilder.build(
            templateID: template.id,
            duration: pendingDuration,
            doorAnchorAvailable: plan.preferences.doorAnchorAvailable ?? false
        )
        let session = WorkoutSession(templateID: template.id, location: template.location, snapshot: snapshot)
        modelContext.insert(session)
        try? modelContext.save()
        self.pendingTemplateID = nil
        resume(session)
    }

    private func resume(_ session: WorkoutSession) {
        sessionID = session.id
        openSession = true
    }
}
