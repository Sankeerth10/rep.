import Foundation

enum WorkoutPhase: String, Codable, CaseIterable {
    case warmup = "Warm-up"
    case strength = "Strength"
    case cooldown = "Cool down"
}

enum MovementPattern: String, Codable {
    case push, pull, squat, hinge, lunge, calves, core, mobility, conditioning
}

struct Exercise: Identifiable, Hashable {
    let id: String
    let name: String
    let muscles: String
    let equipment: String
    let setCount: Int
    let reps: String
    let setup: [String]
    let movement: [String]
    let musclesExplained: [String]
    let mediaName: String?
    let commonMistakes: [String]
    let easierVersion: String
    let harderVersion: String
    let movementPattern: MovementPattern
    let defaultPhase: WorkoutPhase
    let priority: Int
    let estimatedSeconds: Int
    let requiresDoorAnchor: Bool
    let alternativeIDs: [String]

    init(
        id: String,
        name: String,
        muscles: String,
        equipment: String,
        setCount: Int,
        reps: String,
        setup: [String],
        movement: [String],
        musclesExplained: [String],
        mediaName: String?,
        commonMistakes: [String] = [],
        easierVersion: String = "Use a smaller range, slower tempo, or fewer reps.",
        harderVersion: String = "Add reps first, then add load or a harder variation.",
        movementPattern: MovementPattern = .core,
        defaultPhase: WorkoutPhase = .strength,
        priority: Int = 2,
        estimatedSeconds: Int = 180,
        requiresDoorAnchor: Bool = false,
        alternativeIDs: [String] = []
    ) {
        self.id = id
        self.name = name
        self.muscles = muscles
        self.equipment = equipment
        self.setCount = setCount
        self.reps = reps
        self.setup = setup
        self.movement = movement
        self.musclesExplained = musclesExplained
        self.mediaName = mediaName
        self.commonMistakes = commonMistakes
        self.easierVersion = easierVersion
        self.harderVersion = harderVersion
        self.movementPattern = movementPattern
        self.defaultPhase = defaultPhase
        self.priority = priority
        self.estimatedSeconds = estimatedSeconds
        self.requiresDoorAnchor = requiresDoorAnchor
        self.alternativeIDs = alternativeIDs
    }
}

