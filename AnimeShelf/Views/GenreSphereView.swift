import UIKit

final class GenreSphereView: UIView, UIScrollViewDelegate {

    private struct Chip {
        let genre: Genre
        let button: UIButton
        let position: CGPoint
        let rowWidth: CGFloat
    }

    // MARK: - Properties

    var onSelectionChanged: (() -> Void)?

    var selectedGenres: Set<Genre> = [] {
        didSet {
            updateChipColors()
        }
    }

    private let rowHeight: CGFloat = 56
    private let chipSpacing: CGFloat = 12
    private let curvature: CGFloat = 0.08

    private let scrollView = ChipScrollView()
    private let fadeMask = CAGradientLayer()
    private var chips: [Chip] = []
    private var tileHeight: CGFloat = 0

    // MARK: - Lifecycle

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        scrollView.delegate = self
        scrollView.showsHorizontalScrollIndicator = false
        scrollView.showsVerticalScrollIndicator = false
        addSubview(scrollView)

        fadeMask.type = .radial
        fadeMask.colors = [UIColor.black.cgColor, UIColor.black.cgColor, UIColor.clear.cgColor]
        fadeMask.locations = [0, 0.75, 1]
        fadeMask.startPoint = CGPoint(x: 0.5, y: 0.5)
        fadeMask.endPoint = CGPoint(x: 1.1, y: 1)
        layer.mask = fadeMask
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        guard scrollView.frame.size != bounds.size else { return }
        scrollView.frame = bounds
        fadeMask.frame = bounds
        createChips()
        scrollView.contentSize = CGSize(width: bounds.width * 1000, height: bounds.height * 1000)
        scrollView.contentOffset = CGPoint(x: bounds.width * 500, y: bounds.height * 500)
        placeChips()
    }

    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        placeChips()
    }

    // MARK: - Chips

    private func createChips() {
        chips.forEach { $0.button.removeFromSuperview() }
        chips = []

        let rowsCount = Int(bounds.height / rowHeight) + 2
        tileHeight = CGFloat(rowsCount) * rowHeight
        var genreIndex = 0

        for row in 0..<rowsCount {
            let y = CGFloat(row) * rowHeight + rowHeight / 2
            var rowButtons: [(genre: Genre, button: UIButton, x: CGFloat)] = []
            var x: CGFloat = 0
            while x < bounds.width + 200 {
                let genre = Genre.allCases[genreIndex % Genre.allCases.count]
                let button = makeButton(for: genre)
                rowButtons.append((genre, button, x + button.bounds.width / 2))
                x += button.bounds.width + chipSpacing
                genreIndex += 1
            }
            for item in rowButtons {
                scrollView.addSubview(item.button)
                chips.append(Chip(genre: item.genre, button: item.button, position: CGPoint(x: item.x, y: y), rowWidth: x))
            }
        }
        updateChipColors()
    }

    private func makeButton(for genre: Genre) -> UIButton {
        var configuration = UIButton.Configuration.filled()
        configuration.title = genre.title
        configuration.cornerStyle = .capsule
        configuration.contentInsets = NSDirectionalEdgeInsets(top: 10, leading: 16, bottom: 10, trailing: 16)
        configuration.background.strokeWidth = ChipStyle.borderWidth
        let button = UIButton(configuration: configuration)
        button.sizeToFit()
        button.addAction(UIAction { [weak self] _ in
            self?.toggle(genre)
        }, for: .touchUpInside)
        return button
    }

    private func toggle(_ genre: Genre) {
        if selectedGenres.contains(genre) {
            selectedGenres.remove(genre)
        } else {
            selectedGenres.insert(genre)
        }
        onSelectionChanged?()
    }

    private func updateChipColors() {
        for chip in chips {
            let isSelected = selectedGenres.contains(chip.genre)
            chip.button.configuration?.baseBackgroundColor = ChipStyle.backgroundColor(isSelected: isSelected)
            chip.button.configuration?.baseForegroundColor = ChipStyle.textColor(isSelected: isSelected)
            chip.button.configuration?.background.strokeColor = ChipStyle.borderColor(isSelected: isSelected)
        }
    }

    // MARK: - Sphere

    private func placeChips() {
        let offset = scrollView.contentOffset
        let center = CGPoint(x: bounds.midX, y: bounds.midY)

        for chip in chips {
            let x = repeating(chip.position.x - offset.x, around: center.x, every: chip.rowWidth)
            let y = repeating(chip.position.y - offset.y, around: center.y, every: tileHeight)
            let dx = (x - center.x) / center.x
            let dy = (y - center.y) / center.y
            let scale = 1 - curvature * (dx * dx + dy * dy)

            chip.button.center = CGPoint(
                x: offset.x + center.x + dx * center.x * scale,
                y: offset.y + center.y + dy * center.y * scale
            )
            chip.button.transform = CGAffineTransform(scaleX: scale, y: scale)
        }
    }

    private func repeating(_ value: CGFloat, around center: CGFloat, every period: CGFloat) -> CGFloat {
        let start = center - period / 2
        let remainder = (value - start).truncatingRemainder(dividingBy: period)
        return (remainder < 0 ? remainder + period : remainder) + start
    }
}

private final class ChipScrollView: UIScrollView {

    override func touchesShouldCancel(in view: UIView) -> Bool {
        true
    }
}
