import Foundation

struct AnimeFilter {
    var sortOrder: SortOrder = .popularity
    var type: AnimeType = .all
    var onlyFinished = false
    var genre: Genre?
}

enum SortOrder: Int {
    case popularity
    case rating

    var queryValue: String {
        switch self {
        case .popularity:
            return "popularityRank"
        case .rating:
            return "-averageRating"
        }
    }
}

enum AnimeType: Int {
    case all
    case tv
    case movie

    var queryValue: String? {
        switch self {
        case .all:
            return nil
        case .tv:
            return "TV"
        case .movie:
            return "movie"
        }
    }
}
