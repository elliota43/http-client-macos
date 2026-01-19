import Foundation

enum NetworkError: LocalizedError {
    case invalidURL
    case noData
    case timeout
    case sslError
    case connectionFailed
    case unauthorized
    case serverError(Int)
    case decodingError
    case unknown(Error)
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL format"
        case .noData:
            return "No data received from server"
        case .timeout:
            return "Request timed out. Please check your connection and try again."
        case .sslError:
            return "SSL certificate validation failed"
        case .connectionFailed:
            return "Could not connect to server. Please check your internet connection."
        case .unauthorized:
            return "Authentication failed. Please check your credentials."
        case .serverError(let code):
            return "Server error (Status code: \(code))"
        case .decodingError:
            return "Failed to decode server response"
        case .unknown(let error):
            return "An error occurred: \(error.localizedDescription)"
        }
    }
    
    var recoverySuggestion: String? {
        switch self {
        case .invalidURL:
            return "Please check the URL format and try again."
        case .noData:
            return "The server returned an empty response."
        case .timeout:
            return "Try increasing the timeout or check your network connection."
        case .sslError:
            return "The server's SSL certificate could not be verified."
        case .connectionFailed:
            return "Make sure you're connected to the internet and the server is reachable."
        case .unauthorized:
            return "Check your authentication credentials and try again."
        case .serverError:
            return "The server encountered an error. Please try again later."
        case .decodingError:
            return "The response format was unexpected."
        case .unknown:
            return "Please try again or contact support if the issue persists."
        }
    }
}

@MainActor
class NetworkService {
    static let shared = NetworkService()
    
    private init() {}
    
    func sendRequest(_ request: HTTPRequest, timeout: TimeInterval = 30.0) async throws -> HTTPResponse {
        // Validate URL
        guard let url = URL(string: request.fullURL) else {
            throw NetworkError.invalidURL
        }
        
        // Create URLRequest
        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = request.method.rawValue
        urlRequest.timeoutInterval = timeout
        
        // Add headers
        for header in request.headers where header.enabled && !header.key.isEmpty {
            urlRequest.setValue(header.value, forHTTPHeaderField: header.key)
        }
        
        // Apply authentication
        applyAuthentication(request.auth, to: &urlRequest)
        
        // Add body (if not GET or HEAD)
        if request.method != .GET && request.method != .HEAD && !request.body.isEmpty {
            urlRequest.httpBody = request.body.data(using: .utf8)
        }
        
        // Track request timing
        let startTime = Date()
        
        do {
            let (data, response) = try await URLSession.shared.data(for: urlRequest)
            
            let endTime = Date()
            let responseTime = endTime.timeIntervalSince(startTime)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw NetworkError.noData
            }
            
            // Extract headers
            var headers: [String: String] = [:]
            for (key, value) in httpResponse.allHeaderFields {
                if let key = key as? String, let value = value as? String {
                    headers[key] = value
                }
            }
            
            // Check for HTTP errors
            if httpResponse.statusCode == 401 {
                throw NetworkError.unauthorized
            } else if httpResponse.statusCode >= 500 {
                throw NetworkError.serverError(httpResponse.statusCode)
            }
            
            return HTTPResponse(
                requestId: request.id,
                statusCode: httpResponse.statusCode,
                headers: headers,
                body: data,
                responseTime: responseTime,
                responseSize: Int64(data.count),
                error: nil
            )
            
        } catch let error as URLError {
            throw mapURLError(error)
        } catch {
            throw NetworkError.unknown(error)
        }
    }
    
    private func applyAuthentication(_ auth: Authentication, to request: inout URLRequest) {
        switch auth.type {
        case .none:
            break
            
        case .bearer:
            if !auth.token.isEmpty {
                request.setValue("Bearer \(auth.token)", forHTTPHeaderField: "Authorization")
            }
            
        case .basic:
            if !auth.username.isEmpty {
                let credentials = "\(auth.username):\(auth.password)"
                if let credentialsData = credentials.data(using: .utf8) {
                    let base64Credentials = credentialsData.base64EncodedString()
                    request.setValue("Basic \(base64Credentials)", forHTTPHeaderField: "Authorization")
                }
            }
            
        case .apiKey:
            if !auth.apiKey.isEmpty && !auth.apiValue.isEmpty {
                switch auth.apiKeyLocation {
                case .header:
                    request.setValue(auth.apiValue, forHTTPHeaderField: auth.apiKey)
                case .query:
                    if let url = request.url,
                       var components = URLComponents(url: url, resolvingAgainstBaseURL: false) {
                        var queryItems = components.queryItems ?? []
                        queryItems.append(URLQueryItem(name: auth.apiKey, value: auth.apiValue))
                        components.queryItems = queryItems
                        request.url = components.url
                    }
                }
            }
        }
    }
    
    private func mapURLError(_ error: URLError) -> NetworkError {
        switch error.code {
        case .timedOut:
            return .timeout
        case .cannotConnectToHost, .networkConnectionLost, .notConnectedToInternet:
            return .connectionFailed
        case .serverCertificateUntrusted, .serverCertificateHasUnknownRoot:
            return .sslError
        default:
            return .unknown(error)
        }
    }
}
