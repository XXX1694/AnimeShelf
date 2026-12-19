import UIKit
import Kingfisher

final class AnimeDetailViewController: UIViewController {

    // MARK: - Outlets

    @IBOutlet private weak var posterImageView: UIImageView!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var detailsLabel: UILabel!
    @IBOutlet private weak var ratingLabel: UILabel!
    @IBOutlet private weak var favoriteButton: UIButton!
    @IBOutlet private weak var watchedButton: UIButton!
    @IBOutlet private weak var synopsisLabel: UILabel!

    // MARK: - Properties

    var anime: Anime?
    var isFavorite = false
    var onFavoriteChanged: ((Bool) -> Void)?

    private let watchedStorage = WatchedStorage()

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        showAnime()
        updateFavoriteButton()
        updateWatchedButton()
    }

    // MARK: - Actions

    @IBAction private func favoriteButtonTapped(_ sender: UIButton) {
        isFavorite.toggle()
        isFavorite ? Haptics.success() : Haptics.tap()
        updateFavoriteButton()
        onFavoriteChanged?(isFavorite)
    }

    @IBAction private func watchedButtonTapped(_ sender: UIButton) {
        guard let anime else { return }
        watchedStorage.toggle(anime.id)
        watchedStorage.isWatched(anime.id) ? Haptics.success() : Haptics.tap()
        updateWatchedButton()
    }

    // MARK: - Private

    private func showAnime() {
        guard let anime else { return }
        titleLabel.text = anime.title
        detailsLabel.text = anime.detailsText
        ratingLabel.text = anime.ratingText
        synopsisLabel.text = anime.synopsisText
        posterImageView.kf.setImage(with: anime.attributes.posterImage?.large)
    }

    private func updateFavoriteButton() {
        let title = isFavorite ? "Remove from Favorites" : "Add to Favorites"
        let imageName = isFavorite ? "heart.fill" : "heart"
        favoriteButton.setTitle(title, for: .normal)
        favoriteButton.setImage(UIImage(systemName: imageName), for: .normal)
    }

    private func updateWatchedButton() {
        let isWatched = anime.map { watchedStorage.isWatched($0.id) } ?? false
        let title = isWatched ? "Watched" : "Mark as Watched"
        let imageName = isWatched ? "checkmark.circle.fill" : "checkmark.circle"
        watchedButton.setTitle(title, for: .normal)
        watchedButton.setImage(UIImage(systemName: imageName), for: .normal)
    }
}
