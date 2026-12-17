import Foundation

struct WatchedStorage {

    private let key = "watchedAnimeIDs"

    func isWatched(_ animeID: String) -> Bool {
        watchedIDs.contains(animeID)
    }

    func toggle(_ animeID: String) {
        var ids = watchedIDs
        if ids.contains(animeID) {
            ids.remove(animeID)
        } else {
            ids.insert(animeID)
        }
        UserDefaults.standard.set(Array(ids), forKey: key)
    }

    private var watchedIDs: Set<String> {
        Set(UserDefaults.standard.stringArray(forKey: key) ?? [])
    }
}
