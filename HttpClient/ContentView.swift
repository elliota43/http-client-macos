import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = RequestViewModel()
    @StateObject private var persistence = PersistenceService.shared
    
    var body: some View {
        NavigationSplitView(
            columnVisibility: .constant(.all),
            sidebar: {
                SidebarView(viewModel: viewModel)
            },
            detail: {
                mainContent
            }
        )
        .navigationSplitViewStyle(.balanced)
        .frame(minWidth: 900, idealWidth: 1200, minHeight: 650, idealHeight: 800)
        .overlay(alignment: .bottom) {
            if viewModel.showToast {
                ToastView(message: viewModel.toastMessage)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .animation(.spring(response: 0.3), value: viewModel.showToast)
            }
        }
    }
    
    // MARK: - Main Content
    private var mainContent: some View {
        VStack(spacing: 0) {
            // Top Bar (Request Name & Actions)
            topBar
            
            Divider()
            
            // URL Bar
            urlBar
            
            Divider()
            
            // Request/Response Split
            VSplitView {
                // Request Editor
                RequestEditorView(viewModel: viewModel)
                    .frame(minHeight: 150, idealHeight: 300, maxHeight: .infinity)
                
                // Response Viewer
                ResponseView(viewModel: viewModel)
                    .frame(minHeight: 150, idealHeight: 400, maxHeight: .infinity)
            }
        }
        .background(Color(nsColor: .windowBackgroundColor))
    }
    
    // MARK: - Top Bar
    private var topBar: some View {
        HStack {
            // Request Name
            TextField("Request Name", text: $viewModel.currentRequest.name)
                .font(.headline)
                .textFieldStyle(.plain)
                .frame(maxWidth: 400)
            
            Spacer()
            
            // Environment Selector
            Menu {
                Button("Manage Environments...") {
                    viewModel.showingEnvironmentSheet = true
                }
                
                Divider()
                
                if persistence.environments.isEmpty {
                    Text("No environments")
                        .foregroundColor(.secondary)
                } else {
                    ForEach(persistence.environments) { env in
                        Button(action: {
                            persistence.activateEnvironment(env)
                        }) {
                            HStack {
                                Text(env.name)
                                if env.isActive {
                                    Image(systemName: "checkmark")
                                }
                            }
                        }
                    }
                }
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: "globe")
                    if let activeEnv = persistence.activeEnvironment() {
                        Text(activeEnv.name)
                    } else {
                        Text("No Environment")
                    }
                    Image(systemName: "chevron.down")
                        .font(.caption)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(Color.accentColor.opacity(0.1))
                .cornerRadius(8)
            }
            .buttonStyle(.plain)
            
            // Actions Menu
            Menu {
                Button(action: { viewModel.saveCurrentRequest() }) {
                    Label("Save Request", systemImage: "square.and.arrow.down")
                }
                .keyboardShortcut("s", modifiers: .command)
                
                Button(action: { viewModel.duplicateRequest() }) {
                    Label("Duplicate Request", systemImage: "doc.on.doc")
                }
                .keyboardShortcut("d", modifiers: .command)
                
                Divider()
                
                Button(action: { viewModel.formatJSON() }) {
                    Label("Format JSON Body", systemImage: "text.alignleft")
                }
                .keyboardShortcut("f", modifiers: [.command, .shift])
                
                if viewModel.currentResponse != nil {
                    Button(action: { viewModel.copyResponse() }) {
                        Label("Copy Response", systemImage: "doc.on.doc")
                    }
                    .keyboardShortcut("c", modifiers: [.command, .shift])
                }
            } label: {
                Image(systemName: "ellipsis.circle")
                    .font(.title3)
                    .foregroundColor(.secondary)
            }
            .buttonStyle(.plain)
            .help("More Options")
        }
        .padding()
        .background(Color(nsColor: .controlBackgroundColor).opacity(0.3))
        .sheet(isPresented: $viewModel.showingEnvironmentSheet) {
            EnvironmentSheet()
        }
    }
    
    // MARK: - URL Bar
    private var urlBar: some View {
        HStack(spacing: 12) {
            // HTTP Method Picker
            Menu {
                ForEach(HTTPMethod.allCases) { method in
                    Button(action: { viewModel.currentRequest.method = method }) {
                        HStack {
                            Text(method.rawValue)
                            if viewModel.currentRequest.method == method {
                                Image(systemName: "checkmark")
                            }
                        }
                    }
                }
            } label: {
                HStack(spacing: 8) {
                    Text(viewModel.currentRequest.method.rawValue)
                        .font(.system(.body, design: .monospaced).bold())
                        .foregroundColor(.white)
                    Image(systemName: "chevron.down")
                        .font(.caption)
                        .foregroundColor(.white)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(methodColor)
                .cornerRadius(8)
            }
            .buttonStyle(.plain)
            .help("HTTP Method")
            
            // URL TextField
            ZStack(alignment: .leading) {
                if viewModel.currentRequest.url.isEmpty {
                    Text("Enter request URL")
                        .foregroundColor(.secondary)
                        .padding(.leading, 12)
                        .allowsHitTesting(false)
                }
                
                TextField("", text: $viewModel.currentRequest.url)
                    .textFieldStyle(.plain)
                    .font(.system(.body, design: .monospaced))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 10)
                    .onSubmit {
                        Task { await viewModel.sendRequest() }
                    }
            }
            .background(Color(nsColor: .textBackgroundColor))
            .cornerRadius(8)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.accentColor.opacity(0.3), lineWidth: 1)
            )
            
            // Send Button
            Button(action: {
                Task { await viewModel.sendRequest() }
            }) {
                HStack(spacing: 8) {
                    if viewModel.isLoading {
                        ProgressView()
                            .controlSize(.small)
                            .tint(.white)
                    } else {
                        Image(systemName: "paperplane.fill")
                    }
                    Text(viewModel.isLoading ? "Sending..." : "Send")
                        .fontWeight(.semibold)
                }
                .foregroundColor(.white)
                .padding(.horizontal, 24)
                .padding(.vertical, 10)
                .background(
                    LinearGradient(
                        colors: [Color.accentColor, Color.accentColor.opacity(0.8)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .cornerRadius(8)
                .shadow(color: Color.accentColor.opacity(0.3), radius: 8, x: 0, y: 4)
            }
            .buttonStyle(.plain)
            .keyboardShortcut(.return, modifiers: .command)
            .disabled(viewModel.isLoading || viewModel.currentRequest.url.isEmpty)
            .help("Send Request (⌘↩)")
        }
        .padding()
        .background(
            LinearGradient(
                colors: [
                    Color(nsColor: .controlBackgroundColor),
                    Color(nsColor: .controlBackgroundColor).opacity(0.8)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        )
    }
    
    // MARK: - Helpers
    private var methodColor: Color {
        switch viewModel.currentRequest.method {
        case .GET: return .blue
        case .POST: return .green
        case .PUT: return .orange
        case .DELETE: return .red
        case .PATCH: return .purple
        case .HEAD: return .gray
        case .OPTIONS: return .cyan
        }
    }
}

// MARK: - Toast View
struct ToastView: View {
    let message: String
    
    var body: some View {
        Text(message)
            .font(.callout)
            .foregroundColor(.white)
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .background(
                Capsule()
                    .fill(Color.primary.opacity(0.9))
                    .shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: 5)
            )
            .padding(.bottom, 20)
    }
}

// MARK: - Environment Sheet
struct EnvironmentSheet: View {
    @SwiftUI.Environment(\.dismiss) private var dismiss
    @ObservedObject var persistence = PersistenceService.shared
    @State private var selectedEnvironment: RequestEnvironment?
    @State private var showingNewEnvironment = false
    @State private var newEnvironmentName = ""
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text("Manage Environments")
                    .font(.title2.bold())
                Spacer()
                Button(action: { dismiss() }) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title3)
                        .foregroundColor(.secondary)
                }
                .buttonStyle(.plain)
            }
            .padding()
            
            Divider()
            
            HSplitView {
                // Environments List
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Environments")
                            .font(.headline)
                        Spacer()
                        Button(action: { showingNewEnvironment = true }) {
                            Image(systemName: "plus.circle.fill")
                        }
                        .buttonStyle(.plain)
                    }
                    .padding()
                    
                    List(selection: $selectedEnvironment) {
                        ForEach(persistence.environments) { env in
                            HStack {
                                Text(env.name)
                                Spacer()
                                if env.isActive {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(.green)
                                }
                            }
                            .tag(env)
                        }
                    }
                }
                .frame(minWidth: 200, maxWidth: 300)
                
                // Variables Editor
                if let environment = selectedEnvironment,
                   let index = persistence.environments.firstIndex(where: { $0.id == environment.id }) {
                    EnvironmentVariablesView(environment: $persistence.environments[index])
                } else {
                    VStack(spacing: 16) {
                        Image(systemName: "square.stack.3d.up")
                            .font(.system(size: 48))
                            .foregroundColor(.gray.opacity(0.5))
                        Text("Select an environment")
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
        }
        .frame(width: 700, height: 500)
        .alert("New Environment", isPresented: $showingNewEnvironment) {
            TextField("Environment Name", text: $newEnvironmentName)
            Button("Cancel", role: .cancel) {
                newEnvironmentName = ""
            }
            Button("Create") {
                let env = RequestEnvironment(name: newEnvironmentName.isEmpty ? "New Environment" : newEnvironmentName)
                persistence.saveEnvironment(env)
                selectedEnvironment = env
                newEnvironmentName = ""
            }
        }
    }
}

