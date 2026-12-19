import Foundation

enum Genre: String, CaseIterable {
    case romance
    case fantasy
    case comedy
    case action
    case drama
    case schoolLife = "school-life"
    case adventure
    case sliceOfLife = "slice-of-life"
    case scienceFiction = "science-fiction"
    case supernatural
    case music
    case historical
    case sports
    case magic
    case mystery
    case shounen
    case psychological
    case seinen
    case horror
    case isekai
    case thriller
    case kids
    case shoujo
    case martialArts = "martial-arts"
    case mecha
    case demon
    case superPower = "super-power"
    case josei
    case military
    case idol
    case parody
    case space
    case friendship
    case vampire
    case motorsport
    case swordplay
    case magicalGirl = "magical-girl"
    case timeTravel = "time-travel"
    case virtualReality = "virtual-reality"
    case crime
    case alien
    case postApocalypse = "post-apocalypse"
    case samurai
    case comingOfAge = "coming-of-age"
    case cooking
    case war
    case ghost
    case detective
    case zombie
    case superhero
    case dragon
    case parallelUniverse = "parallel-universe"
    case mafia
    case revenge

    var title: String {
        rawValue
            .split(separator: "-")
            .map { $0 == "of" ? "of" : $0.capitalized }
            .joined(separator: " ")
    }

    var emoji: String {
        switch self {
        case .romance: return "💕"
        case .fantasy: return "🧚"
        case .comedy: return "😂"
        case .action: return "💥"
        case .drama: return "🎭"
        case .schoolLife: return "🏫"
        case .adventure: return "🗺️"
        case .sliceOfLife: return "☕️"
        case .scienceFiction: return "🚀"
        case .supernatural: return "🔮"
        case .music: return "🎵"
        case .historical: return "🏯"
        case .sports: return "⚽️"
        case .magic: return "🪄"
        case .mystery: return "🔍"
        case .shounen: return "🔥"
        case .psychological: return "🧠"
        case .seinen: return "🌃"
        case .horror: return "😱"
        case .isekai: return "🌀"
        case .thriller: return "🔪"
        case .kids: return "🧸"
        case .shoujo: return "🌸"
        case .martialArts: return "🥋"
        case .mecha: return "🤖"
        case .demon: return "😈"
        case .superPower: return "⚡️"
        case .josei: return "💄"
        case .military: return "🎖️"
        case .idol: return "🎤"
        case .parody: return "🤪"
        case .space: return "🪐"
        case .friendship: return "🤝"
        case .vampire: return "🧛"
        case .motorsport: return "🏎️"
        case .swordplay: return "⚔️"
        case .magicalGirl: return "💫"
        case .timeTravel: return "⏳"
        case .virtualReality: return "🥽"
        case .crime: return "🚨"
        case .alien: return "👽"
        case .postApocalypse: return "☢️"
        case .samurai: return "🗡️"
        case .comingOfAge: return "🌱"
        case .cooking: return "🍳"
        case .war: return "💣"
        case .ghost: return "👻"
        case .detective: return "🕵️"
        case .zombie: return "🧟"
        case .superhero: return "🦸"
        case .dragon: return "🐉"
        case .parallelUniverse: return "🌌"
        case .mafia: return "🎩"
        case .revenge: return "🩸"
        }
    }

    var chipTitle: String {
        "\(emoji) \(title)"
    }
}
