import Foundation

// MARK: - Network Error

enum NetworkError: Error {
    case invalidURL
    case noData
    case decodingError
    case serverError(Int)
    case unknown
    
    var localizedDescription: String {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .noData:
            return "No data received"
        case .decodingError:
            return "Failed to decode data"
        case .serverError(let code):
            return "Server error: \(code)"
        case .unknown:
            return "Unknown error occurred"
        }
    }
}

// MARK: - Todo Models

struct TodoResponse: Codable {
    let todos: [TodoModel]
    let total: Int
    let skip: Int
    let limit: Int
}

struct TodoModel: Codable {
    let id: Int
    let todo: String
    let completed: Bool
    let userId: Int
}

// MARK: - Network Service Protocol

protocol NetworkServiceProtocol {
    func fetchTodos(completion: @escaping (Result<[TodoModel], NetworkError>) -> Void)
}

// MARK: - Network Service

final class NetworkService: NetworkServiceProtocol {
    
    static let shared = NetworkService()
    
    private let baseURL = "https://dummyjson.com"
    private let session: URLSession
    
    private init() {
        let configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForRequest = 30
        configuration.timeoutIntervalForResource = 60
        self.session = URLSession(configuration: configuration)
    }
    
    // MARK: - Fetch Todos
    
    func fetchTodos(completion: @escaping (Result<[TodoModel], NetworkError>) -> Void) {
        guard let url = URL(string: "\(baseURL)/todos") else {
            completion(.failure(.invalidURL))
            return
        }
        
        // Выполняем запрос в фоновом потоке
        let task = session.dataTask(with: url) { data, response, error in
            
            if let _ = error {
                completion(.failure(.unknown))
                return
            }
            
            if let httpResponse = response as? HTTPURLResponse {
                guard (200...299).contains(httpResponse.statusCode) else {
                    completion(.failure(.serverError(httpResponse.statusCode)))
                    return
                }
            }
            
            guard let data = data else {
                completion(.failure(.noData))
                return
            }
            
            do {
                let decoder = JSONDecoder()
                let todoResponse = try decoder.decode(TodoResponse.self, from: data)
                completion(.success(todoResponse.todos))
            } catch {
                print("Decoding error: \(error)")
                completion(.failure(.decodingError))
            }
        }
        
        task.resume()
    }
}