// MARK: - Environment Variables View
struct EnvironmentVariablesView: View {
    @Binding var environment: RequestEnvironment
    @ObservedObject var persistence = PersistenceService.shared
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Header
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(environment.name)
                        .font(.title3.bold())
                    Text("Define variables to use in requests with {{variableName}}")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                Spacer()
                
                Button(action: {
                    environment.variables.append(EnvironmentVariable(key: "", value: ""))
                    persistence.saveEnvironments()
                }) {
                    Label("Add Variable", systemImage: "plus.circle.fill")
                }
            }
            .padding()
            
            Divider()
            
            // Variables Table
            if environment.variables.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "tray")
                        .font(.system(size: 48))
                        .foregroundColor(.gray.opacity(0.5))
                    Text("No variables yet")
                        .foregroundColor(.secondary)
                    Button(action: {
                        environment.variables.append(EnvironmentVariable(key: "", value: ""))
                        persistence.saveEnvironments()
                    }) {
                        Label("Add Variable", systemImage: "plus.circle.fill")
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    VStack(spacing: 8) {
                        ForEach($environment.variables) { $variable in
                            HStack(spacing: 8) {
                                Toggle("", isOn: $variable.enabled)
                                    .toggleStyle(.checkbox)
                                    .labelsHidden()
                                    .onChange(of: variable.enabled) { _, _ in
                                        persistence.saveEnvironments()
                                    }
                                
                                TextField("Key", text: $variable.key)
                                    .textFieldStyle(.roundedBorder)
                                    .onChange(of: variable.key) { _, _ in
                                        persistence.saveEnvironments()
                                    }
                                
                                TextField("Value", text: $variable.value)
                                    .textFieldStyle(.roundedBorder)
                                    .onChange(of: variable.value) { _, _ in
                                        persistence.saveEnvironments()
                                    }
                                
                                Button(action: {
                                    environment.variables.removeAll { $0.id == variable.id }
                                    persistence.saveEnvironments()
                                }) {
                                    Image(systemName: "trash")
                                        .foregroundColor(.red)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .padding()
                }
            }
        }
    }
}