enum ExerciseLibrary {
    // Original instructional copy; verify guidance against specific machine models before public distribution.
    static let gym: [Exercise] = [
        .init(id: "leg_press", name: "Leg Press", muscles: "Quads · Glutes", equipment: "Leg press machine", setCount: 3, reps: "8–12", setup: ["Adjust the seat/backrest so your knees bend comfortably without your hips tucking.", "Place feet shoulder-width on the platform.", "Keep your whole back against the pad and check the safety handles."], movement: ["Lower under control until your knees are comfortably bent.", "Press through the mid-foot and heel.", "Stop just short of locking your knees."], musclesExplained: ["Primary: quadriceps and glutes", "Secondary: hamstrings and calves"], mediaName: "leg_press"),
        .init(id: "leg_extension", name: "Leg Extension", muscles: "Quads", equipment: "Leg extension machine", setCount: 3, reps: "10–15", setup: ["Set the back pad so your knees line up with the machine pivot.", "Set the ankle pad just above your shoes.", "Hold the handles and keep hips down."], movement: ["Lift until your knees are nearly straight.", "Squeeze the front of your thighs briefly.", "Lower slowly without letting the stack slam."], musclesExplained: ["Primary: quadriceps", "Useful for extra leg volume without balance demands"], mediaName: "leg_extension"),
        .init(id: "leg_curl", name: "Seated Leg Curl", muscles: "Hamstrings", equipment: "Leg curl machine", setCount: 3, reps: "10–15", setup: ["Line your knees up with the machine pivot.", "Set the lower pad above the back of your ankles.", "Keep thighs secured under the top pad."], movement: ["Curl heels down and back under control.", "Pause briefly when hamstrings are contracted.", "Return slowly without lifting your hips."], musclesExplained: ["Primary: hamstrings", "Secondary: calves"], mediaName: "leg_curl"),
        .init(id: "chest_press", name: "Chest Press", muscles: "Chest · Triceps · Front shoulders", equipment: "Chest press machine", setCount: 3, reps: "8–12", setup: ["Set the seat so handles line up around mid-chest.", "Keep feet planted and back supported.", "Start with handles slightly in front of your chest if the machine allows adjustment."], movement: ["Press forward smoothly with wrists neutral.", "Keep shoulders down instead of shrugging.", "Return slowly through a comfortable range."], musclesExplained: ["Primary: chest", "Secondary: triceps and front shoulders"], mediaName: "chest_press"),
        .init(id: "shoulder_press", name: "Shoulder Press", muscles: "Shoulders · Triceps", equipment: "Machine or dumbbells", setCount: 3, reps: "8–12", setup: ["Set the seat so handles begin near shoulder height.", "Brace your ribs down and keep feet flat.", "Use a grip that keeps wrists stacked over elbows."], movement: ["Press overhead without arching your lower back.", "Lower until elbows are just below shoulder height if comfortable.", "Move smoothly without bouncing."], musclesExplained: ["Primary: shoulders", "Secondary: triceps and upper chest"], mediaName: "shoulder_press"),
        .init(id: "lateral_raise", name: "Lateral Raise", muscles: "Side shoulders", equipment: "Dumbbells or cable", setCount: 3, reps: "12–15", setup: ["Choose light weight.", "Stand tall with soft knees.", "Keep a small bend at the elbows."], movement: ["Raise arms out to around shoulder height.", "Lead with elbows, not hands.", "Lower with control."], musclesExplained: ["Primary: lateral deltoids", "Secondary: shoulder stabilizers"], mediaName: "lateral_raise"),
        .init(id: "seated_row", name: "Seated Cable Row", muscles: "Mid-back · Lats · Biceps", equipment: "Cable row station", setCount: 3, reps: "8–12", setup: ["Attach a neutral or close handle.", "Plant feet and sit tall.", "Start with shoulders relaxed, not rounded hard forward."], movement: ["Pull handle toward lower ribs.", "Drive elbows back while keeping torso mostly still.", "Return without slumping."], musclesExplained: ["Primary: mid-back and lats", "Secondary: biceps and rear shoulders"], mediaName: "seated_row"),
        .init(id: "lat_pulldown", name: "Lat Pulldown", muscles: "Lats · Upper back · Biceps", equipment: "Lat pulldown machine", setCount: 3, reps: "8–12", setup: ["Set thigh pad snugly so you stay seated.", "Grip slightly wider than shoulders.", "Sit tall with ribs down."], movement: ["Pull elbows down toward your sides.", "Bring the bar toward upper chest.", "Control the return until arms are long."], musclesExplained: ["Primary: lats", "Secondary: biceps and upper back"], mediaName: "lat_pulldown"),
        .init(id: "assisted_pull_up", name: "Assisted Pull-Up", muscles: "Lats · Upper back · Biceps", equipment: "Assisted pull-up machine", setCount: 3, reps: "6–10", setup: ["Choose assistance; higher assistance makes it easier.", "Hold handles and step or kneel onto the support carefully.", "Start from straight arms with shoulders active."], movement: ["Pull elbows down while lifting your body.", "Avoid swinging.", "Lower under control."], musclesExplained: ["Primary: lats", "Secondary: biceps and upper back"], mediaName: "assisted_pull_up"),
        .init(id: "goblet_squat", name: "Goblet Squat", muscles: "Quads · Glutes · Core", equipment: "Dumbbell or kettlebell", setCount: 3, reps: "8–12", setup: ["Hold one dumbbell close to your chest.", "Stand with feet at a comfortable squat width.", "Brace your trunk before each rep."], movement: ["Sit down between your hips.", "Keep knees tracking over toes.", "Stand tall without leaning back."], musclesExplained: ["Primary: quads and glutes", "Secondary: core and upper back"], mediaName: "goblet_squat"),
        .init(id: "plank", name: "Plank", muscles: "Core · Trunk stabilizers", equipment: "Bodyweight", setCount: 3, reps: "30–45 sec", setup: ["Place forearms down with elbows under shoulders.", "Extend legs behind you.", "Brace your abdomen."], movement: ["Keep head, torso, and hips aligned.", "Breathe steadily.", "Stop when posture breaks down."], musclesExplained: ["Primary: trunk stabilizers and abdominals", "Secondary: glutes and shoulders"], mediaName: "plank")
    ]
}

