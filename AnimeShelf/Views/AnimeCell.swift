import UIKit
import Kingfisher

final class AnimeCell: UITableViewCell {

    static let reuseIdentifier = "AnimeCell"

    // MARK: - Outlets

    @IBOutlet private weak var posterImageView: UIImageView!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var detailsLabel: UILabel!
    @IBOutlet private weak var ratingLabel: UILabel!
    @IBOutlet private weak var favoriteImageView: UIImageView!

    // MARK: - Lifecycle

    override func prepareForReuse() {
        super.prepareForReuse()
        posterImageView.kf.cancelDownloadTask()
        posterImageView.image = nil
    }

    // MARK: - Configuration

    func configure(with anime: Anime, isFavorite: Bool) {
        titleLabel.text = anime.title
        detailsLabel.text = anime.detailsText
        ratingLabel.text = anime.ratingText
        favoriteImageView.isHidden = !isFavorite
        posterImageView.kf.setImage(with: anime.attributes.posterImage?.small)
    }
}
