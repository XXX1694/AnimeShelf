import UIKit

final class GenreChipCell: UICollectionViewCell {

    static let reuseIdentifier = "GenreChipCell"
    static let nib = UINib(nibName: "GenreChipCell", bundle: nil)

    // MARK: - Outlets

    @IBOutlet private weak var titleLabel: UILabel!

    // MARK: - Lifecycle

    override var isSelected: Bool {
        didSet {
            updateAppearance()
        }
    }

    override func awakeFromNib() {
        super.awakeFromNib()
        updateAppearance()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        contentView.layer.cornerRadius = contentView.bounds.height / 2
    }

    // MARK: - Configuration

    func configure(title: String) {
        titleLabel.text = title
    }

    private func updateAppearance() {
        contentView.backgroundColor = isSelected ? tintColor : .secondarySystemBackground
        titleLabel.textColor = isSelected ? .white : .label
    }
}
