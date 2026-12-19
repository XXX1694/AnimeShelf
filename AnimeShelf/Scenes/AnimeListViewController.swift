import UIKit

final class AnimeListViewController: UIViewController {

    // MARK: - Outlets

    @IBOutlet private weak var genreCollectionView: UICollectionView!
    @IBOutlet private weak var tableView: UITableView!
    @IBOutlet private weak var activityIndicator: UIActivityIndicatorView!
    @IBOutlet private weak var pageActivityIndicator: UIActivityIndicatorView!
    @IBOutlet private weak var messageStackView: UIStackView!
    @IBOutlet private weak var messageLabel: UILabel!
    @IBOutlet private weak var retryButton: UIButton!
    @IBOutlet private weak var randomButton: UIBarButtonItem!

    // MARK: - Properties

    private let service = AnimeService()
    private let preferences = GenrePreferences()
    private let watchedStorage = WatchedStorage()
    private var animeList: [Anime] = []
    private var favoriteIDs: Set<String> = []
    private var filter = AnimeFilter()
    private var genres: [Genre] = []
    private var nextOffset = 0
    private var hasMorePages = false
    private var isLoadingPage = false
    private var requestID = 0

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        tableView.dataSource = self
        tableView.delegate = self
        genreCollectionView.dataSource = self
        genreCollectionView.delegate = self
        genreCollectionView.contentInset = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)
        genreCollectionView.register(GenreChipCell.nib, forCellWithReuseIdentifier: GenreChipCell.reuseIdentifier)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        tableView.reloadData()
        updateGenresIfNeeded()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        if preferences.savedGenres.isEmpty {
            performSegue(withIdentifier: "showOnboarding", sender: nil)
        }
    }

    // MARK: - Navigation

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        switch segue.identifier {
        case "showDetail", "showRandom":
            guard
                let detailViewController = segue.destination as? AnimeDetailViewController,
                let anime = anime(for: sender)
            else { return }
            detailViewController.anime = anime
            detailViewController.isFavorite = favoriteIDs.contains(anime.id)
            detailViewController.onFavoriteChanged = { [weak self] isFavorite in
                self?.setFavorite(isFavorite, for: anime.id)
            }
        case "showFilter":
            guard
                let navigationController = segue.destination as? UINavigationController,
                let filterViewController = navigationController.topViewController as? FilterViewController
            else { return }
            filterViewController.filter = filter
            filterViewController.delegate = self
        default:
            break
        }
    }

    // MARK: - Actions

    @IBAction private func retryButtonTapped(_ sender: UIButton) {
        Haptics.tap()
        loadAnime()
    }

    @IBAction private func randomButtonTapped(_ sender: UIBarButtonItem) {
        Haptics.tap()
        randomButton.isEnabled = false
        let randomGenres = filter.genre.map { [$0] } ?? genres
        service.fetchRandomAnime(from: randomGenres, skipping: watchedStorage.isWatched) { [weak self] result in
            guard let self else { return }
            self.randomButton.isEnabled = true
            switch result {
            case .success(let anime?):
                Haptics.success()
                self.performSegue(withIdentifier: "showRandom", sender: anime)
            case .success(nil):
                Haptics.error()
                self.showAlert("Nothing to recommend right now. Try again.")
            case .failure(let error):
                Haptics.error()
                self.showAlert(error.message)
            }
        }
    }

    // MARK: - Loading

    private func updateGenresIfNeeded() {
        let savedGenres = preferences.savedGenres
        guard savedGenres != genres else { return }
        genres = savedGenres
        filter.genre = nil
        genreCollectionView.reloadData()
        genreCollectionView.selectItem(at: IndexPath(item: 0, section: 0), animated: false, scrollPosition: .left)
        loadAnime()
    }

    private func loadAnime() {
        requestID += 1
        animeList = []
        tableView.reloadData()
        nextOffset = 0
        hasMorePages = false
        render(.loading)
        loadPage()
    }

    private func loadNextPageIfNeeded(for indexPath: IndexPath) {
        guard indexPath.row == animeList.count - 1, hasMorePages, !isLoadingPage else { return }
        pageActivityIndicator.startAnimating()
        loadPage()
    }

    private func loadPage() {
        isLoadingPage = true
        let currentRequestID = requestID
        service.fetchAnime(filter: filter, offset: nextOffset) { [weak self] result in
            guard let self, currentRequestID == self.requestID else { return }
            self.isLoadingPage = false
            self.pageActivityIndicator.stopAnimating()
            switch result {
            case .success(let page):
                let isFirstPage = self.animeList.isEmpty
                self.animeList += page
                self.nextOffset += page.count
                self.hasMorePages = !page.isEmpty
                if isFirstPage {
                    self.render(page.isEmpty ? .empty : .loaded)
                } else {
                    self.tableView.reloadData()
                }
            case .failure(let error):
                if self.animeList.isEmpty {
                    self.render(.error(error.message))
                }
            }
        }
    }

    // MARK: - State

    private func render(_ state: ViewState) {
        switch state {
        case .loading:
            activityIndicator.startAnimating()
            tableView.isHidden = true
            messageStackView.isHidden = true
        case .loaded:
            activityIndicator.stopAnimating()
            tableView.isHidden = false
            messageStackView.isHidden = true
            tableView.reloadData()
            tableView.scrollToRow(at: IndexPath(row: 0, section: 0), at: .top, animated: false)
        case .empty:
            showMessage("Nothing found. Try another filter.", canRetry: false)
        case .error(let message):
            Haptics.error()
            showMessage(message, canRetry: true)
        }
    }

    private func showMessage(_ text: String, canRetry: Bool) {
        activityIndicator.stopAnimating()
        tableView.isHidden = true
        messageStackView.isHidden = false
        messageLabel.text = text
        retryButton.isHidden = !canRetry
    }

    // MARK: - Favorites

    private func setFavorite(_ isFavorite: Bool, for animeID: String) {
        if isFavorite {
            favoriteIDs.insert(animeID)
        } else {
            favoriteIDs.remove(animeID)
        }
        if let row = animeList.firstIndex(where: { $0.id == animeID }) {
            tableView.reloadRows(at: [IndexPath(row: row, section: 0)], with: .none)
        }
    }

    // MARK: - Helpers

    private func anime(for sender: Any?) -> Anime? {
        if let anime = sender as? Anime {
            return anime
        }
        guard let cell = sender as? UITableViewCell, let indexPath = tableView.indexPath(for: cell) else { return nil }
        return animeList[indexPath.row]
    }

    private func showAlert(_ message: String) {
        let alert = UIAlertController(title: "Random anime", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }

    // MARK: - Genres

    private func genre(at indexPath: IndexPath) -> Genre? {
        guard indexPath.item > 0 else { return nil }
        return genres[indexPath.item - 1]
    }
}

