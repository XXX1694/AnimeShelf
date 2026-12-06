import Foundation

enum Genre: String, CaseIterable {
    case action
    case comedy
    case fantasy
    case adventure
    case scienceFiction = "science-fiction"
    case sliceOfLife = "slice-of-life"
    case drama
    case romance
    case magic
    case mecha
    case historical
    case mystery
    case sports
    case martialArts = "martial-arts"
    case supernatural
    case psychological
    case parody
    case military
    case space
    case horror
    case isekai
    case shounen
    case seinen
    case thriller
    case shoujo

    var title: String {
        rawValue.replacingOccurrences(of: "-", with: " ").capitalized
    }
}
