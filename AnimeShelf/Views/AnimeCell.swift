import UIKit
import Kingfisher

final class AnimeCell: UITableViewCell {

    static let reuseIdentifier = "AnimeCell"

    @IBOutlet private weak var posterImageView: UIImageView!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var detailsLabel: UILabel!
    @IBOutlet private weak var ratingLabel: UILabel!
    @IBOutlet private weak var favoriteImageView: UIImageView!
    @IBOutlet private weak var watchedImageView: UIImageView!

    override func prepareForReuse() {
        super.prepareForReuse()
        posterImageView.kf.cancelDownloadTask()
        posterImageView.image = nil
    }

    func configure(with anime: Anime, isFavorite: Bool, isWatched: Bool) {
        titleLabel.text = anime.title
        detailsLabel.text = anime.detailsText
        ratingLabel.text = anime.ratingText
        favoriteImageView.isHidden = !isFavorite
        watchedImageView.isHidden = !isWatched
        posterImageView.kf.setImage(with: anime.attributes.posterImage?.small)
    }
}
