import Foundation

struct GenrePreferences {

    private let key = "favoriteGenres"
    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    var savedGenres: [Genre]? {
        guard let rawValues = defaults.stringArray(forKey: key) else {
            return nil
        }
        return rawValues.compactMap { Genre(rawValue: $0) }
    }

    func save(_ genres: [Genre]) {
        defaults.set(genres.map { $0.rawValue }, forKey: key)
    }
}
