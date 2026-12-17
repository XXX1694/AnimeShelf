import Foundation

struct AnimeService {

    private let baseURL = "https://kitsu.io/api/edge/anime"
    private let pageSize = 20

    func fetchAnime(filter: AnimeFilter, offset: Int, completion: @escaping (Result<[Anime], NetworkError>) -> Void) {
        guard let url = makeURL(filter: filter, offset: offset) else {
            completion(.failure(.invalidURL))
            return
        }

        URLSession.shared.dataTask(with: url) { data, response, error in
            let result = self.parse(data: data, response: response, error: error)
            DispatchQueue.main.async {
                completion(result)
            }
        }.resume()
    }

    func fetchRandomAnime(from genres: [Genre], skipping isSkipped: @escaping (String) -> Bool, completion: @escaping (Result<Anime?, NetworkError>) -> Void) {
        var filter = AnimeFilter()
        filter.genre = genres.randomElement()
        let offset = Int.random(in: 0...2) * pageSize
        fetchAnime(filter: filter, offset: offset) { result in
            completion(result.map { page in page.filter { !isSkipped($0.id) }.randomElement() })
        }
    }

    private func makeURL(filter: AnimeFilter, offset: Int) -> URL? {
        var queryItems = [
            URLQueryItem(name: "page[limit]", value: String(pageSize)),
            URLQueryItem(name: "page[offset]", value: String(offset)),
            URLQueryItem(name: "sort", value: filter.sortOrder.queryValue)
        ]
        if let subtype = filter.type.queryValue {
            queryItems.append(URLQueryItem(name: "filter[subtype]", value: subtype))
        }
        if filter.onlyFinished {
            queryItems.append(URLQueryItem(name: "filter[status]", value: "finished"))
        }
        if let genre = filter.genre {
            queryItems.append(URLQueryItem(name: "filter[categories]", value: genre.rawValue))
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