extension ExerciseLibrary {
    private static func body(_ id: String, _ name: String, _ muscles: String, _ reps: String, _ setup: [String], _ movement: [String]) -> Exercise {
        .init(id: id, name: name, muscles: muscles, equipment: "Bodyweight", setCount: 3, reps: reps, setup: setup, movement: movement, musclesExplained: ["Muscles: \(muscles)"], mediaName: id)
    }
    static let home: [Exercise] = [
        body("push_up", "Push-Up", "Chest · Triceps · Shoulders", "8–15", ["Place hands slightly wider than shoulder-width.", "Keep body aligned and core engaged."], ["Lower chest under control.", "Press the floor away without flaring elbows excessively."]),
        body("incline_push_up", "Incline Push-Up", "Chest · Triceps", "10–15", ["Place hands on a stable elevated surface.", "Keep core braced."], ["Lower toward the surface.", "Push back to the start."]),
        body("bodyweight_squat", "Bodyweight Squat", "Legs · Glutes", "12–20", ["Stand with feet at a comfortable width.", "Brace your trunk."], ["Sit down between your hips as comfortable.", "Stand up while knees follow toes."]),
        body("reverse_lunge", "Reverse Lunge", "Legs · Glutes", "8–12/side", ["Stand tall with room behind you.", "Keep your balance."], ["Step backward and lower with control.", "Return to standing and alternate sides."]),
        body("glute_bridge", "Glute Bridge", "Glutes · Legs", "12–20", ["Lie on your back with knees bent.", "Plant feet comfortably near hips."], ["Lift hips while squeezing glutes.", "Lower slowly without overarching your back."]),
        body("glute_bridge_march", "Glute Bridge March", "Glutes · Core", "10–16 total", ["Set a strong glute bridge first.", "Keep ribs down and hips level."], ["Lift one foot a few inches.", "Alternate legs without dropping your hips."]),
        body("calf_raise", "Calf Raise", "Legs · Calves", "12–20", ["Stand upright near support for balance."], ["Rise onto the balls of your feet.", "Lower heels with control."]),
        body("squat_pulse", "Squat Pulse", "Quads · Glutes", "20", ["Sit into a comfortable squat.", "Keep chest proud and feet planted."], ["Pulse in the middle of your range.", "Stay controlled instead of bouncing hard."]),
        body("side_plank", "Side Plank", "Core", "20–40 sec", ["Place elbow under shoulder.", "Stack or stagger feet for balance."], ["Lift hips into a straight line.", "Breathe steadily and switch sides."])
    ]

    private static func guided(
        _ id: String,
        _ name: String,
        _ muscles: String,
        equipment: String,
        reps: String,
        setup: [String],
        movement: [String],
        pattern: MovementPattern,
        phase: WorkoutPhase = .strength,
        priority: Int = 2,
        seconds: Int = 180,
        doorAnchor: Bool = false,
        alternatives: [String] = []
    ) -> Exercise {
        .init(
            id: id,
            name: name,
            muscles: muscles,
            equipment: equipment,
            setCount: phase == .strength ? 3 : 1,
            reps: reps,
            setup: setup,
            movement: movement,
            musclesExplained: ["Primary: \(muscles)"],
            mediaName: id,
            movementPattern: pattern,
            defaultPhase: phase,
            priority: priority,
            estimatedSeconds: seconds,
            requiresDoorAnchor: doorAnchor,
            alternativeIDs: alternatives
        )
    }

