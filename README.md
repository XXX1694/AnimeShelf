# AnimeShelf

An iOS app for browsing popular anime, opening details and saving favorites.

**Team:** _your name_

## API

[Kitsu API](https://kitsu.docs.apiary.io) — `https://kitsu.io/api/edge/anime`. No API key is needed.

## Screens

| Genres | List | Detail | Filter | Profile | Loading | Error |
|---|---|---|---|---|---|---|
| _screenshot_ | _screenshot_ | _screenshot_ | _screenshot_ | _screenshot_ | _screenshot_ | _screenshot_ |

- **Genres** — shown on first launch. The user picks favorite genres from chips; they are saved in `UserDefaults`.
- **List** — `UITableView` with a custom cell, data from the API. A chip bar on top filters by one of the favorite genres. The next page loads when the user scrolls to the end.
- **Detail** — opened by tapping a row (push). Add or remove the anime from favorites; the list gets the change back through a closure.
- **Profile** — shows the favorite genres and opens the genres screen to change them.
- **Filter** — modal screen. Sort order, type and "only finished" go back to the list through `FilterViewControllerDelegate`.

## Swift packages

- [Kingfisher](https://github.com/onevcat/Kingfisher) — downloads and caches poster images and cancels a download when a cell is reused, so a cell never shows the wrong poster after scrolling.
