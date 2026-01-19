import SwiftUI

struct ResponseView: View {
    @ObservedObject var viewModel: RequestViewModel
    
    var body: some View {
        VStack(spacing: 0) {
            // Response Header
            responseHeader
            
            Divider()
            
            // Response Content
            if let error = viewModel.errorMessage {
                errorView(error)
            } else if let response = viewModel.currentResponse {
                responseContent(response)
            } else {
                emptyResponseView
            }
        }
        .background(Color(nsColor: .textBackgroundColor))
    }
    
    // MARK: - Header
    private var responseHeader: some View {
        HStack(spacing: 12) {
            Text("Response")
                .font(.headline)
            
            Spacer()
            
            // Response Info
            if let response = viewModel.currentResponse {
                // Status Code
                HStack(spacing: 4) {
                    Text("Status:")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("\(response.statusCode)")
                        .font(.caption.bold())
                        .foregroundColor(statusColor(response.statusCode))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(statusColor(response.statusCode).opacity(0.2))
                        .cornerRadius(4)
                }
                
                // Response Time
                HStack(spacing: 4) {
                    Image(systemName: "clock")
                        .font(.caption)
                    Text("\(String(format: "%.2f", response.responseTime))s")
                        .font(.caption)
                }
                .foregroundColor(.secondary)
                
                // Response Size
                HStack(spacing: 4) {
                    Image(systemName: "arrow.down.circle")
                        .font(.caption)
                    Text(formatBytes(response.responseSize))
                        .font(.caption)
                }
                .foregroundColor(.secondary)
                
                Divider()
                    .frame(height: 20)
                
                // Copy Button
                Button(action: { viewModel.copyResponse() }) {
                    Label("Copy", systemImage: "doc.on.doc")
                        .font(.caption)
                }
                .help("Copy response")
            }
        }
        .padding()
        .background(Color(nsColor: .controlBackgroundColor).opacity(0.5))
    }
    
    // MARK: - Response Content
    private func responseContent(_ response: HTTPResponse) -> some View {
        VStack(spacing: 0) {
            // Tab Bar
            HStack(spacing: 0) {
                ForEach(RequestViewModel.ResponseTab.allCases, id: \.self) { tab in
                    Button(action: { viewModel.responseTab = tab }) {
                        Text(tab.rawValue)
                            .font(.system(size: 13, weight: viewModel.responseTab == tab ? .semibold : .regular))
                            .foregroundColor(viewModel.responseTab == tab ? .primary : .secondary)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                    }
                    .buttonStyle(.plain)
                    .background(
                        viewModel.responseTab == tab ?
                        Color(nsColor: .controlBackgroundColor).opacity(0.3) :
                        Color.clear
                    )
                }
                Spacer()
            }
            .padding(.horizontal, 8)
            .padding(.top, 4)
            
            Divider()
            
            // Tab Content
            Group {
                switch viewModel.responseTab {
                case .body:
                    bodyTab(response)
                case .headers:
                    headersTab(response)
                case .raw:
                    rawTab(response)
                }
            }
        }
    }
    
    // MARK: - Body Tab
    private func bodyTab(_ response: HTTPResponse) -> some View {
        ScrollView([.horizontal, .vertical]) {
            if let prettyJSON = response.prettyJSON {
                SyntaxHighlightedText(text: prettyJSON)
                    .padding()
            } else {
                Text(response.bodyString)
                    .font(.system(.body, design: .monospaced))
                    .textSelection(.enabled)
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }
    
    // MARK: - Headers Tab
    private func headersTab(_ response: HTTPResponse) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 8) {
                ForEach(Array(response.headers.sorted(by: { $0.key < $1.key })), id: \.key) { key, value in
                    HStack(alignment: .top, spacing: 12) {
                        Text(key)
                            .font(.system(.body, design: .monospaced).bold())
                            .foregroundColor(.secondary)
                            .frame(width: 200, alignment: .leading)
                        
                        Text(value)
                            .font(.system(.body, design: .monospaced))
                            .textSelection(.enabled)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .padding(.vertical, 4)
                    
                    if key != response.headers.sorted(by: { $0.key < $1.key }).last?.key {
                        Divider()
                    }
                }
            }
            .padding()
        }
    }
    
