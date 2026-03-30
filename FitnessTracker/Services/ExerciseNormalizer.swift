import Foundation

enum ExerciseNormalizer {
    private struct ExerciseDefinition: Hashable {
        let englishName: String
        let turkishName: String
        let workoutTypes: Set<WorkoutType>
        let aliases: [String]

        var displayName: String {
            "\(englishName) / \(turkishName)"
        }

        var searchTerms: [String] {
            [englishName, turkishName, displayName] + aliases
        }
    }

    private static let locale = Locale(identifier: "tr_TR")

    private static let definitions: [ExerciseDefinition] = [
        definition(
            "Bench Press",
            turkish: "Duz Sehpa Presi",
            types: [.push, .chest],
            aliases: ["bench", "benchpress", "duz bench", "flat bench press"]
        ),
        definition(
            "Dumbbell Bench Press",
            turkish: "Dambil Gogus Presi",
            types: [.push, .chest],
            aliases: ["db bench press", "dumbbell press", "dambil bench", "dambil gogus press"]
        ),
        definition(
            "Incline Bench Press",
            turkish: "Egimli Sehpa Presi",
            types: [.push, .chest],
            aliases: ["incline bench", "incline benchpress", "incline chest press", "egimli bench"]
        ),
        definition(
            "Incline Dumbbell Press",
            turkish: "Egimli Dambil Presi",
            types: [.push, .chest],
            aliases: ["incline db press", "incline dumbbell bench press", "incline db bench", "egimli db press"]
        ),
        definition(
            "Decline Bench Press",
            turkish: "Negatif Sehpa Presi",
            types: [.chest],
            aliases: ["decline bench", "decline benchpress", "negatif bench", "decline press"]
        ),
        definition(
            "Chest Press",
            turkish: "Gogus Presi",
            types: [.push, .chest],
            aliases: ["machine chest press", "chest machine press", "gogus press", "gogus pres"]
        ),
        definition(
            "Chest Dip",
            turkish: "Gogus Dip",
            types: [.push, .chest],
            aliases: ["dip", "chest dips", "gogus dipleri"]
        ),
        definition(
            "Chest Fly",
            turkish: "Gogus Acisi",
            types: [.push, .chest],
            aliases: ["pec fly", "pec deck", "pec deck fly", "fly", "gogus acis", "gogus fly"]
        ),
        definition(
            "Incline Fly",
            turkish: "Egimli Gogus Acisi",
            types: [.chest],
            aliases: ["incline dumbbell fly", "incline db fly", "egimli fly"]
        ),
        definition(
            "Cable Crossover",
            turkish: "Kablo Acisi",
            types: [.chest],
            aliases: ["cable cross", "crossover", "kablo crossover", "kablo fly"]
        ),
        definition(
            "Push-up",
            turkish: "Sinav",
            types: [.push, .chest],
            aliases: ["push up", "pushup", "sinav cekmek"]
        ),
        definition(
            "Shoulder Press",
            turkish: "Omuz Presi",
            types: [.push, .shoulders],
            aliases: ["ohp", "overhead press", "military press", "machine shoulder press", "omuz press"]
        ),
        definition(
            "Arnold Press",
            turkish: "Arnold Pres",
            types: [.push, .shoulders],
            aliases: ["arnold dumbbell press", "arnold shoulder press", "arnold omuz press"]
        ),
        definition(
            "Lateral Raise",
            turkish: "Yana Acis",
            types: [.push, .shoulders],
            aliases: ["lat raise", "cable lateral raise", "side raise", "yan acis"]
        ),
        definition(
            "Front Raise",
            turkish: "One Kaldiris",
            types: [.push, .shoulders],
            aliases: ["front dumbbell raise", "one kaldiris", "front plate raise"]
        ),
        definition(
            "Rear Delt Fly",
            turkish: "Arka Omuz Acisi",
            types: [.shoulders, .back],
            aliases: ["rear delt raise", "reverse fly", "rear fly", "arka omuz fly"]
        ),
        definition(
            "Rear Delt Row",
            turkish: "Arka Omuz Cekisi",
            types: [.shoulders, .back],
            aliases: ["rear delt cable row", "arka omuz row", "high rear row"]
        ),
        definition(
            "Upright Row",
            turkish: "Dik Cekis",
            types: [.shoulders],
            aliases: ["upright barbell row", "dik row", "dik cekis"]
        ),
        definition(
            "Y Raise",
            turkish: "Y Kaldirisi",
            types: [.shoulders],
            aliases: ["y raise bench", "incline y raise", "y lateral raise"]
        ),
        definition(
            "Close Grip Bench Press",
            turkish: "Dar Tutus Bench Press",
            types: [.push, .arms],
            aliases: ["close grip bench", "cg bench", "dar tutus bench", "narrow bench press"]
        ),
        definition(
            "Tricep Pushdown",
            turkish: "Triceps Itisi",
            types: [.push, .arms],
            aliases: ["triceps pushdown", "tricep push down", "pushdown", "rope pushdown", "triceps cable pushdown"]
        ),
        definition(
            "Overhead Tricep Extension",
            turkish: "Bas Ustu Triceps Acisi",
            types: [.push, .arms],
            aliases: ["french press", "overhead triceps extension", "overhead extension", "bas ustu triceps", "tek kol overhead triceps"]
        ),
        definition(
            "Skull Crusher",
            turkish: "Yatarak Triceps Acisi",
            types: [.arms],
            aliases: ["lying tricep extension", "lying triceps extension", "skull crushers", "skullcrusher", "ez bar skull crusher"]
        ),
        definition(
            "Triceps Dip",
            turkish: "Triceps Dip",
            types: [.push, .arms],
            aliases: ["tricep dip", "triceps dips", "bench dip"]
        ),
        definition(
            "Lat Pulldown",
            turkish: "Lat Cekis",
            types: [.pull, .back],
            aliases: ["lat pull down", "latpulldown", "wide grip pulldown", "genis tutus lat cekis", "lat makinesi"]
        ),
        definition(
            "Close Grip Pulldown",
            turkish: "Dar Tutus Lat Cekis",
            types: [.pull, .back],
            aliases: ["close grip lat pulldown", "close grip pull down", "close-grip pulldown", "dar tutus lat pulldown"]
        ),
        definition(
            "Neutral Grip Pulldown",
            turkish: "Notr Tutus Lat Cekis",
            types: [.pull, .back],
            aliases: ["neutral pulldown", "v bar pulldown", "narrow neutral pulldown", "notr tutus lat pulldown"]
        ),
        definition(
            "Pull-up",
            turkish: "Barfiks",
            types: [.pull, .back],
            aliases: ["pull up", "pullup", "barfix", "barfiks cekmek", "assisted pull-up", "assisted pull up", "destekli barfiks"]
        ),
        definition(
            "Chin-up",
            turkish: "Ters Tutus Barfiks",
            types: [.pull, .back],
            aliases: ["chin up", "chinup", "underhand pull-up", "ters tutus pull up"]
        ),
        definition(
            "Straight Arm Pulldown",
            turkish: "Duz Kol Lat Cekis",
            types: [.pull, .back],
            aliases: ["straight arm pull down", "straight-arm pulldown", "duz kol pulldown", "straight arm lat pushdown"]
        ),
        definition(
            "Barbell Row",
            turkish: "Barla Kurek Cekis",
            types: [.pull, .back],
            aliases: ["bb row", "bent over row", "barbell bent over row", "bar row", "barbell kurek"]
        ),
        definition(
            "Pendlay Row",
            turkish: "Pendlay Kurek",
            types: [.pull, .back],
            aliases: ["pendlay barbell row", "pendlay kurek"]
        ),
        definition(
            "Seated Cable Row",
            turkish: "Oturarak Kablo Cekis",
            types: [.pull, .back],
            aliases: ["seated row", "cable row", "seated cable row", "low row", "oturarak row", "oturarak kablo row"]
        ),
        definition(
            "T-Bar Row",
            turkish: "T-Bar Row",
            types: [.pull, .back],
            aliases: ["t bar row", "t-bar row", "tbar row"]
        ),
        definition(
            "Inverted Row",
            turkish: "Ters Row",
            types: [.pull, .back],
            aliases: ["body row", "ters barfiks", "inverted body row"]
        ),
        definition(
            "Single Arm Dumbbell Row",
            turkish: "Tek Kol Dambil Row",
            types: [.pull, .back],
            aliases: ["one arm dumbbell row", "single arm row", "tek kol row", "tek kol dambil kurek"]
        ),
        definition(
            "Face Pull",
            turkish: "Yuze Cekis",
            types: [.pull, .back, .shoulders],
            aliases: ["facepull", "rope face pull", "yuze cekme"]
        ),
        definition(
            "Pullover",
            turkish: "Pullover",
            types: [.pull, .back, .chest],
            aliases: ["dumbbell pullover", "db pullover", "pulluver"]
        ),
        definition(
            "Deadlift",
            turkish: "Deadlift",
            types: [.pull, .back, .legs],
            aliases: ["conventional deadlift", "klasik deadlift"]
        ),
        definition(
            "Romanian Deadlift",
            turkish: "Romanian Deadlift",
            types: [.legs],
            aliases: ["rdl", "romanian dead lift", "rdl deadlift"]
        ),
        definition(
            "Stiff-Leg Deadlift",
            turkish: "Duz Bacak Deadlift",
            types: [.legs],
            aliases: ["stiff leg deadlift", "sldl", "straight leg deadlift"]
        ),
        definition(
            "Shrug",
            turkish: "Omuz Silkme",
            types: [.pull, .back],
            aliases: ["barbell shrug", "dumbbell shrug", "trap shrug"]
        ),
        definition(
            "Dumbbell Curl",
            turkish: "Dambil Curl",
            types: [.pull, .arms],
            aliases: ["db curl", "alternating curl", "dambil curl"]
        ),
        definition(
            "Barbell Curl",
            turkish: "Barbell Curl",
            types: [.arms],
            aliases: ["bb curl", "bar curl", "barbell biceps curl"]
        ),
        definition(
            "Hammer Curl",
            turkish: "Hammer Curl",
            types: [.pull, .arms],
            aliases: ["hammer dumbbell curl", "cross body hammer curl", "hammer dambil curl"]
        ),
        definition(
            "Preacher Curl",
            turkish: "Scott Curl",
            types: [.pull, .arms],
            aliases: ["preacher curl machine", "scott bench curl", "scott curl"]
        ),
        definition(
            "Concentration Curl",
            turkish: "Konsantrasyon Curl",
            types: [.arms],
            aliases: ["concentration dumbbell curl", "konsantrasyon dambil curl"]
        ),
        definition(
            "Incline Curl",
            turkish: "Egimli Curl",
            types: [.arms],
            aliases: ["incline dumbbell curl", "incline db curl", "egimli dambil curl"]
        ),
        definition(
            "Cable Curl",
            turkish: "Kablo Curl",
            types: [.arms],
            aliases: ["cable biceps curl", "rope cable curl", "kablo biceps curl"]
        ),
        definition(
            "Reverse Curl",
            turkish: "Ters Curl",
            types: [.arms],
            aliases: ["reverse barbell curl", "pronated curl", "ters biceps curl"]
        ),
        definition(
            "Squat",
            turkish: "Squat",
            types: [.legs],
            aliases: ["back squat", "barbell squat", "klasik squat"]
        ),
        definition(
            "Front Squat",
            turkish: "On Squat",
            types: [.legs],
            aliases: ["front barbell squat", "front rack squat", "on bar squat"]
        ),
        definition(
            "Goblet Squat",
            turkish: "Goblet Squat",
            types: [.legs],
            aliases: ["goblet db squat", "goblet dambil squat"]
        ),
        definition(
            "Leg Press",
            turkish: "Leg Press",
            types: [.legs],
            aliases: ["45 degree leg press", "sled leg press", "legpres"]
        ),
        definition(
            "Leg Extension",
            turkish: "Leg Extension",
            types: [.legs],
            aliases: ["quad extension", "leg extensions", "bacak extension"]
        ),
        definition(
            "Leg Curl",
            turkish: "Leg Curl",
            types: [.legs],
            aliases: ["lying leg curl", "seated leg curl", "hamstring curl", "leg curls"]
        ),
        definition(
            "Walking Lunge",
            turkish: "Yuruyus Lunge",
            types: [.legs],
            aliases: ["walking lunges", "alternating walking lunge", "yuruyerek lunge"]
        ),
        definition(
            "Reverse Lunge",
            turkish: "Geri Lunge",
            types: [.legs],
            aliases: ["backward lunge", "reverse alternating lunge", "geri adim lunge"]
        ),
        definition(
            "Split Squat",
            turkish: "Split Squat",
            types: [.legs],
            aliases: ["bulgarian split squat", "bulgarian split", "split squat bulgarian", "bulgar squat"]
        ),
        definition(
            "Step-up",
            turkish: "Kutuya Cikis",
            types: [.legs],
            aliases: ["step up", "stepup", "box step-up", "bench step up"]
        ),
        definition(
            "Hack Squat",
            turkish: "Hack Squat",
            types: [.legs],
            aliases: ["hack machine squat", "hack squat machine"]
        ),
        definition(
            "Glute-Ham Raise",
            turkish: "Glute-Ham Raise",
            types: [.legs],
            aliases: ["glute ham raise", "ghr", "gluteham raise"]
        ),
        definition(
            "Hip Thrust",
            turkish: "Kalca Itisi",
            types: [.legs],
            aliases: ["barbell hip thrust", "glute bridge", "kalca thrust"]
        ),
        definition(
            "Good Morning",
            turkish: "Good Morning",
            types: [.legs, .back],
            aliases: ["barbell good morning", "goodmorning"]
        ),
        definition(
            "Calf Raise",
            turkish: "Baldir Kaldiris",
            types: [.legs],
            aliases: ["standing calf raise", "seated calf raise", "calf raises", "baldir raise"]
        ),
        definition(
            "Crunch",
            turkish: "Mekik",
            types: [.abs],
            aliases: ["ab crunch", "crunches", "klasik mekik"]
        ),
        definition(
            "Kneeling Crunch",
            turkish: "Diz Ustu Mekik",
            types: [.abs],
            aliases: ["kneeling cable crunch", "diz ustu crunch", "kneeling ab crunch"]
        ),
        definition(
            "Cable Crunch",
            turkish: "Kablo Mekik",
            types: [.abs],
            aliases: ["rope crunch", "cable ab crunch", "kablo crunch"]
        ),
        definition(
            "Leg Raise",
            turkish: "Bacak Kaldiris",
            types: [.abs],
            aliases: ["lying leg raise", "straight leg raise", "leg raises"]
        ),
        definition(
            "Hanging Leg Raise",
            turkish: "Asili Bacak Kaldiris",
            types: [.abs],
            aliases: ["hanging leg hip raise", "asili leg raise", "bar hanging leg raise"]
        ),
        definition(
            "Sit-up",
            turkish: "Tam Mekik",
            types: [.abs],
            aliases: ["sit up", "situp", "full sit-up", "tam mekik"]
        ),
        definition(
            "Twisting Crunch",
            turkish: "Donuslu Mekik",
            types: [.abs],
            aliases: ["twist crunch", "oblique crunch", "rotasyonlu crunch"]
        ),
        definition(
            "Side Crunch",
            turkish: "Yan Mekik",
            types: [.abs],
            aliases: ["lateral crunch", "side oblique crunch", "yan crunch"]
        ),
        definition(
            "Plank",
            turkish: "Plank",
            types: [.abs],
            aliases: ["front plank", "high plank"]
        ),
        definition(
            "Side Plank",
            turkish: "Yan Plank",
            types: [.abs],
            aliases: ["sideplank", "oblique plank", "yan plank"]
        ),
        definition(
            "Russian Twist",
            turkish: "Rus Burgu",
            types: [.abs],
            aliases: ["russian twists", "rus twist", "rus burgu"]
        ),
        definition(
            "Ab Wheel Rollout",
            turkish: "Ab Wheel Acisi",
            types: [.abs],
            aliases: ["ab rollout", "ab wheel", "wheel rollout", "tekerlek rollout"]
        ),
        definition(
            "Mountain Climber",
            turkish: "Dag Tirmanisi",
            types: [.abs],
            aliases: ["mountain climbers", "dag climber"]
        )
    ]

