import UIKit

final class ProfileViewController: UIViewController {

    // MARK: - Outlets

    @IBOutlet private weak var genresLabel: UILabel!

    // MARK: - Properties

    private let preferences = GenrePreferences()

    // MARK: - Lifecycle

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        showPreferences()
    }

    // MARK: - Navigation

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        guard let genresViewController = segue.destination as? GenresViewController else { return }
        genresViewController.onSave = { [weak self] in
            self?.navigationController?.popViewController(animated: true)
        }
    }

    // MARK: - Private

    private func showPreferences() {
        let genres = preferences.savedGenres ?? []
        genresLabel.text = genres.isEmpty
            ? "No genres selected yet."
            : genres.map { $0.title }.joined(separator: ", ")
    }
}
