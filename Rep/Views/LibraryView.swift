import SwiftUI

struct LibraryView: View {
    @Environment(\.colorScheme) private var scheme
    @EnvironmentObject private var plan: WeeklyPlan
    @State private var search = ""
    private let columns = [GridItem(.flexible()), GridItem(.flexible())]
    private var visibleExercises: [Exercise] {
        ExerciseLibrary.all.filter { (plan.preferences.doorAnchorAvailable ?? false) || !$0.requiresDoorAnchor }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                TextField("Search exercises", text: $search)
                    .textInputAutocapitalization(.never)
                    .padding(13)
                    .background(RepTheme.surface(scheme), in: RoundedRectangle(cornerRadius: 14))
                if search.isEmpty {
                    Text("Muscle groups").font(.title3.bold())
                    LazyVGrid(columns: columns, spacing: 12) {
                        ForEach(MuscleGroup.allCases) { group in
                            NavigationLink { MuscleExercisesView(group: group) } label: {
                                VStack(alignment: .leading, spacing: 13) {
                                    Image(systemName: group.symbol).font(.largeTitle).foregroundStyle(RepTheme.accent(scheme))
                                    Text(group.rawValue).font(.headline)
                                    Text("\(visibleExercises.filter { ExerciseLibrary.groups(for: $0).contains(group) }.count) exercises")
                                        .font(.caption).foregroundStyle(RepTheme.secondary(scheme))
                                }.frame(maxWidth: .infinity, alignment: .leading).padding(18)
                                    .background(RepTheme.surface(scheme), in: RoundedRectangle(cornerRadius: 18))
                            }.buttonStyle(.plain)
                        }
                    }
                } else {
                    ExerciseRows(exercises: visibleExercises.filter { $0.name.localizedCaseInsensitiveContains(search) })
                }
            }.padding(18)
        }
        .navigationTitle("Exercises")
        .background(RepTheme.background(scheme).ignoresSafeArea())
    }
}

struct MuscleExercisesView: View {
    let group: MuscleGroup
    @EnvironmentObject private var plan: WeeklyPlan
    @State private var locationFilter = "All"
    private var exercises: [Exercise] {
        ExerciseLibrary.all.filter { exercise in
            let homeEquipment = exercise.equipment == "Bodyweight" || exercise.equipment.localizedCaseInsensitiveContains("resistance band")
            return ((plan.preferences.doorAnchorAvailable ?? false) || !exercise.requiresDoorAnchor) &&
            ExerciseLibrary.groups(for: exercise).contains(group) &&
            (locationFilter == "All" || (locationFilter == "Home" ? homeEquipment : !homeEquipment))
        }
    }
    var body: some View {
        VStack(spacing: 14) {
            Picker("Equipment", selection: $locationFilter) {
                ForEach(["All", "Gym", "Home"], id: \.self) { Text($0) }
            }.pickerStyle(.segmented).padding(.horizontal)
            ExerciseRows(exercises: exercises)
            Spacer(minLength: 0)
        }
        .navigationTitle(group.rawValue)
    }
}

struct ExerciseRows: View {
    let exercises: [Exercise]
    var body: some View {
        LazyVStack(spacing: 4) {
            ForEach(exercises) { exercise in
                NavigationLink { ExerciseDetailView(exercise: exercise) } label: {
                    HStack(spacing: 12) {
                        Image(systemName: exercise.equipment == "Bodyweight" ? "figure.core.training" : (exercise.equipment.localizedCaseInsensitiveContains("band") ? "line.diagonal" : "dumbbell"))
                            .frame(width: 42, height: 42).background(.quaternary, in: RoundedRectangle(cornerRadius: 11))
                        VStack(alignment: .leading, spacing: 4) {
                            Text(exercise.name).font(.subheadline.bold())
                            Text(exercise.muscles).font(.caption).foregroundStyle(.secondary)
                        }
                        Spacer()
                        Image(systemName: "chevron.right").foregroundStyle(.secondary)
                    }.padding(10)
                }.buttonStyle(.plain)
            }
            if exercises.isEmpty { ContentUnavailableView("No matching exercises", systemImage: "magnifyingglass") }
        }
    }
}

struct ExerciseDetailView: View {
    let exercise: Exercise
    @Environment(\.colorScheme) private var scheme
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text(exercise.name).font(.largeTitle.bold())
                Text(exercise.muscles).foregroundStyle(RepTheme.secondary(scheme))
                ExerciseLoopPlayer(mediaName: exercise.mediaName)
                detailSection("Equipment", [exercise.equipment])
                detailSection("Set up", exercise.setup)
                detailSection("How to move", exercise.movement)
                detailSection("Common mistakes", exercise.commonMistakes.isEmpty ? ["Moving too fast.", "Using a range you cannot control.", "Letting posture break before the set ends."] : exercise.commonMistakes)
                detailSection("Muscles worked", exercise.musclesExplained)
                RepCard {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Adjust it").font(.headline)
                        Label(exercise.easierVersion, systemImage: "arrow.down.forward")
                        Label(exercise.harderVersion, systemImage: "arrow.up.forward")
                    }
                    .font(.subheadline)
                }
                Text(exercise.equipment == "Bodyweight" ? "Use a controlled version before chasing reps." : "Machine settings vary by model. Follow the machine's safety labels.")
                    .font(.caption).foregroundStyle(.secondary)
            }.padding(20)
        }
        .navigationTitle("Exercise details")
        .navigationBarTitleDisplayMode(.inline)
        .background(RepTheme.background(scheme).ignoresSafeArea())
    }
    private func detailSection(_ title: String, _ steps: [String]) -> some View {
        RepCard {
            VStack(alignment: .leading, spacing: 10) {
                Text(title).font(.headline)
                ForEach(Array(steps.enumerated()), id: \.offset) { index, step in
                    HStack(alignment: .top, spacing: 8) {
                        Text("\(index + 1).").foregroundStyle(RepTheme.accent(scheme))
                        Text(step)
                    }.font(.subheadline)
                }
            }
        }
    }
}
