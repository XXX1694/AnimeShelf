import UIKit

final class GenreChipCell: UICollectionViewCell {

    static let reuseIdentifier = "GenreChipCell"
    static let nib = UINib(nibName: "GenreChipCell", bundle: nil)

    @IBOutlet private weak var titleLabel: UILabel!

    override var isSelected: Bool {
        didSet {
            updateColors()
        }
    }

    override func awakeFromNib() {
        super.awakeFromNib()
        contentView.layer.borderWidth = ChipStyle.borderWidth
        updateColors()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        contentView.layer.cornerRadius = contentView.bounds.height / 2
    }

    func configure(title: String) {
        titleLabel.text = title
    }

    private func updateColors() {
        contentView.backgroundColor = ChipStyle.backgroundColor(isSelected: isSelected)
        contentView.layer.borderColor = ChipStyle.borderColor(isSelected: isSelected).cgColor
        titleLabel.textColor = ChipStyle.textColor(isSelected: isSelected)
    }
}
