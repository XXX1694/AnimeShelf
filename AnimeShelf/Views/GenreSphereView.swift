import UIKit

final class GenreSphereView: UIView {

    private struct Chip {
        let genre: Genre
        let button: UIButton
        let rowWidth: CGFloat
        let baseCenter: CGPoint
    }

    // MARK: - Properties

    var onSelectionChanged: ((Set<Genre>) -> Void)?

    var selectedGenres: Set<Genre> = [] {
        didSet {
            updateChipStyles()
        }
    }

    private let rowHeight: CGFloat = 56
    private let chipSpacing: CGFloat = 12
    private let curvature: CGFloat = 0.95
    private let edgeFade: CGFloat = 48
    private let rowShift: CGFloat = 47
    private let friction: CGFloat = 0.95

    private let canvas = UIView()
    private let horizontalFade = CAGradientLayer()
    private let verticalFade = CAGradientLayer()
    private var chips: [Chip] = []
    private var tileHeight: CGFloat = 0
    private var builtForSize: CGSize = .zero
    private var offset: CGPoint = .zero
    private var velocity: CGPoint = .zero
    private var displayLink: CADisplayLink?

    // MARK: - Lifecycle

    override init(frame: CGRect) {
        super.init(frame: frame)
        setUp()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setUp()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        canvas.frame = bounds
        if bounds.size != builtForSize {
            buildChips()
            updateFades()
        }
        layoutChips()
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        if window == nil {
            stopDeceleration()
        }
    }

    override func tintColorDidChange() {
        super.tintColorDidChange()
        updateChipStyles()
    }

    // MARK: - Building

