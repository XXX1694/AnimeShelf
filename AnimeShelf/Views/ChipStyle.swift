import UIKit

enum ChipStyle {

    static let borderWidth: CGFloat = 1
    static let accentColor = UIColor(named: "AccentColor") ?? .systemIndigo

    static func backgroundColor(isSelected: Bool) -> UIColor {
        isSelected ? accentColor : .systemBackground
    }

    static func textColor(isSelected: Bool) -> UIColor {
        isSelected ? .white : .label
    }

    static func borderColor(isSelected: Bool) -> UIColor {
        isSelected ? accentColor : .systemGray4
    }
}
