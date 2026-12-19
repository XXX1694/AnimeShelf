import UIKit

final class GenresViewController: UIViewController {

    // MARK: - Outlets

    @IBOutlet private weak var sphereView: GenreSphereView!
    @IBOutlet private weak var saveButton: UIButton!

    // MARK: - Properties

    private let preferences = GenrePreferences()

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        sphereView.selectedGenres = Set(preferences.savedGenres)
        sphereView.onSelectionChanged = { [weak self] in
            self?.updateSaveButton()
        }
        updateSaveButton()
    }

    // MARK: - Actions

    @IBAction private func saveButtonTapped(_ sender: UIButton) {
        let genres = Genre.allCases.filter { sphereView.selectedGenres.contains($0) }
        preferences.save(genres)
        Haptics.success()
        if let navigationController {
            navigationController.popViewController(animated: true)
        } else {
            dismiss(animated: true)
        }
    }

    // MARK: - Private

    private func updateSaveButton() {
        let count = sphereView.selectedGenres.count
        saveButton.isEnabled = count > 0
        let title = count > 0 ? "Save (\(count))" : "Save"
        saveButton.configuration?.attributedTitle = AttributedString(title, attributes: AttributeContainer([.font: UIFont.boldSystemFont(ofSize: 17)]))
    }
}
