import UIKit

final class LibraryViewController: UIViewController {
    @IBOutlet private weak var searchBar: UISearchBar!
    @IBOutlet private weak var statusLabel: UILabel!
    @IBOutlet private weak var spinner: UIActivityIndicatorView!
    @IBOutlet private weak var retryButton: UIButton!
    @IBOutlet private weak var offlineButton: UIButton!
    @IBOutlet private weak var actionRow: UIStackView!
    @IBOutlet private weak var tableView: UITableView!
    @IBOutlet private weak var filterButton: UIBarButtonItem!

    var favoritesOnly = false
    var initialQuery = ""

    private let service = ExerciseService()
    private var all: [Exercise] = []
    private var displayed: [Exercise] = []
    private var offline: [Exercise] = []
    private var selectedLevel: String?
    private var status: String?
    private var request: Task<Void, Never>?
    private var favorites: ExerciseFavorites { .init(email: AppSession.email) }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = favoritesOnly ? "Favorites" : "Exercise library"
        searchBar.text = initialQuery
        searchBar.searchTextField.accessibilityIdentifier = "library.search"
        filterButton.accessibilityIdentifier = "library.filter"
        statusLabel.accessibilityIdentifier = "library.status"
        retryButton.accessibilityIdentifier = "library.retry"
        offlineButton.accessibilityIdentifier = "library.offline"
        tableView.accessibilityIdentifier = "library.list"
        tableView.keyboardDismissMode = .onDrag
        if favoritesOnly { showSaved() } else { loadCatalog() }
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if favoritesOnly { showSaved() }
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        if isMovingFromParent { request?.cancel() }
    }

    // MARK: - Catalog states

    @IBAction private func retry(_ sender: Any) {
        loadCatalog()
    }

    private func loadCatalog() {
        request?.cancel()
        spinner.startAnimating()
        actionRow.isHidden = true
        status = "Loading exercises…"
        filterExercises()
        request = Task { [weak self] in
            guard let self else { return }
            do {
                #if DEBUG
                let mode = UserDefaults.standard.string(forKey: "FitHerCatalogMode")
                if ["sample", "offline"].contains(mode) {
                    offline = await ExerciseService(cacheURL: nil).offlineExercises()
                    if mode == "offline" { throw URLError(.notConnectedToInternet) }
                    showOffline()
                    return
                }
                if mode == "loading" { try await Task.sleep(nanoseconds: 12_000_000_000) }
                #endif
                offline = await service.offlineExercises()
                let fresh = try await service.fetch()
                try Task.checkCancellation()
                all = fresh
                status = nil
                spinner.stopAnimating()
                filterExercises()
            } catch {
                guard !Task.isCancelled else { return }
                spinner.stopAnimating()
                status = "Couldn’t load the live catalog. Check your connection or try the offline library."
                offlineButton.isHidden = offline.isEmpty
                actionRow.isHidden = false
                filterExercises()
            }
        }
    }

    @IBAction private func showOffline() {
        all = offline
        spinner.stopAnimating()
        actionRow.isHidden = true
        status = "Offline library"
        filterExercises()
    }

    private func showSaved() {
        spinner.stopAnimating()
        actionRow.isHidden = true
        all = favorites.exercises
        status = nil
        filterExercises()
    }

    private func filterExercises() {
        let query = (searchBar.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        displayed = all.filter { exercise in
            let searchable = ([exercise.name, exercise.category, exercise.equipment ?? ""] + exercise.primaryMuscles)
                .joined(separator: " ")
            return (selectedLevel == nil || selectedLevel == exercise.level)
                && (query.isEmpty || searchable.localizedCaseInsensitiveContains(query))
        }
        var message = status
        if displayed.isEmpty && (status == nil || !all.isEmpty) {
            message = favoritesOnly && all.isEmpty
                ? "No favorites yet. Save an exercise from its detail screen."
                : "No matching exercises. Try another search or level."
        }
        statusLabel.text = message
        statusLabel.isHidden = message == nil
        filterButton.title = selectedLevel?.capitalized ?? "Filter"
        tableView.reloadData()
    }

    // MARK: - Navigation

    @IBAction private func openFilter(_ sender: Any) {
        guard let controller = storyboard?.instantiateViewController(withIdentifier: "LibraryFilter")
                as? LibraryFilterViewController else { return }
        controller.selectedLevel = selectedLevel
        controller.delegate = self
        if let sheet = controller.sheetPresentationController {
            sheet.detents = [.medium(), .large()]
            sheet.prefersGrabberVisible = true
        }
        present(controller, animated: true)
    }
}

extension LibraryViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { displayed.count }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "ExerciseCell", for: indexPath)
        (cell as? ExerciseCell)?.configure(with: displayed[indexPath.row])
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        guard let controller = storyboard?.instantiateViewController(withIdentifier: "LibraryDetail")
                as? LibraryDetailViewController else { return }
        controller.exercise = displayed[indexPath.row]
        navigationController?.pushViewController(controller, animated: true)
    }
}

extension LibraryViewController: UISearchBarDelegate {
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        filterExercises()
    }

    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        searchBar.resignFirstResponder()
    }
}

extension LibraryViewController: LibraryFilterDelegate {
    func libraryFilter(_ controller: LibraryFilterViewController, didSelect level: String?) {
        selectedLevel = level
        filterExercises()
        controller.dismiss(animated: true)
    }
}
