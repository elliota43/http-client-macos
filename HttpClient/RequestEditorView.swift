import SwiftUI

struct RequestEditorView: View {
    @ObservedObject var viewModel: RequestViewModel
    
    var body: some View {
        VStack(spacing: 0) {
            // Tab Bar
            HStack(spacing: 0) {
                ForEach(RequestViewModel.RequestTab.allCases, id: \.self) { tab in
                    Button(action: { viewModel.selectedTab = tab }) {
                        Text(tab.rawValue)
                            .font(.system(size: 13, weight: viewModel.selectedTab == tab ? .semibold : .regular))
                            .foregroundColor(viewModel.selectedTab == tab ? .primary : .secondary)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 10)
                            .background(
                                viewModel.selectedTab == tab ?
                                Color(nsColor: .controlBackgroundColor) :
                                Color.clear
                            )
                            .cornerRadius(6, corners: [.topLeft, .topRight])
                    }
                    .buttonStyle(.plain)
                }
                Spacer()
            }
            .padding(.horizontal, 8)
            .padding(.top, 8)
            .background(Color(nsColor: .textBackgroundColor).opacity(0.5))
            
            // Tab Content
            Group {
                switch viewModel.selectedTab {
                case .params:
                    QueryParamsView(viewModel: viewModel)
                case .auth:
                    AuthView(viewModel: viewModel)
                case .headers:
                    HeadersView(viewModel: viewModel)
                case .body:
                    BodyView(viewModel: viewModel)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color(nsColor: .textBackgroundColor))
        }
    }
}

// MARK: - Query Params View
struct QueryParamsView: View {
    @ObservedObject var viewModel: RequestViewModel
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text("Query Parameters")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                Spacer()
                Button(action: { viewModel.addQueryParam() }) {
                    Label("Add", systemImage: "plus.circle.fill")
                        .font(.caption)
                }
            }
            .padding()
            
            Divider()
            
            // Params List
            if viewModel.currentRequest.queryParams.isEmpty {
                EmptyStateView(
                    icon: "questionmark.circle",
                    message: "No query parameters",
                    action: ("Add Parameter", { viewModel.addQueryParam() })
                )
            } else {
                ScrollView {
                    VStack(spacing: 8) {
                        ForEach($viewModel.currentRequest.queryParams) { $param in
                            QueryParamRow(param: $param) {
                                viewModel.deleteQueryParam(param)
                            }
                        }
                    }
                    .padding()
                }
            }
        }
    }
}

struct QueryParamRow: View {
    @Binding var param: QueryParam
    let onDelete: () -> Void
    
    var body: some View {
        HStack(spacing: 8) {
            Toggle("", isOn: $param.enabled)
                .toggleStyle(.checkbox)
                .labelsHidden()
            
            TextField("Key", text: $param.key)
                .textFieldStyle(.roundedBorder)
            
            TextField("Value", text: $param.value)
                .textFieldStyle(.roundedBorder)
            
            Button(action: onDelete) {
                Image(systemName: "trash")
                    .foregroundColor(.red)
            }
            .buttonStyle(.plain)
        }
    }
}

// MARK: - Auth View
struct AuthView: View {
    @ObservedObject var viewModel: RequestViewModel
    
    var body: some View {
        VStack(spacing: 0) {
            // Auth Type Picker
            HStack {
                Text("Type")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .frame(width: 100, alignment: .leading)
                
                Picker("", selection: $viewModel.currentRequest.auth.type) {
                    ForEach(AuthType.allCases) { type in
                        Text(type.rawValue).tag(type)
                    }
                }
                .labelsHidden()
                
                Spacer()
            }
            .padding()
            
            Divider()
            
            // Auth Fields
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    switch viewModel.currentRequest.auth.type {
                    case .none:
                        EmptyStateView(
                            icon: "lock.open",
                            message: "No authentication required"
                        )
                        
                    case .bearer:
                        AuthField(
                            label: "Token",
                            text: $viewModel.currentRequest.auth.token,
                            isSecure: true,
                            placeholder: "Enter bearer token"
                        )
                        
                    case .basic:
                        AuthField(
                            label: "Username",
                            text: $viewModel.currentRequest.auth.username,
                            placeholder: "Enter username"
                        )
                        AuthField(
                            label: "Password",
                            text: $viewModel.currentRequest.auth.password,
                            isSecure: true,
                            placeholder: "Enter password"
                        )
                        
                    case .apiKey:
                        Picker("Add to", selection: $viewModel.currentRequest.auth.apiKeyLocation) {
                            ForEach(Authentication.APIKeyLocation.allCases, id: \.self) { location in
                                Text(location.rawValue).tag(location)
                            }
                        }
                        .pickerStyle(.segmented)
                        
                        AuthField(
                            label: "Key",
                            text: $viewModel.currentRequest.auth.apiKey,
                            placeholder: "e.g., X-API-Key"
                        )
                        AuthField(
                            label: "Value",
                            text: $viewModel.currentRequest.auth.apiValue,
                            isSecure: true,
                            placeholder: "Enter API key value"
                        )
                    }
                }
                .padding()
            }
        }
    }
}

struct AuthField: View {
    let label: String
    @Binding var text: String
    var isSecure: Bool = false
    var placeholder: String = ""
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            if isSecure {
                SecureField(placeholder, text: $text)
                    .textFieldStyle(.roundedBorder)
            } else {
                TextField(placeholder, text: $text)
                    .textFieldStyle(.roundedBorder)
            }
        }
    }
}

