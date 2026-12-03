import UIKit
import Kingfisher

final class AnimeDetailViewController: UIViewController {

    // MARK: - Outlets

    @IBOutlet private weak var posterImageView: UIImageView!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var detailsLabel: UILabel!
    @IBOutlet private weak var ratingLabel: UILabel!
    @IBOutlet private weak var favoriteButton: UIButton!
    @IBOutlet private weak var synopsisLabel: UILabel!

    // MARK: - Properties

    var anime: Anime?
    var isFavorite = false
    var onFavoriteChanged: ((Bool) -> Void)?

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        showAnime()
        updateFavoriteButton()
    }

    // MARK: - Actions

    @IBAction private func favoriteButtonTapped(_ sender: UIButton) {
        isFavorite.toggle()
        updateFavoriteButton()
        onFavoriteChanged?(isFavorite)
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
}
