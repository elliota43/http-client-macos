import SwiftUI

struct SidebarView: View {
    @ObservedObject var viewModel: RequestViewModel
    @ObservedObject var persistence = PersistenceService.shared
    @State private var selectedSection: SidebarSection = .collections
    @State private var showingNewCollection = false
    @State private var newCollectionName = ""
    
    enum SidebarSection: String, CaseIterable {
        case collections = "Collections"
        case history = "History"
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Section Picker
            Picker("", selection: $selectedSection) {
                ForEach(SidebarSection.allCases, id: \.self) { section in
                    Text(section.rawValue).tag(section)
                }
            }
            .pickerStyle(.segmented)
            .padding()
            
            Divider()
            
            // Content
            Group {
                switch selectedSection {
                case .collections:
                    collectionsView
                case .history:
                    historyView
                }
            }
        }
        .frame(minWidth: 200, idealWidth: 280, maxWidth: 400)
        .background(Color(nsColor: .controlBackgroundColor))
    }
    
    // MARK: - Collections View
    private var collectionsView: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text("Collections")
                    .font(.headline)
                Spacer()
                Button(action: { showingNewCollection = true }) {
                    Image(systemName: "plus.circle.fill")
                        .foregroundColor(.accentColor)
                }
                .buttonStyle(.plain)
                .help("New Collection")
            }
            .padding()
            
            // Collections List
            ScrollView {
                LazyVStack(spacing: 8) {
                    ForEach(persistence.collections) { collection in
                        CollectionRow(
                            collection: collection,
                            viewModel: viewModel
                        )
                    }
                }
                .padding(.horizontal)
            }
        }
        .sheet(isPresented: $showingNewCollection) {
            NewCollectionSheet(
                collectionName: $newCollectionName,
                isPresented: $showingNewCollection
            )
        }
    }
    
    // MARK: - History View
    private var historyView: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text("History")
                    .font(.headline)
                Spacer()
                if !persistence.history.isEmpty {
                    Button(action: { persistence.clearHistory() }) {
                        Image(systemName: "trash")
                            .foregroundColor(.red)
                    }
                    .buttonStyle(.plain)
                    .help("Clear History")
                }
            }
            .padding()
            
            // History List
            if persistence.history.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "clock.arrow.circlepath")
                        .font(.system(size: 48))
                        .foregroundColor(.gray)
                    Text("No history yet")
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    LazyVStack(spacing: 4) {
                        ForEach(persistence.history) { entry in
                            HistoryRow(
                                entry: entry,
                                viewModel: viewModel
                            )
                        }
                    }
                    .padding(.horizontal, 8)
                }
            }
        }
    }
}

// MARK: - Collection Row
struct CollectionRow: View {
    let collection: RequestCollection
    @ObservedObject var viewModel: RequestViewModel
    @ObservedObject var persistence = PersistenceService.shared
    @State private var isExpanded = true
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            // Collection Header
            Button(action: { isExpanded.toggle() }) {
                HStack {
                    Image(systemName: isExpanded ? "folder.fill" : "folder")
                        .foregroundColor(collectionColor)
                    Text(collection.name)
                        .fontWeight(.medium)
                    Spacer()
                    Image(systemName: "chevron.right")
                        .rotationEffect(.degrees(isExpanded ? 90 : 0))
                        .font(.caption)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .padding(.vertical, 6)
            .padding(.horizontal, 8)
            .background(Color(nsColor: .controlBackgroundColor))
            .cornerRadius(6)
            
            // Requests
            if isExpanded {
                let requests = persistence.requestsForCollection(collection.id)
                if requests.isEmpty {
                    Text("No requests")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .padding(.leading, 32)
                        .padding(.vertical, 4)
                } else {
                    ForEach(requests) { request in
                        RequestRow(request: request, viewModel: viewModel)
                            .padding(.leading, 16)
                    }
                }
            }
        }
    }
    
    private var collectionColor: Color {
        switch collection.color {
        case "blue": return .blue
        case "green": return .green
        case "orange": return .orange
        case "red": return .red
        case "purple": return .purple
        default: return .blue
        }
    }
}

// MARK: - Request Row
struct RequestRow: View {
    let request: HTTPRequest
    @ObservedObject var viewModel: RequestViewModel
    