// MARK: - UITableViewDataSource

extension AnimeListViewController: UITableViewDataSource {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        animeList.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: AnimeCell.reuseIdentifier, for: indexPath) as! AnimeCell
        let anime = animeList[indexPath.row]
        cell.configure(with: anime, isFavorite: favoriteIDs.contains(anime.id), isWatched: watchedStorage.isWatched(anime.id))
        return cell
    }
}

// MARK: - UITableViewDelegate

extension AnimeListViewController: UITableViewDelegate {

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        Haptics.tap()
    }

    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        loadNextPageIfNeeded(for: indexPath)
    }
}

// MARK: - UICollectionViewDataSource

extension AnimeListViewController: UICollectionViewDataSource {

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        genres.count + 1
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: GenreChipCell.reuseIdentifier, for: indexPath) as! GenreChipCell
        cell.configure(title: genre(at: indexPath)?.chipTitle ?? "All")
        return cell
    }
}

// MARK: - UICollectionViewDelegate

extension AnimeListViewController: UICollectionViewDelegate {

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        Haptics.selection()
        filter.genre = genre(at: indexPath)
        loadAnime()
    }
}

// MARK: - FilterViewControllerDelegate

extension AnimeListViewController: FilterViewControllerDelegate {

    func filterViewController(_ controller: FilterViewController, didApply filter: AnimeFilter) {
        self.filter = filter
        loadAnime()
    }
}
