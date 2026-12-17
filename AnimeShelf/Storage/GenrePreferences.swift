import Foundation

struct GenrePreferences {

    private let key = "favoriteGenres"

    var savedGenres: [Genre] {
        let rawValues = UserDefaults.standard.stringArray(forKey: key) ?? []
        return rawValues.compactMap { Genre(rawValue: $0) }
    }

    func save(_ genres: [Genre]) {
        UserDefaults.standard.set(genres.map { $0.rawValue }, forKey: key)
    }
}
