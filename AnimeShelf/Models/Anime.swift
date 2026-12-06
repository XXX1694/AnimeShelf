import Foundation

struct AnimeListResponse: Decodable {
    let data: [Anime]
    let links: PageLinks?
}

struct PageLinks: Decodable {
    let next: String?
}

struct AnimePage {
    let items: [Anime]
    let hasMore: Bool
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

// MARK: - Display

extension Anime {

    var title: String {
        attributes.title
    }

    var ratingText: String {
        guard let text = attributes.averageRating, let rating = Double(text) else {
            return "No rating"
        }
        return String(format: "★ %.1f / 10", rating / 10)
    }

    var detailsText: String {
        var parts: [String] = []
        if let subtype = attributes.subtype {
            parts.append(subtype.uppercased())
        }
        if let startDate = attributes.startDate {
            parts.append(String(startDate.prefix(4)))
        }
        if let episodes = attributes.episodeCount {
            parts.append(episodes == 1 ? "1 episode" : "\(episodes) episodes")
        }
        return parts.joined(separator: " · ")
    }

    var synopsisText: String {
        attributes.synopsis ?? "No description."
    }
}
