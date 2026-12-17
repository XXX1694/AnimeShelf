import UIKit

final class ProfileViewController: UIViewController {

    // MARK: - Outlets

    @IBOutlet private weak var genresLabel: UILabel!

    // MARK: - Properties

    private let preferences = GenrePreferences()

    // MARK: - Lifecycle

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        let genres = preferences.savedGenres
        genresLabel.text = genres.isEmpty
            ? "No genres selected yet."
            : genres.map { $0.title }.joined(separator: ", ")
    }
}
