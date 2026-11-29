import Foundation

struct AnimeListResponse: Decodable {
    let data: [Anime]
}

struct Anime: Decodable {
    let id: String
    let attributes: AnimeAttributes
}

struct AnimeAttributes: Decodable {
    let title: String
    let synopsis: String?
    let averageRating: String?
    let episodeCount: Int?
    let subtype: String?
    let startDate: String?
    let posterImage: PosterImage?

    enum CodingKeys: String, CodingKey {
        case title = "canonicalTitle"
        case synopsis
        case averageRating
        case episodeCount
        case subtype
        case startDate
        case posterImage
    }
}

struct PosterImage: Decodable {
    let small: URL?
    let large: URL?
}

