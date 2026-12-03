# AnimeShelf

An iOS app for browsing popular anime, opening details and saving favorites.

**Team:** _your name_

## API

[Kitsu API](https://kitsu.docs.apiary.io) — `https://kitsu.io/api/edge/anime`. No API key is needed.

## Screens

| List | Detail | Filter | Loading | Error |
|---|---|---|---|---|
| _screenshot_ | _screenshot_ | _screenshot_ | _screenshot_ | _screenshot_ |

- **List** — `UITableView` with a custom cell, data from the API.
- **Detail** — opened by tapping a row (push). Add or remove the anime from favorites; the list gets the change back through a closure.
- **Filter** — modal screen. Sort order, type and "only finished" go back to the list through `FilterViewControllerDelegate`.

## Swift packages

- [Kingfisher](https://github.com/onevcat/Kingfisher) — downloads and caches poster images and cancels a download when a cell is reused, so a cell never shows the wrong poster after scrolling.
