import Foundation
import Combine

@MainActor
class PersistenceService: ObservableObject {
    static let shared = PersistenceService()
    
    @Published var history: [HistoryEntry] = []
    @Published var collections: [RequestCollection] = []
    @Published var savedRequests: [HTTPRequest] = []
    @Published var environments: [RequestEnvironment] = []
    
    private let historyKey = "com.httpclient.history"
    private let collectionsKey = "com.httpclient.collections"
    private let requestsKey = "com.httpclient.requests"
    private let environmentsKey = "com.httpclient.environments"
    
    private let maxHistoryItems = 100
    
    private init() {
        loadAll()
    }
    
    // MARK: - Load
    func loadAll() {
        loadHistory()
        loadCollections()
        loadRequests()
        loadEnvironments()
    }
    
    private func loadHistory() {
        if let data = UserDefaults.standard.data(forKey: historyKey),
           let decoded = try? JSONDecoder().decode([HistoryEntry].self, from: data) {
            history = decoded
        }
    }
    
    private func loadCollections() {
        if let data = UserDefaults.standard.data(forKey: collectionsKey),
           let decoded = try? JSONDecoder().decode([RequestCollection].self, from: data) {
            collections = decoded
        } else {
            // Create default collection
            collections = [RequestCollection(name: "My Requests", color: "blue")]
            saveCollections()
        }
    }
    
    private func loadRequests() {
        if let data = UserDefaults.standard.data(forKey: requestsKey),
           let decoded = try? JSONDecoder().decode([HTTPRequest].self, from: data) {
            savedRequests = decoded
        }
    }
    
    private func loadEnvironments() {
        if let data = UserDefaults.standard.data(forKey: environmentsKey),
           let decoded = try? JSONDecoder().decode([RequestEnvironment].self, from: data) {
            environments = decoded
        }
    }
    
    // MARK: - Save
    func saveHistory() {
        if let encoded = try? JSONEncoder().encode(history) {
            UserDefaults.standard.set(encoded, forKey: historyKey)
        }
    }
    
    func saveCollections() {
        if let encoded = try? JSONEncoder().encode(collections) {
            UserDefaults.standard.set(encoded, forKey: collectionsKey)
        }
    }
    
    func saveRequests() {
        if let encoded = try? JSONEncoder().encode(savedRequests) {
            UserDefaults.standard.set(encoded, forKey: requestsKey)
        }
    }
    
    func saveEnvironments() {
        if let encoded = try? JSONEncoder().encode(environments) {
            UserDefaults.standard.set(encoded, forKey: environmentsKey)
        }
    }
    
    // MARK: - History
    func addToHistory(request: HTTPRequest, response: HTTPResponse?) {
        let entry = HistoryEntry(request: request, response: response)
        history.insert(entry, at: 0)
        
        // Limit history size
        if history.count > maxHistoryItems {
            history = Array(history.prefix(maxHistoryItems))
        }
        
        saveHistory()
    }
    
    func clearHistory() {
        history.removeAll()
        saveHistory()
    }
    
    func deleteHistoryEntry(_ entry: HistoryEntry) {
        history.removeAll { $0.id == entry.id }
        saveHistory()
    }
    
    // MARK: - Collections
    func addCollection(_ collection: RequestCollection) {
        collections.append(collection)
        saveCollections()
    }
    
    func updateCollection(_ collection: RequestCollection) {
        if let index = collections.firstIndex(where: { $0.id == collection.id }) {
            collections[index] = collection
            saveCollections()
        }
    }
    
    func deleteCollection(_ collection: RequestCollection) {
        collections.removeAll { $0.id == collection.id }
        // Also remove requests from this collection
        savedRequests.removeAll { $0.collectionId == collection.id }
        saveCollections()
        saveRequests()
    }
    
    // MARK: - Requests
    func saveRequest(_ request: HTTPRequest) {
        if let index = savedRequests.firstIndex(where: { $0.id == request.id }) {
            savedRequests[index] = request
        } else {
            savedRequests.append(request)
        }
        saveRequests()
    }
    
    func deleteRequest(_ request: HTTPRequest) {
        savedRequests.removeAll { $0.id == request.id }
        saveRequests()
    }
    
    func requestsForCollection(_ collectionId: UUID) -> [HTTPRequest] {
        savedRequests.filter { $0.collectionId == collectionId }
    }
    
    // MARK: - Environments
    func saveEnvironment(_ environment: RequestEnvironment) {
        if let index = environments.firstIndex(where: { $0.id == environment.id }) {
            environments[index] = environment
        } else {
            environments.append(environment)
        }
        saveEnvironments()
    }
    
    func deleteEnvironment(_ environment: RequestEnvironment) {
        environments.removeAll { $0.id == environment.id }
        saveEnvironments()
    }
    
    func activateEnvironment(_ environment: RequestEnvironment) {
        // Deactivate all others
        for index in environments.indices {
            environments[index].isActive = (environments[index].id == environment.id)
        }
        saveEnvironments()
    }
    
    func activeEnvironment() -> RequestEnvironment? {
        environments.first { $0.isActive }
    }
    
    // MARK: - Variable Substitution
    func substituteVariables(in text: String) -> String {
        guard let env = activeEnvironment() else { return text }
        
        var result = text
        for variable in env.variables where variable.enabled {
            let placeholder = "{{\(variable.key)}}"
            result = result.replacingOccurrences(of: placeholder, with: variable.value)
        }
        return result
    }
}