    // MARK: - Raw Tab
    private func rawTab(_ response: HTTPResponse) -> some View {
        ScrollView([.horizontal, .vertical]) {
            Text(response.bodyString)
                .font(.system(.body, design: .monospaced))
                .textSelection(.enabled)
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
    
    // MARK: - Error View
    private func errorView(_ error: String) -> some View {
        VStack(spacing: 20) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 64))
                .foregroundColor(.red.opacity(0.7))
            
            VStack(spacing: 8) {
                Text("Request Failed")
                    .font(.title2.bold())
                
                Text(error)
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
            
            Button(action: { Task { await viewModel.sendRequest() } }) {
                Label("Retry", systemImage: "arrow.clockwise")
                    .padding(.horizontal, 20)
                    .padding(.vertical, 8)
            }
            .buttonStyle(.borderedProminent)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }
    
    // MARK: - Empty Response View
    private var emptyResponseView: some View {
        VStack(spacing: 20) {
            Image(systemName: "arrow.down.doc")
                .font(.system(size: 64))
                .foregroundColor(.gray.opacity(0.3))
            
            Text("No response yet")
                .font(.title3)
                .foregroundColor(.secondary)
            
            Text("Send a request to see the response")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // MARK: - Helpers
    private func statusColor(_ code: Int) -> Color {
        switch code {
        case 200..<300: return .green
        case 300..<400: return .blue
        case 400..<500: return .orange
        case 500..<600: return .red
        default: return .gray
        }
    }
    
    private func formatBytes(_ bytes: Int64) -> String {
        let formatter = ByteCountFormatter()
        formatter.countStyle = .file
        return formatter.string(fromByteCount: bytes)
    }
}

// MARK: - Syntax Highlighted Text
struct SyntaxHighlightedText: View {
    let text: String
    
    var body: some View {
        Text(attributedString)
            .textSelection(.enabled)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    private var attributedString: AttributedString {
        var attributed = AttributedString(text)
        
        // Apply monospaced font
        attributed.font = .system(.body, design: .monospaced)
        
        // Highlight JSON syntax
        highlightJSON(&attributed)
        
        return attributed
    }
    
    private func highlightJSON(_ attributed: inout AttributedString) {
        let string = String(attributed.characters)
        
        // Keys (strings before colon)
        let keyPattern = "\"([^\"]+)\"\\s*:"
        highlightPattern(keyPattern, in: string, attributed: &attributed, color: .blue)
        
        // String values
        let stringPattern = ":\\s*\"([^\"]*)\""
        highlightPattern(stringPattern, in: string, attributed: &attributed, color: .green)
        
        // Numbers
        let numberPattern = ":\\s*(-?\\d+\\.?\\d*)"
        highlightPattern(numberPattern, in: string, attributed: &attributed, color: .purple)
        
        // Booleans and null
        let boolPattern = ":\\s*(true|false|null)"
        highlightPattern(boolPattern, in: string, attributed: &attributed, color: .orange)
        
        // Brackets and braces
        let bracketPattern = "[\\[\\]{}]"
        highlightPattern(bracketPattern, in: string, attributed: &attributed, color: .secondary)
    }
    
    private func highlightPattern(_ pattern: String, in string: String, attributed: inout AttributedString, color: Color) {
        guard let regex = try? NSRegularExpression(pattern: pattern, options: []) else { return }
        
        let matches = regex.matches(in: string, options: [], range: NSRange(string.startIndex..., in: string))
        
        for match in matches {
            if let range = Range(match.range, in: string) {
                let attributedRange = Range<AttributedString.Index>(range, in: attributed)
                if let attributedRange = attributedRange {
                    attributed[attributedRange].foregroundColor = color
                }
            }
        }
    }
}
