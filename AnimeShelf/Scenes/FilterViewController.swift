import UIKit

protocol FilterViewControllerDelegate: AnyObject {
    func filterViewController(_ controller: FilterViewController, didApply filter: AnimeFilter)
}

final class FilterViewController: UIViewController {

    // MARK: - Outlets

    @IBOutlet private weak var sortControl: UISegmentedControl!
    @IBOutlet private weak var typeControl: UISegmentedControl!
    @IBOutlet private weak var finishedSwitch: UISwitch!

    // MARK: - Properties

    weak var delegate: FilterViewControllerDelegate?
    var filter = AnimeFilter()

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        sortControl.selectedSegmentIndex = filter.sortOrder.rawValue
        typeControl.selectedSegmentIndex = filter.type.rawValue
        finishedSwitch.isOn = filter.onlyFinished
    }

    // MARK: - Actions

    @IBAction private func controlChanged(_ sender: UIControl) {
        Haptics.selection()
    }

    @IBAction private func cancelTapped(_ sender: UIBarButtonItem) {
        dismiss(animated: true)
    }

    @IBAction private func applyTapped(_ sender: UIBarButtonItem) {
        var newFilter = filter
        newFilter.sortOrder = SortOrder(rawValue: sortControl.selectedSegmentIndex) ?? .popularity
        newFilter.type = AnimeType(rawValue: typeControl.selectedSegmentIndex) ?? .all
        newFilter.onlyFinished = finishedSwitch.isOn
        Haptics.success()
        delegate?.filterViewController(self, didApply: newFilter)
        dismiss(animated: true)
    }
}