    private static let definitionLookup: [String: ExerciseDefinition] = {
        definitions.reduce(into: [:]) { lookup, definition in
            for term in definition.searchTerms {
                for key in searchKeys(for: term) where !key.isEmpty {
                    lookup[key] = lookup[key] ?? definition
                }
            }
        }
    }()

    static func normalize(_ input: String) -> String {
        matchedDefinition(for: input)?.englishName ?? fallbackDisplayName(for: input)
    }

    static func displayName(for input: String) -> String {
        matchedDefinition(for: input)?.displayName ?? fallbackDisplayName(for: input)
    }

    static var canonicalExercises: [String] {
        definitions.map(\.displayName).sorted(by: localizedAscending)
    }

    static var canonicalExerciseNames: [String] {
        definitions.map(\.englishName).sorted(by: localizedAscending)
    }

    static func suggestions(from pool: [String], query: String, limit: Int = 5) -> [String] {
        let queryKeys = searchKeys(for: query)
        guard let primaryQuery = queryKeys.first, primaryQuery.count >= 2 else {
            return []
        }

        let uniquePool = pool.uniqued()
        let prefixMatches = uniquePool.filter { candidate in
            searchableKeys(for: candidate).contains(where: { $0.hasPrefix(primaryQuery) })
        }
        .sorted(by: localizedAscending)

        let containsMatches = uniquePool.filter { candidate in
            let candidateKeys = searchableKeys(for: candidate)
            return !candidateKeys.contains(where: { $0.hasPrefix(primaryQuery) }) &&
                candidateKeys.contains(where: { $0.contains(primaryQuery) })
        }
        .sorted(by: localizedAscending)

        let fuzzyMatches = uniquePool.filter { candidate in
            let candidateKeys = searchableKeys(for: candidate)
            return !candidateKeys.contains(where: { $0.hasPrefix(primaryQuery) || $0.contains(primaryQuery) }) &&
                candidateKeys.contains(where: { isFuzzyMatch(query: primaryQuery, candidate: $0) })
        }
        .sorted(by: localizedAscending)

        return Array((prefixMatches + containsMatches + fuzzyMatches).prefix(limit))
    }

