import UIKit

final class GenreSphereView: UIView, UIScrollViewDelegate {

    private struct Chip {
        let genre: Genre
        let container: UIView
        let button: UIButton
        let position: CGPoint
        let rowWidth: CGFloat
    }

    // MARK: - Properties

    var onSelectionChanged: (() -> Void)?

    var selectedGenres: Set<Genre> = [] {
        didSet {
            updateChipStyles()
        }
    }

    private let rowHeight: CGFloat = 60
    private let chipSpacing: CGFloat = 12
    private let curvature: CGFloat = 0.08
    private let depthFade: CGFloat = 0.4
    private let maxTilt: CGFloat = 0.8
    private let perspective: CGFloat = 1 / 400

    private let scrollView = ChipScrollView()
    private let fadeMask = CAGradientLayer()
    private var chips: [Chip] = []
    private var tileHeight: CGFloat = 0
    private let tickWidth: CGFloat = 90
    private var lastTick = CGPoint.zero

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
        animateAppearance()
    }

    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        placeChips()
        tickIfNeeded()
    }

    // MARK: - Chips

    private func createChips() {
        chips.forEach { $0.container.removeFromSuperview() }
        chips = []

        let rowsCount = Int(bounds.height / rowHeight) + 2
        tileHeight = CGFloat(rowsCount) * rowHeight
        var genreIndex = 0

        for row in 0..<rowsCount {
            let y = CGFloat(row) * rowHeight + rowHeight / 2
            var rowChips: [(genre: Genre, container: UIView, button: UIButton, x: CGFloat)] = []
            var x: CGFloat = 0
            while x < bounds.width + 200 {
                let genre = Genre.allCases[genreIndex % Genre.allCases.count]
                let (container, button) = makeChip(for: genre)
                rowChips.append((genre, container, button, x + container.bounds.width / 2))
                x += container.bounds.width + chipSpacing
                genreIndex += 1
            }
            for item in rowChips {
                scrollView.addSubview(item.container)
                let position = CGPoint(x: item.x, y: y)
                chips.append(Chip(genre: item.genre, container: item.container, button: item.button, position: position, rowWidth: x))
            }
        }
        updateChipStyles()
    }

    private func makeChip(for genre: Genre) -> (UIView, UIButton) {
        var configuration = UIButton.Configuration.filled()
        configuration.title = genre.chipTitle
        configuration.cornerStyle = .capsule
        configuration.contentInsets = NSDirectionalEdgeInsets(top: 12, leading: 18, bottom: 12, trailing: 18)
        configuration.background.strokeWidth = ChipStyle.borderWidth
        configuration.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { attributes in
            var attributes = attributes
            attributes.font = .systemFont(ofSize: 16, weight: .semibold)
            return attributes
        }

        let button = UIButton(configuration: configuration)
        button.accessibilityLabel = genre.title
        button.sizeToFit()
        button.addAction(UIAction { [weak self] action in
            guard let button = action.sender as? UIButton else { return }
            self?.toggle(genre, tappedButton: button)
        }, for: .touchUpInside)

        let container = UIView(frame: button.bounds)
        container.layer.shadowColor = ChipStyle.accentColor.cgColor
        container.layer.shadowOffset = CGSize(width: 0, height: 6)
        container.layer.shadowRadius = 12
        container.layer.shadowPath = UIBezierPath(roundedRect: button.bounds, cornerRadius: button.bounds.height / 2).cgPath
        container.addSubview(button)
        return (container, button)
    }

    private func toggle(_ genre: Genre, tappedButton: UIButton) {
        if selectedGenres.contains(genre) {
            selectedGenres.remove(genre)
        } else {
            selectedGenres.insert(genre)
        }
        Haptics.selection()
        bounce(tappedButton)
        onSelectionChanged?()
    }

    private func updateChipStyles() {
        for chip in chips {
            let isSelected = selectedGenres.contains(chip.genre)
            chip.button.configuration?.baseBackgroundColor = ChipStyle.backgroundColor(isSelected: isSelected)
            chip.button.configuration?.baseForegroundColor = ChipStyle.textColor(isSelected: isSelected)
            chip.button.configuration?.background.strokeColor = ChipStyle.borderColor(isSelected: isSelected)
            chip.button.accessibilityTraits = isSelected ? [.button, .selected] : .button
            chip.container.layer.shadowOpacity = isSelected ? 0.35 : 0
        }
    }

    // MARK: - Haptics

    private func tickIfNeeded() {
        let offset = scrollView.contentOffset
        let tick = CGPoint(x: (offset.x / tickWidth).rounded(.down), y: (offset.y / rowHeight).rounded(.down))
        guard tick != lastTick else { return }
        lastTick = tick
        if scrollView.isTracking || scrollView.isDecelerating {
            Haptics.selection()
        }
    }

    // MARK: - Animations

    private func bounce(_ button: UIButton) {
        guard !UIAccessibility.isReduceMotionEnabled else { return }
        button.transform = CGAffineTransform(scaleX: 0.85, y: 0.85)
        UIView.animate(withDuration: 0.5, delay: 0, usingSpringWithDamping: 0.4, initialSpringVelocity: 0.8, options: .allowUserInteraction) {
            button.transform = .identity
        }
    }

    private func animateAppearance() {
        guard !UIAccessibility.isReduceMotionEnabled else { return }
        let center = CGPoint(x: bounds.midX, y: bounds.midY)
        let radius = max(bounds.width, bounds.height) / 2

        for chip in chips {
            let point = scrollView.convert(chip.container.center, to: self)
            let distance = hypot(point.x - center.x, point.y - center.y) / radius
            chip.button.alpha = 0
            chip.button.transform = CGAffineTransform(scaleX: 0.4, y: 0.4)
            UIView.animate(withDuration: 0.7, delay: 0.1 + distance * 0.35, usingSpringWithDamping: 0.65, initialSpringVelocity: 0.5, options: .allowUserInteraction) {
                chip.button.alpha = 1
                chip.button.transform = .identity
            }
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
            let distance = dx * dx + dy * dy
            let scale = 1 - curvature * distance

            chip.container.center = CGPoint(
                x: offset.x + center.x + dx * center.x * scale,
                y: offset.y + center.y + dy * center.y * scale
            )
            chip.container.transform3D = sphereTransform(dx: dx, dy: dy, scale: scale)
            chip.container.alpha = max(0.35, 1 - depthFade * distance)
        }
    }

    private func sphereTransform(dx: CGFloat, dy: CGFloat, scale: CGFloat) -> CATransform3D {
        var transform = CATransform3DIdentity
        transform.m34 = -perspective
        transform = CATransform3DRotate(transform, dx * maxTilt, 0, 1, 0)
        transform = CATransform3DRotate(transform, -dy * maxTilt, 1, 0, 0)
        return CATransform3DScale(transform, scale, scale, 1)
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
