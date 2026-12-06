import UIKit

final class GenresViewController: UIViewController {

    // MARK: - Outlets

    @IBOutlet private weak var collectionView: UICollectionView!
    @IBOutlet private weak var saveButton: UIButton!

    // MARK: - Properties

    var onSave: (() -> Void)?

    private let preferences = GenrePreferences()
    private let allGenres = Genre.allCases
    private var selectedGenres: Set<Genre> = []

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.allowsMultipleSelection = true
        collectionView.register(GenreChipCell.nib, forCellWithReuseIdentifier: GenreChipCell.reuseIdentifier)
        selectedGenres = Set(preferences.savedGenres ?? [])
        selectSavedGenres()
        updateSaveButton()
    }

    // MARK: - Actions

    @IBAction private func saveButtonTapped(_ sender: UIButton) {
        preferences.save(allGenres.filter { selectedGenres.contains($0) })
        onSave?()
    }

    // MARK: - Private

    private func selectSavedGenres() {
        collectionView.reloadData()
        for (index, genre) in allGenres.enumerated() where selectedGenres.contains(genre) {
            collectionView.selectItem(at: IndexPath(item: index, section: 0), animated: false, scrollPosition: [])
        }
    }

    private func updateSaveButton() {
        saveButton.isEnabled = !selectedGenres.isEmpty
    }
}

// MARK: - UICollectionViewDataSource

extension GenresViewController: UICollectionViewDataSource {

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        allGenres.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: GenreChipCell.reuseIdentifier, for: indexPath) as! GenreChipCell
        cell.configure(title: allGenres[indexPath.item].title)
        return cell
    }
}

// MARK: - UICollectionViewDelegate

extension GenresViewController: UICollectionViewDelegate {

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        selectedGenres.insert(allGenres[indexPath.item])
        updateSaveButton()
    }

    func collectionView(_ collectionView: UICollectionView, didDeselectItemAt indexPath: IndexPath) {
        selectedGenres.remove(allGenres[indexPath.item])
        updateSaveButton()
    }
}
