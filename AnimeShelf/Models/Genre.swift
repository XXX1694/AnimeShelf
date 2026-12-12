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
}
