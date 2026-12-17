# AnimeShelf

An iOS app for browsing anime by genre, marking what you watched and getting a random recommendation.

**Team:** Abzal Serikbay

## API

[Kitsu API](https://kitsu.docs.apiary.io) — `https://kitsu.io/api/edge/anime`. No API key is needed.

## Screens

| Launch | Loading | List |
|---|---|---|
| ![Launch](Screenshots/launch.png) | ![Loading](Screenshots/loading.png) | ![List](Screenshots/list.png) |

| Detail | Filter | Error |
|---|---|---|
| ![Detail](Screenshots/detail.png) | ![Filter](Screenshots/filter.png) | ![Error](Screenshots/error.png) |

- **List** — `UITableView` with a custom cell, data from the API. A chip bar on top filters by genre. The next page loads when the user scrolls to the end. A green check marks watched anime. The dice button opens a random anime from the selected genre (or any genre) that is not watched yet.
- **Loading / Error** — a spinner while the first page loads; a message with a Retry button when the request fails.
- **Detail** — opened by tapping a row (push). Add or remove the anime from favorites; the list gets the change back through a closure. "Mark as Watched" saves the mark in `UserDefaults`.
- **Filter** — modal screen. Sort order, type and "only finished" go back to the list through `FilterViewControllerDelegate`.

## Swift packages

- [Kingfisher](https://github.com/onevcat/Kingfisher) — downloads and caches poster images and cancels a download when a cell is reused, so a cell never shows the wrong poster after scrolling.