    private func setUp() {
        clipsToBounds = true
        addSubview(canvas)
        canvas.layer.mask = horizontalFade
        layer.mask = verticalFade
        horizontalFade.startPoint = CGPoint(x: 0, y: 0.5)
        horizontalFade.endPoint = CGPoint(x: 1, y: 0.5)
        addGestureRecognizer(UIPanGestureRecognizer(target: self, action: #selector(handlePan(_:))))
    }

    private func buildChips() {
        chips.forEach { $0.button.removeFromSuperview() }
        chips = []
        builtForSize = bounds.size
        guard bounds.width > 0, bounds.height > 0 else { return }

        let genres = Genre.allCases
        let minimumRowWidth = bounds.width + 200
        let rowsCount = Int(ceil((bounds.height + rowHeight * 2) / rowHeight))
        var genreIndex = 0

        for row in 0..<rowsCount {
            var rowButtons: [(genre: Genre, button: UIButton, x: CGFloat)] = []
            var x: CGFloat = 0
            while x < minimumRowWidth {
                let genre = genres[genreIndex % genres.count]
                let button = makeButton(for: genre)
                rowButtons.append((genre, button, x + button.bounds.width / 2))
                x += button.bounds.width + chipSpacing
                genreIndex += 1
            }
            let y = CGFloat(row) * rowHeight + rowHeight / 2
            let shift = CGFloat(row) * rowShift
            for item in rowButtons {
                canvas.addSubview(item.button)
                chips.append(Chip(genre: item.genre, button: item.button, rowWidth: x, baseCenter: CGPoint(x: item.x + shift, y: y)))
            }
        }
        tileHeight = CGFloat(rowsCount) * rowHeight
        updateChipStyles()
    }

    private func updateFades() {
        let colors = [UIColor.clear.cgColor, UIColor.black.cgColor, UIColor.black.cgColor, UIColor.clear.cgColor]
        let fadeX = NSNumber(value: Double(min(edgeFade / bounds.width, 0.5)))
        let fadeY = NSNumber(value: Double(min(edgeFade / bounds.height, 0.5)))
        horizontalFade.frame = bounds
        horizontalFade.colors = colors
        horizontalFade.locations = [0, fadeX, NSNumber(value: 1 - fadeX.doubleValue), 1]
        verticalFade.frame = bounds
        verticalFade.colors = colors
        verticalFade.locations = [0, fadeY, NSNumber(value: 1 - fadeY.doubleValue), 1]
    }

    private func makeButton(for genre: Genre) -> UIButton {
        var configuration = UIButton.Configuration.filled()
        configuration.title = genre.title
        configuration.cornerStyle = .capsule
        configuration.contentInsets = NSDirectionalEdgeInsets(top: 10, leading: 16, bottom: 10, trailing: 16)
        configuration.background.strokeWidth = ChipStyle.borderWidth
        let button = UIButton(configuration: configuration)
        button.bounds.size = button.intrinsicContentSize
        button.addAction(UIAction { [weak self] _ in
            self?.toggle(genre)
        }, for: .touchUpInside)
        return button
    }

    private func updateChipStyles() {
        for chip in chips {
            let isSelected = selectedGenres.contains(chip.genre)
            chip.button.configuration?.baseBackgroundColor = ChipStyle.backgroundColor(isSelected: isSelected, tintColor: tintColor)
            chip.button.configuration?.baseForegroundColor = ChipStyle.textColor(isSelected: isSelected)
            chip.button.configuration?.background.strokeColor = ChipStyle.borderColor(isSelected: isSelected, tintColor: tintColor)
        }
    }

    private func toggle(_ genre: Genre) {
        if selectedGenres.contains(genre) {
            selectedGenres.remove(genre)
        } else {
            selectedGenres.insert(genre)
        }
        onSelectionChanged?(selectedGenres)
    }

    // MARK: - Layout

    private func layoutChips() {
        let center = CGPoint(x: bounds.midX, y: bounds.midY)
        let halfWidth = bounds.width / 2
        let halfHeight = bounds.height / 2
        guard halfWidth > 0, halfHeight > 0 else { return }

        for chip in chips {
            let flatX = wrapped(chip.baseCenter.x + offset.x, period: chip.rowWidth, start: -100)
            let flatY = wrapped(chip.baseCenter.y + offset.y, period: tileHeight, start: -rowHeight)
            let dx = flatX - center.x
            let dy = flatY - center.y
            let normalizedX = dx / halfWidth
            let normalizedY = dy / halfHeight
            let angle = sqrt(normalizedX * normalizedX + normalizedY * normalizedY) * curvature
            let isVisible = angle < .pi / 2
            let pull = angle > 0 ? sin(angle) / angle : 1
            let depth = isVisible ? cos(angle) : 0

            chip.button.center = CGPoint(x: center.x + dx * pull, y: center.y + dy * pull)
            let scale = 0.35 + 0.65 * depth
            chip.button.transform = CGAffineTransform(scaleX: scale, y: scale)
            chip.button.alpha = min(1, depth * 1.6)
            chip.button.isUserInteractionEnabled = depth > 0.25
        }
    }

    private func wrapped(_ value: CGFloat, period: CGFloat, start: CGFloat) -> CGFloat {
        guard period > 0 else { return value }
        let remainder = (value - start).truncatingRemainder(dividingBy: period)
        return (remainder < 0 ? remainder + period : remainder) + start
    }

    // MARK: - Scrolling

    @objc private func handlePan(_ gesture: UIPanGestureRecognizer) {
        switch gesture.state {
        case .began:
            stopDeceleration()
        case .changed:
            let translation = gesture.translation(in: self)
            offset.x += translation.x
            offset.y += translation.y
            gesture.setTranslation(.zero, in: self)
            layoutChips()
        case .ended, .cancelled:
            velocity = gesture.velocity(in: self)
            startDeceleration()
        default:
            break
        }
    }

    private func startDeceleration() {
        stopDeceleration()
        let link = CADisplayLink(target: self, selector: #selector(decelerationStep(_:)))
        link.add(to: .main, forMode: .common)
        displayLink = link
    }

    @objc private func decelerationStep(_ link: CADisplayLink) {
        let frameDuration = CGFloat(link.targetTimestamp - link.timestamp)
        offset.x += velocity.x * frameDuration
        offset.y += velocity.y * frameDuration
        let decay = pow(friction, frameDuration * 60)
        velocity.x *= decay
        velocity.y *= decay
        layoutChips()
        if abs(velocity.x) < 5 && abs(velocity.y) < 5 {
            stopDeceleration()
        }
    }

    private func stopDeceleration() {
        displayLink?.invalidate()
        displayLink = nil
    }
}