    private static func matchedDefinition(for input: String) -> ExerciseDefinition? {
        for key in searchKeys(for: input) {
            if let definition = definitionLookup[key] {
                return definition
            }
        }

        return nil
    }

    private static func searchableKeys(for input: String) -> [String] {
        if let definition = matchedDefinition(for: input) {
            return definition.searchTerms.flatMap(searchKeys(for:)).uniqued()
        }

        return searchKeys(for: input)
    }

    private static func searchKeys(for input: String) -> [String] {
        let normalized = normalizedSearchKey(for: input)
        guard !normalized.isEmpty else { return [] }

        let compact = normalized.replacingOccurrences(of: " ", with: "")
        if compact == normalized {
            return [normalized]
        }

        return [normalized, compact]
    }

    private static func normalizedSearchKey(for input: String) -> String {
        let trimmed = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return "" }

        let lowercased = trimmed.lowercased(with: locale)
        let transliterated = lowercased
            .replacingOccurrences(of: "ı", with: "i")
            .replacingOccurrences(of: "ğ", with: "g")
            .replacingOccurrences(of: "ü", with: "u")
            .replacingOccurrences(of: "ş", with: "s")
            .replacingOccurrences(of: "ö", with: "o")
            .replacingOccurrences(of: "ç", with: "c")
        let normalized = transliterated
            .folding(options: [.diacriticInsensitive, .widthInsensitive], locale: locale)
            .replacingOccurrences(of: "[^a-z0-9]+", with: " ", options: .regularExpression)
            .replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)

        return normalized
    }

    private static func fallbackDisplayName(for input: String) -> String {
        input
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
            .capitalized(with: locale)
    }

    private static func isFuzzyMatch(query: String, candidate: String) -> Bool {
        var candidateIndex = candidate.startIndex
        for character in query {
            if let found = candidate[candidateIndex...].firstIndex(of: character) {
                candidateIndex = candidate.index(after: found)
            } else {
                return false
            }
        }
        return true
    }

    private static func localizedAscending(_ lhs: String, _ rhs: String) -> Bool {
        lhs.localizedCaseInsensitiveCompare(rhs) == .orderedAscending
    }

    private static func definition(
        _ englishName: String,
        turkish: String,
        types: Set<WorkoutType>,
        aliases: [String]
    ) -> ExerciseDefinition {
        ExerciseDefinition(
            englishName: englishName,
            turkishName: turkish,
            workoutTypes: types,
            aliases: aliases
        )
    }
}