    static let resistanceBand: [Exercise] = [
        guided("band_seated_row", "Band Seated Row", "Lats · Mid-back · Biceps", equipment: "Handled resistance band", reps: "10–15", setup: ["Sit tall with legs extended.", "Loop the band securely around both feet and hold the handles."], movement: ["Pull elbows toward your back pockets.", "Pause with shoulder blades together, then return slowly."], pattern: .pull, priority: 1, alternatives: ["seated_row", "lat_pulldown"]),
        guided("band_rear_delt_row", "Band Rear-Delt Row", "Rear shoulders · Upper back", equipment: "Handled resistance band", reps: "12–15", setup: ["Stand on the middle of the band with soft knees.", "Hinge slightly and hold both handles."], movement: ["Drive elbows out and back.", "Lower without rounding your back."], pattern: .pull, alternatives: ["lateral_raise", "seated_row"]),
        guided("band_overhead_triceps", "Band Overhead Triceps Extension", "Triceps", equipment: "Handled resistance band", reps: "10–15", setup: ["Secure the band under one foot.", "Bring the handle behind your head with your elbow pointing up."], movement: ["Straighten your elbow without arching your back.", "Return slowly."], pattern: .push, alternatives: ["cable_triceps_pushdown", "push_up"]),
        guided("band_calf_raise", "Band Standing Calf Raise", "Calves", equipment: "Handled resistance band", reps: "12–20", setup: ["Stand on the band and hold the handles by your shoulders.", "Use a wall lightly for balance if needed."], movement: ["Rise onto the balls of your feet.", "Pause, then lower your heels slowly."], pattern: .calves, priority: 1, alternatives: ["calf_raise"]),
        guided("band_leg_curl", "Band Prone Leg Curl", "Hamstrings", equipment: "Handled resistance band", reps: "10–15", setup: ["Lie face down and arrange the band as shown in the video.", "Begin with your legs long and hips down."], movement: ["Curl your heel toward your glutes.", "Return under control without lifting your hips."], pattern: .hinge, alternatives: ["leg_curl", "glute_bridge"]),
        guided("band_shoulder_warmup", "Band Shoulder Warm-Up", "Shoulders · Upper back", equipment: "Handled resistance band", reps: "8–12", setup: ["Use light resistance and a wide grip."], movement: ["Move only through a comfortable shoulder range.", "Keep your ribs down and move slowly."], pattern: .mobility, phase: .warmup, seconds: 60),
        guided("band_pulldown", "Band Kneeling Pulldown", "Lats · Biceps", equipment: "Handled resistance band + door anchor", reps: "10–15/side", setup: ["Use only with a rated, securely fitted door anchor.", "Kneel far enough away to keep light tension."], movement: ["Pull your elbow down toward your side.", "Return slowly without twisting."], pattern: .pull, doorAnchor: true, alternatives: ["band_seated_row", "lat_pulldown"]),
        guided("band_triceps_pushdown", "Band Triceps Pushdown", "Triceps", equipment: "Handled resistance band + door anchor", reps: "10–15", setup: ["Use only with a rated, securely fitted high door anchor.", "Stand tall with elbows at your sides."], movement: ["Straighten your arms without moving your shoulders.", "Return with control."], pattern: .push, doorAnchor: true, alternatives: ["band_overhead_triceps", "cable_triceps_pushdown"])
    ]

    static let gymAccessories: [Exercise] = [
        guided("dumbbell_incline_press", "Dumbbell Incline Press", "Chest · Triceps · Front shoulders", equipment: "Dumbbells + bench", reps: "8–12", setup: ["Set the bench to a low incline.", "Plant your feet and hold dumbbells over your upper chest."], movement: ["Lower with elbows slightly tucked.", "Press up without shrugging."], pattern: .push, priority: 1, alternatives: ["chest_press", "push_up"]),
        guided("dumbbell_row", "Dumbbell Bent-Over Row", "Back · Lats · Biceps", equipment: "Dumbbells", reps: "8–12", setup: ["Hinge with a long spine and soft knees.", "Let the dumbbells hang below your shoulders."], movement: ["Row toward your lower ribs.", "Lower slowly without swinging."], pattern: .pull, priority: 1, alternatives: ["seated_row", "band_seated_row"]),
        guided("dumbbell_curl", "Dumbbell Biceps Curl", "Biceps", equipment: "Dumbbells", reps: "10–15", setup: ["Stand tall with arms at your sides."], movement: ["Curl without swinging your torso.", "Lower until your elbows are straight."], pattern: .pull, alternatives: ["band_seated_row"]),
        guided("cable_triceps_pushdown", "Cable Triceps Pushdown", "Triceps", equipment: "Cable station", reps: "10–15", setup: ["Set the cable high and hold the attachment with elbows at your sides."], movement: ["Straighten your arms.", "Return without letting elbows drift forward."], pattern: .push, alternatives: ["band_overhead_triceps", "push_up"])
    ]

