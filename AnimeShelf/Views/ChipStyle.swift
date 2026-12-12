import UIKit

enum ChipStyle {

    static let borderWidth: CGFloat = 1

    static func backgroundColor(isSelected: Bool, tintColor: UIColor) -> UIColor {
        isSelected ? tintColor : .systemBackground
    }

    static func textColor(isSelected: Bool) -> UIColor {
        isSelected ? .white : .label
    }

    static func borderColor(isSelected: Bool, tintColor: UIColor) -> UIColor {
        isSelected ? tintColor : .systemGray4
    }
}
