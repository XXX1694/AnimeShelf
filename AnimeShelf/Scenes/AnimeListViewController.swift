import UIKit

final class AnimeListViewController: UIViewController {

    // MARK: - Outlets

    @IBOutlet private weak var tableView: UITableView!
    @IBOutlet private weak var activityIndicator: UIActivityIndicatorView!
    @IBOutlet private weak var messageStackView: UIStackView!
    @IBOutlet private weak var messageLabel: UILabel!
    @IBOutlet private weak var retryButton: UIButton!

    // MARK: - Properties

    private let service = AnimeService()
    private var animeList: [Anime] = []
    private var favoriteIDs: Set<String> = []
    private var filter = AnimeFilter()

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        tableView.dataSource = self
        loadAnime()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if let selectedIndexPath = tableView.indexPathForSelectedRow {
            tableView.deselectRow(at: selectedIndexPath, animated: animated)
        }
    }

    // MARK: - Navigation

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        switch segue.identifier {
        case "showDetail":
            guard
                let detailViewController = segue.destination as? AnimeDetailViewController,
                let cell = sender as? UITableViewCell,
                let indexPath = tableView.indexPath(for: cell)
            else { return }
            let anime = animeList[indexPath.row]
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
        loadAnime()
    }

    // MARK: - Private

    private func loadAnime() {
        render(.loading)
        service.fetchAnime(filter: filter) { [weak self] result in
            guard let self else { return }
            switch result {
            case .success(let list):
                self.animeList = list
                self.render(list.isEmpty ? .empty : .loaded)
            case .failure(let error):
                self.animeList = []
                self.render(.error(error.message))
            }
        }
    }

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
}

// MARK: - UITableViewDataSource

extension AnimeListViewController: UITableViewDataSource {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        animeList.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: AnimeCell.reuseIdentifier, for: indexPath) as! AnimeCell
        let anime = animeList[indexPath.row]
        cell.configure(with: anime, isFavorite: favoriteIDs.contains(anime.id))
        return cell
    }
}

// MARK: - FilterViewControllerDelegate

extension AnimeListViewController: FilterViewControllerDelegate {

    func filterViewController(_ controller: FilterViewController, didApply filter: AnimeFilter) {
        self.filter = filter
        loadAnime()
    }
}
