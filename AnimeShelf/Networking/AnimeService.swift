import Foundation

final class AnimeService {

    private let baseURL = "https://kitsu.io/api/edge/anime"
    private let pageSize = 20
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    func fetchAnime(filter: AnimeFilter, completion: @escaping (Result<[Anime], NetworkError>) -> Void) {
        guard let url = makeURL(filter: filter) else {
            completion(.failure(.invalidURL))
            return
        }

        var request = URLRequest(url: url)
        request.setValue("application/vnd.api+json", forHTTPHeaderField: "Accept")

        session.dataTask(with: request) { [weak self] data, response, error in
            guard let self else { return }
            let result = self.parse(data: data, response: response, error: error)
            DispatchQueue.main.async {
                completion(result)
            }
        }.resume()
    }

    // MARK: - Private

    private func makeURL(filter: AnimeFilter) -> URL? {
        var queryItems = [
            URLQueryItem(name: "page[limit]", value: String(pageSize)),
            URLQueryItem(name: "sort", value: filter.sortOrder.queryValue)
        ]
        if let subtype = filter.type.queryValue {
            queryItems.append(URLQueryItem(name: "filter[subtype]", value: subtype))
        }
        if filter.onlyFinished {
            queryItems.append(URLQueryItem(name: "filter[status]", value: "finished"))
        }

        var components = URLComponents(string: baseURL)
        components?.queryItems = queryItems
        return components?.url
    }

    private func parse(data: Data?, response: URLResponse?, error: Error?) -> Result<[Anime], NetworkError> {
        if error != nil {
            return .failure(.noConnection)
        }
        guard let httpResponse = response as? HTTPURLResponse else {
            return .failure(.noConnection)
        }
        guard (200..<300).contains(httpResponse.statusCode) else {
            return .failure(.badStatus(httpResponse.statusCode))
        }
        guard let data else {
            return .failure(.decoding)
        }
        do {
            let decoded = try JSONDecoder().decode(AnimeListResponse.self, from: data)
            return .success(decoded.data)
        } catch {
            return .failure(.decoding)
        }
    }
}