// MARK: - Headers View
struct HeadersView: View {
    @ObservedObject var viewModel: RequestViewModel
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text("Request Headers")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                Spacer()
                Button(action: { viewModel.addHeader() }) {
                    Label("Add", systemImage: "plus.circle.fill")
                        .font(.caption)
                }
            }
            .padding()
            
            Divider()
            
            // Headers List
            if viewModel.currentRequest.headers.isEmpty {
                EmptyStateView(
                    icon: "doc.text",
                    message: "No headers",
                    action: ("Add Header", { viewModel.addHeader() })
                )
            } else {
                ScrollView {
                    VStack(spacing: 8) {
                        ForEach($viewModel.currentRequest.headers) { $header in
                            HeaderRow(header: $header) {
                                viewModel.deleteHeader(header)
                            }
                        }
                    }
                    .padding()
                }
            }
        }
    }
}

struct HeaderRow: View {
    @Binding var header: Header
    let onDelete: () -> Void
    
    var body: some View {
        HStack(spacing: 8) {
            Toggle("", isOn: $header.enabled)
                .toggleStyle(.checkbox)
                .labelsHidden()
            
            TextField("Key", text: $header.key)
                .textFieldStyle(.roundedBorder)
            
            TextField("Value", text: $header.value)
                .textFieldStyle(.roundedBorder)
            
            Button(action: onDelete) {
                Image(systemName: "trash")
                    .foregroundColor(.red)
            }
            .buttonStyle(.plain)
        }
    }
}

// MARK: - Body View
struct BodyView: View {
    @ObservedObject var viewModel: RequestViewModel
    
    var body: some View {
        VStack(spacing: 0) {
            // Toolbar
            HStack {
                Text("Request Body")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                Spacer()
                
                Button(action: { viewModel.formatJSON() }) {
                    Label("Format JSON", systemImage: "text.alignleft")
                        .font(.caption)
                }
                .help("Format JSON (⌘⇧F)")
            }
            .padding()
            
            Divider()
            
            // Body Editor
            ZStack(alignment: .topLeading) {
                TextEditor(text: $viewModel.currentRequest.body)
                    .font(.system(.body, design: .monospaced))
                    .padding(8)
                    .background(Color(nsColor: .textBackgroundColor))
                
                if viewModel.currentRequest.body.isEmpty {
                    Text("Enter request body (JSON, XML, plain text, etc.)")
                        .foregroundColor(.secondary)
                        .padding()
                        .padding(.top, 8)
                        .allowsHitTesting(false)
                }
            }
        }
    }
}

// MARK: - Empty State View
struct EmptyStateView: View {
    let icon: String
    let message: String
    var action: (String, () -> Void)? = nil
    
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 48))
                .foregroundColor(.gray.opacity(0.5))
            
            Text(message)
                .foregroundColor(.secondary)
            
            if let action = action {
                Button(action: action.1) {
                    Label(action.0, systemImage: "plus.circle.fill")
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Corner Radius Extension
struct RectCorner: OptionSet {
    let rawValue: Int
    
    static let topLeft = RectCorner(rawValue: 1 << 0)
    static let topRight = RectCorner(rawValue: 1 << 1)
    static let bottomLeft = RectCorner(rawValue: 1 << 2)
    static let bottomRight = RectCorner(rawValue: 1 << 3)
    static let allCorners: RectCorner = [.topLeft, .topRight, .bottomLeft, .bottomRight]
}

extension View {
    func cornerRadius(_ radius: CGFloat, corners: RectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
}

struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: RectCorner = .allCorners
    
    func path(in rect: CGRect) -> Path {
        var path = Path()
        
        let topLeft = rect.origin
        let topRight = CGPoint(x: rect.maxX, y: rect.minY)
        let bottomRight = CGPoint(x: rect.maxX, y: rect.maxY)
        let bottomLeft = CGPoint(x: rect.minX, y: rect.maxY)
        
        if corners.contains(.topLeft) {
            path.move(to: CGPoint(x: topLeft.x + radius, y: topLeft.y))
        } else {
            path.move(to: topLeft)
        }
        
        if corners.contains(.topRight) {
            path.addLine(to: CGPoint(x: topRight.x - radius, y: topRight.y))
            path.addArc(center: CGPoint(x: topRight.x - radius, y: topRight.y + radius),
                       radius: radius,
                       startAngle: Angle(degrees: -90),
                       endAngle: Angle(degrees: 0),
                       clockwise: false)
        } else {
            path.addLine(to: topRight)
        }
        
        if corners.contains(.bottomRight) {
            path.addLine(to: CGPoint(x: bottomRight.x, y: bottomRight.y - radius))
            path.addArc(center: CGPoint(x: bottomRight.x - radius, y: bottomRight.y - radius),
                       radius: radius,
                       startAngle: Angle(degrees: 0),
                       endAngle: Angle(degrees: 90),
                       clockwise: false)
        } else {
            path.addLine(to: bottomRight)
        }
        
        if corners.contains(.bottomLeft) {
            path.addLine(to: CGPoint(x: bottomLeft.x + radius, y: bottomLeft.y))
            path.addArc(center: CGPoint(x: bottomLeft.x + radius, y: bottomLeft.y - radius),
                       radius: radius,
                       startAngle: Angle(degrees: 90),
                       endAngle: Angle(degrees: 180),
                       clockwise: false)
        } else {
            path.addLine(to: bottomLeft)
        }
        
        if corners.contains(.topLeft) {
            path.addLine(to: CGPoint(x: topLeft.x, y: topLeft.y + radius))
            path.addArc(center: CGPoint(x: topLeft.x + radius, y: topLeft.y + radius),
                       radius: radius,
                       startAngle: Angle(degrees: 180),
                       endAngle: Angle(degrees: 270),
                       clockwise: false)
        } else {
            path.closeSubpath()
        }
        
        return path
    }
}
