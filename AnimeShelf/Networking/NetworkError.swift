import Foundation

enum NetworkError: Error {
    case invalidURL
    case noConnection
    case badStatus(Int)
    case decoding

    var message: String {
        switch self {
        case .invalidURL:
            return "Something went wrong with the request."
        case .noConnection:
            return "No internet connection. Check your network and try again."
        case .badStatus(let code):
            return "The server returned an error (\(code)). Try again later."
        case .decoding:
            return "Could not read the server response."
        }
    }
}
