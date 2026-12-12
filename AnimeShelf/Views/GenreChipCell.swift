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
        contentView.backgroundColor = ChipStyle.backgroundColor(isSelected: isSelected, tintColor: tintColor)
        contentView.layer.borderColor = ChipStyle.borderColor(isSelected: isSelected, tintColor: tintColor).cgColor
        contentView.layer.borderWidth = ChipStyle.borderWidth
        titleLabel.textColor = ChipStyle.textColor(isSelected: isSelected)
    }
}
