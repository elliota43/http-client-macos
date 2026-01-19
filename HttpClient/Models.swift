import Foundation

// MARK: - HTTP Method
enum HTTPMethod: String, CaseIterable, Identifiable, Codable {
    case GET, POST, PUT, DELETE, PATCH, HEAD, OPTIONS
    var id: String { self.rawValue }
    
    var color: String {
        switch self {
        case .GET: return "blue"
        case .POST: return "green"
        case .PUT: return "orange"
        case .DELETE: return "red"
        case .PATCH: return "purple"
        case .HEAD: return "gray"
        case .OPTIONS: return "cyan"
        }
    }
}

// MARK: - Authentication
enum AuthType: String, CaseIterable, Identifiable, Codable {
    case none = "No Auth"
    case bearer = "Bearer Token"
    case basic = "Basic Auth"
    case apiKey = "API Key"
    
    var id: String { self.rawValue }
}

struct Authentication: Codable, Equatable {
    var type: AuthType = .none
    var token: String = ""
    var username: String = ""
    var password: String = ""
    var apiKey: String = ""
    var apiValue: String = ""
    var apiKeyLocation: APIKeyLocation = .header
    
    enum APIKeyLocation: String, CaseIterable, Codable {
        case header = "Header"
        case query = "Query Params"
    }
}

// MARK: - Header
struct Header: Identifiable, Hashable, Codable {
    var id = UUID()
    var key: String
    var value: String
    var enabled: Bool = true
}

// MARK: - Query Parameter
struct QueryParam: Identifiable, Hashable, Codable {
    var id = UUID()
    var key: String
    var value: String
    var enabled: Bool = true
}

// MARK: - Request
struct HTTPRequest: Identifiable, Codable, Equatable {
    var id = UUID()
    var name: String = "Untitled Request"
    var url: String = ""
    var method: HTTPMethod = .GET
    var headers: [Header] = [
        Header(key: "Content-Type", value: "application/json")
    ]
    var queryParams: [QueryParam] = []
    var body: String = ""
    var auth: Authentication = Authentication()
    var collectionId: UUID?
    var createdAt: Date = Date()
    var description: String = ""
    
    var fullURL: String {
        guard var components = URLComponents(string: url) else { return url }
        
        let enabledParams = queryParams.filter { $0.enabled && !$0.key.isEmpty }
        if !enabledParams.isEmpty {
            components.queryItems = enabledParams.map {
                URLQueryItem(name: $0.key, value: $0.value)
            }
        }
        
        return components.url?.absoluteString ?? url
    }
}

// MARK: - Response
struct HTTPResponse: Identifiable, Codable {
    var id = UUID()
    var requestId: UUID
    var statusCode: Int
    var headers: [String: String]
    var body: Data
    var responseTime: TimeInterval
    var responseSize: Int64
    var error: String?
    var timestamp: Date = Date()
    
    var bodyString: String {
        String(data: body, encoding: .utf8) ?? "Unable to decode response"
    }
    
    var prettyJSON: String? {
        guard let jsonObject = try? JSONSerialization.jsonObject(with: body, options: []),
              let prettyData = try? JSONSerialization.data(withJSONObject: jsonObject, options: .prettyPrinted),
              let prettyString = String(data: prettyData, encoding: .utf8) else {
            return nil
        }
        return prettyString
    }
    
    var statusColor: String {
        switch statusCode {
        case 200..<300: return "green"
        case 300..<400: return "blue"
        case 400..<500: return "orange"
        case 500..<600: return "red"
        default: return "gray"
        }
    }
}

// MARK: - Collection
struct RequestCollection: Identifiable, Codable, Equatable {
    var id = UUID()
    var name: String
    var description: String = ""
    var color: String = "blue"
    var createdAt: Date = Date()
}

// MARK: - History Entry
struct HistoryEntry: Identifiable, Codable {
    var id = UUID()
    var request: HTTPRequest
    var response: HTTPResponse?
    var timestamp: Date = Date()
}

// MARK: - Environment Variable
struct EnvironmentVariable: Identifiable, Codable, Equatable, Hashable {
    var id = UUID()
    var key: String
    var value: String
    var enabled: Bool = true
}

struct RequestEnvironment: Identifiable, Codable, Equatable, Hashable {
    var id = UUID()
    var name: String
    var variables: [EnvironmentVariable] = []
    var isActive: Bool = false
}
