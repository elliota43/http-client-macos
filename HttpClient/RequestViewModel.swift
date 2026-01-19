import Foundation
import SwiftUI
import Combine

@MainActor
class RequestViewModel: ObservableObject {
    @Published var currentRequest = HTTPRequest(
        url: "https://jsonplaceholder.typicode.com/todos/1"
    )
    @Published var currentResponse: HTTPResponse?
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var selectedTab: RequestTab = .params
    @Published var responseTab: ResponseTab = .body
    @Published var showingSaveDialog = false
    @Published var showingEnvironmentSheet = false
    @Published var showToast = false
    @Published var toastMessage = ""
    
    private let networkService = NetworkService.shared
    private let persistence = PersistenceService.shared
    
    enum RequestTab: String, CaseIterable {
        case params = "Params"
        case auth = "Auth"
        case headers = "Headers"
        case body = "Body"
    }
    
    enum ResponseTab: String, CaseIterable {
        case body = "Body"
        case headers = "Headers"
        case raw = "Raw"
    }
    
    func sendRequest() async {
        isLoading = true
        errorMessage = nil
        currentResponse = nil
        
        // Substitute environment variables
        var request = currentRequest
        request.url = persistence.substituteVariables(in: request.url)
        
        do {
            let response = try await networkService.sendRequest(request, timeout: 30.0)
            currentResponse = response
            
            // Add to history
            persistence.addToHistory(request: request, response: response)
            
            // Show success toast
            showToastMessage("Request completed in \(String(format: "%.2f", response.responseTime))s")
            
        } catch let error as NetworkError {
            errorMessage = error.errorDescription
            if let suggestion = error.recoverySuggestion {
                errorMessage = (errorMessage ?? "") + "\n\n" + suggestion
            }
            
            // Add to history even on error
            persistence.addToHistory(request: request, response: nil)
            
        } catch {
            errorMessage = "Unknown error: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
    
    func loadRequest(_ request: HTTPRequest) {
        currentRequest = request
        currentResponse = nil
        errorMessage = nil
    }
    
    func saveCurrentRequest() {
        persistence.saveRequest(currentRequest)
        showToastMessage("Request saved successfully")
    }
    
    func duplicateRequest() {
        var newRequest = currentRequest
        newRequest.id = UUID()
        newRequest.name = currentRequest.name + " (Copy)"
        currentRequest = newRequest
    }
    
    func addQueryParam() {
        currentRequest.queryParams.append(QueryParam(key: "", value: ""))
    }
    
    func deleteQueryParam(_ param: QueryParam) {
        currentRequest.queryParams.removeAll { $0.id == param.id }
    }
    
    func addHeader() {
        currentRequest.headers.append(Header(key: "", value: ""))
    }
    
    func deleteHeader(_ header: Header) {
        currentRequest.headers.removeAll { $0.id == header.id }
    }
    
    func copyResponse() {
        guard let response = currentResponse else { return }
        let text = response.prettyJSON ?? response.bodyString
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(text, forType: .string)
        showToastMessage("Response copied to clipboard")
    }
    
    func formatJSON() {
        // Try to format the body as JSON
        guard let data = currentRequest.body.data(using: .utf8),
              let jsonObject = try? JSONSerialization.jsonObject(with: data),
              let prettyData = try? JSONSerialization.data(withJSONObject: jsonObject, options: .prettyPrinted),
              let prettyString = String(data: prettyData, encoding: .utf8) else {
            showToastMessage("Invalid JSON format")
            return
        }
        currentRequest.body = prettyString
        showToastMessage("JSON formatted")
    }
    
    private func showToastMessage(_ message: String) {
        toastMessage = message
        showToast = true
        
        Task {
            try? await Task.sleep(nanoseconds: 2_000_000_000) // 2 seconds
            showToast = false
        }
    }
}