    var body: some View {
        Button(action: { viewModel.loadRequest(request) }) {
            HStack(spacing: 8) {
                // Method Badge
                Text(request.method.rawValue)
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(methodColor)
                    .cornerRadius(4)
                
                // Request Name
                Text(request.name)
                    .font(.caption)
                    .lineLimit(1)
                
                Spacer()
            }
            .padding(.vertical, 4)
            .padding(.horizontal, 8)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .background(viewModel.currentRequest.id == request.id ? Color.accentColor.opacity(0.1) : Color.clear)
        .cornerRadius(4)
    }
    
    private var methodColor: Color {
        switch request.method.color {
        case "blue": return .blue
        case "green": return .green
        case "orange": return .orange
        case "red": return .red
        case "purple": return .purple
        default: return .gray
        }
    }
}

// MARK: - History Row
struct HistoryRow: View {
    let entry: HistoryEntry
    @ObservedObject var viewModel: RequestViewModel
    
    var body: some View {
        Button(action: { viewModel.loadRequest(entry.request) }) {
            HStack(spacing: 8) {
                // Status Indicator
                Circle()
                    .fill(statusColor)
                    .frame(width: 8, height: 8)
                
                // Method Badge
                Text(entry.request.method.rawValue)
                    .font(.system(size: 9, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 5)
                    .padding(.vertical, 2)
                    .background(methodColor)
                    .cornerRadius(3)
                
                // URL
                VStack(alignment: .leading, spacing: 2) {
                    Text(entry.request.name)
                        .font(.caption)
                        .lineLimit(1)
                    Text(entry.request.url)
                        .font(.system(size: 10))
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                }
                
                Spacer()
                
                // Time
                Text(timeAgo)
                    .font(.system(size: 9))
                    .foregroundColor(.secondary)
            }
            .padding(8)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .background(Color(nsColor: .controlBackgroundColor).opacity(0.5))
        .cornerRadius(6)
    }
    
    private var statusColor: Color {
        guard let response = entry.response else { return .gray }
        switch response.statusCode {
        case 200..<300: return .green
        case 300..<400: return .blue
        case 400..<500: return .orange
        case 500..<600: return .red
        default: return .gray
        }
    }
    
    private var methodColor: Color {
        switch entry.request.method.color {
        case "blue": return .blue
        case "green": return .green
        case "orange": return .orange
        case "red": return .red
        case "purple": return .purple
        default: return .gray
        }
    }
    
    private var timeAgo: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: entry.timestamp, relativeTo: Date())
    }
}

// MARK: - New Collection Sheet
struct NewCollectionSheet: View {
    @Binding var collectionName: String
    @Binding var isPresented: Bool
    @ObservedObject var persistence = PersistenceService.shared
    @State private var selectedColor = "blue"
    
    let colors = ["blue", "green", "orange", "red", "purple", "pink"]
    
    var body: some View {
        VStack(spacing: 20) {
            Text("New Collection")
                .font(.headline)
            
            TextField("Collection Name", text: $collectionName)
                .textFieldStyle(.roundedBorder)
            
            HStack(spacing: 12) {
                ForEach(colors, id: \.self) { color in
                    Circle()
                        .fill(getColor(color))
                        .frame(width: 32, height: 32)
                        .overlay(
                            Circle()
                                .stroke(Color.white, lineWidth: selectedColor == color ? 3 : 0)
                        )
                        .onTapGesture {
                            selectedColor = color
                        }
                }
            }
            
            HStack {
                Button("Cancel") {
                    isPresented = false
                    collectionName = ""
                }
                .keyboardShortcut(.cancelAction)
                
                Button("Create") {
                    let collection = RequestCollection(
                        name: collectionName.isEmpty ? "New Collection" : collectionName,
                        color: selectedColor
                    )
                    persistence.addCollection(collection)
                    isPresented = false
                    collectionName = ""
                }
                .keyboardShortcut(.defaultAction)
                .disabled(collectionName.isEmpty)
            }
        }
        .padding()
        .frame(width: 300)
    }
    
    private func getColor(_ name: String) -> Color {
        switch name {
        case "blue": return .blue
        case "green": return .green
        case "orange": return .orange
        case "red": return .red
        case "purple": return .purple
        case "pink": return .pink
        default: return .blue
        }
    }
}