    static let mobility: [Exercise] = [
        guided("jumping_jack", "Jumping Jack", "Full body", equipment: "Bodyweight", reps: "30–45 sec", setup: ["Stand tall with room around you."], movement: ["Step or jump feet apart as arms rise.", "Return smoothly and keep breathing."], pattern: .conditioning, phase: .warmup, seconds: 60),
        guided("hip_circles", "Hip Circles", "Hips · Core", equipment: "Bodyweight", reps: "6–8/direction", setup: ["Stand tall with hands on your hips."], movement: ["Circle your hips through a comfortable range.", "Change direction halfway."], pattern: .mobility, phase: .warmup, seconds: 60),
        guided("dynamic_chest_stretch", "Dynamic Chest Stretch", "Chest · Shoulders", equipment: "Bodyweight", reps: "8–12", setup: ["Stand tall with arms relaxed."], movement: ["Open your arms under control.", "Return without forcing the range."], pattern: .mobility, phase: .warmup, seconds: 60),
        guided("quad_stretch", "Standing Quad Stretch", "Quadriceps · Hip flexors", equipment: "Bodyweight", reps: "30 sec/side", setup: ["Stand near support for balance."], movement: ["Bring one heel toward your glutes.", "Keep knees close and switch sides."], pattern: .mobility, phase: .cooldown, seconds: 75),
        guided("hamstring_stretch", "Standing Hamstring Stretch", "Hamstrings", equipment: "Bodyweight", reps: "30 sec/side", setup: ["Place one heel slightly forward."], movement: ["Hinge gently from your hips.", "Keep the stretch comfortable and switch sides."], pattern: .mobility, phase: .cooldown, seconds: 75),
        guided("calf_stretch", "Standing Calf Stretch", "Calves", equipment: "Bodyweight", reps: "30 sec/side", setup: ["Face a stable bench or wall."], movement: ["Step one leg back and press its heel down.", "Hold gently, then switch sides."], pattern: .mobility, phase: .cooldown, seconds: 75),
        guided("lat_stretch", "Kneeling Lat Stretch", "Lats · Upper back", equipment: "Bodyweight", reps: "30–45 sec", setup: ["Kneel in front of a stable bench."], movement: ["Reach forward and lower your chest gently.", "Breathe into your upper back."], pattern: .mobility, phase: .cooldown, seconds: 75)
    ]

    static let all: [Exercise] = gym + home + resistanceBand + gymAccessories + mobility
    static func find(_ id: String) -> Exercise? { all.first { $0.id == id } }
    static func groups(for exercise: Exercise) -> [MuscleGroup] {
        let text = exercise.muscles.lowercased()
        var groups: [MuscleGroup] = []
        if text.contains("chest") { groups.append(.chest) }
        if ["back", "lats"].contains(where: text.contains) { groups.append(.back) }
        if text.contains("shoulder") { groups.append(.shoulders) }
        if ["biceps", "triceps"].contains(where: text.contains) { groups.append(.arms) }
        if ["legs", "quads", "glutes", "calves"].contains(where: text.contains) { groups.append(.legs) }
        if ["core", "trunk"].contains(where: text.contains) { groups.append(.core) }
        if exercise.defaultPhase != .strength { groups.append(.mobility) }
        return groups
    }
}

extension Exercise {
    var resolvedPattern: MovementPattern {
        if movementPattern != .core { return movementPattern }
        let value = "\(name) \(muscles)".lowercased()
        if value.contains("calf") { return .calves }
        if value.contains("lunge") { return .lunge }
        if value.contains("squat") || value.contains("quad") || value.contains("leg press") || value.contains("leg extension") { return .squat }
        if value.contains("hamstring") || value.contains("glute") || value.contains("leg curl") { return .hinge }
        if value.contains("chest") || value.contains("push-up") || value.contains("shoulder press") || value.contains("triceps") { return .push }
        if value.contains("back") || value.contains("lat") || value.contains("row") || value.contains("pull-up") || value.contains("biceps") { return .pull }
        return .core
    }
}
