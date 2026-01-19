# HTTP Client - Professional API Testing Tool

A powerful, Postman-like HTTP client for macOS built with SwiftUI. Test APIs with ease using a modern, intuitive interface.

![macOS](https://img.shields.io/badge/macOS-13.0+-blue)
![Swift](https://img.shields.io/badge/Swift-5.9+-orange)
![SwiftUI](https://img.shields.io/badge/SwiftUI-4.0+-green)

## ✨ Features

### 🚀 Core Functionality
- **Multiple HTTP Methods**: Support for GET, POST, PUT, DELETE, PATCH, HEAD, and OPTIONS
- **Request Builder**: Intuitive interface for building complex HTTP requests
- **Response Viewer**: Beautiful syntax-highlighted response display with multiple view modes
- **Real-time Metrics**: Track response time, status codes, and payload sizes

### 🔐 Authentication
- **Bearer Token**: Add JWT or OAuth tokens
- **Basic Auth**: Username/password authentication
- **API Key**: Header or query parameter API keys
- **No Auth**: For public endpoints

### 📝 Request Configuration
- **Query Parameters**: Add, edit, and toggle query parameters with ease
- **Headers Management**: Full control over request headers
- **Body Editor**: Support for JSON, XML, plain text, and more
- **JSON Formatting**: One-click JSON beautification (⌘⇧F)

### 💾 Organization & History
- **Collections**: Organize requests into color-coded collections
- **Request History**: Automatic tracking of all sent requests
- **Save Requests**: Store frequently used requests for quick access
- **Duplicate Requests**: Clone requests to create variations

### 🌍 Environment Variables
- **Multiple Environments**: Create separate environments (dev, staging, prod)
- **Variable Substitution**: Use `{{variableName}}` syntax in URLs, headers, and body
- **Quick Switching**: Easily switch between environments
- **Enable/Disable Variables**: Toggle variables without deleting them

### 🎨 Modern UI/UX
- **Split View Layout**: Efficient workspace with sidebar, request editor, and response viewer
- **Syntax Highlighting**: Color-coded JSON responses for better readability
- **Dark Mode Support**: Beautiful interface in both light and dark modes
- **Keyboard Shortcuts**: Productivity-focused shortcuts for common actions
- **Toast Notifications**: Non-intrusive feedback for actions
- **Responsive Design**: Smooth animations and transitions

### 🛡️ Robust Error Handling
- **Detailed Error Messages**: Clear explanations of what went wrong
- **Recovery Suggestions**: Helpful hints to resolve issues
- **Network Error Detection**: Specific handling for timeouts, SSL errors, connection failures
- **HTTP Status Codes**: Visual indicators for success, redirect, client error, and server error

## 🎯 Quick Start

### Building the Project
1. Open `HttpClient.xcodeproj` in Xcode
2. Select your target device (macOS)
3. Press `⌘R` to build and run

### Making Your First Request
1. Enter a URL in the address bar (e.g., `https://jsonplaceholder.typicode.com/todos/1`)
2. Select the HTTP method (GET, POST, etc.)
3. Click **Send** or press `⌘↩`
4. View the response in the lower panel

## ⌨️ Keyboard Shortcuts

| Shortcut | Action |
|----------|--------|
| `⌘↩` | Send Request |
| `⌘S` | Save Request |
| `⌘D` | Duplicate Request |
| `⌘⇧F` | Format JSON Body |
| `⌘⇧C` | Copy Response |

## 📚 Usage Examples

### Using Environment Variables
1. Click the environment dropdown in the top bar
2. Select "Manage Environments..."
3. Create a new environment (e.g., "Development")
4. Add variables:
   - Key: `baseUrl`, Value: `https://api.dev.example.com`
   - Key: `apiKey`, Value: `your-dev-api-key`
5. Use in requests: `{{baseUrl}}/users`

### Creating a Collection
1. In the sidebar, click the **+** button next to "Collections"
2. Name your collection (e.g., "User API")
3. Choose a color for easy identification
4. Save requests to this collection for organization

### Setting Up Authentication
1. Switch to the **Auth** tab in the request editor
2. Select your authentication type:
   - **Bearer Token**: Paste your JWT token
   - **Basic Auth**: Enter username and password
   - **API Key**: Specify key name and value
3. Authentication is automatically applied to the request

### Working with Request Bodies
1. Switch to the **Body** tab
2. Enter your request body (JSON, XML, etc.)
3. Click "Format JSON" to beautify JSON content
4. The body is automatically sent with POST, PUT, and PATCH requests

## 🏗️ Architecture

### Project Structure
```
HttpClient/
├── Models.swift              # Data models (Request, Response, Collection, etc.)
├── NetworkService.swift      # HTTP networking layer
├── PersistenceService.swift  # Data persistence (UserDefaults)
├── RequestViewModel.swift    # Main view model
├── ContentView.swift         # Main app view
├── SidebarView.swift         # Collections and history sidebar
├── RequestEditorView.swift   # Request configuration tabs
├── ResponseView.swift        # Response display with syntax highlighting
└── HttpClientApp.swift       # App entry point
```

### Key Components

#### NetworkService
Handles all HTTP requests with comprehensive error handling:
- URL validation
- Request timeout management
- Authentication application
- Error mapping and recovery suggestions

#### PersistenceService
Manages data persistence using UserDefaults:
- Request history (up to 100 items)
- Saved requests and collections
- Environment variables
- Variable substitution

#### RequestViewModel
Central view model coordinating:
- Request state management
- Response handling
- UI state (loading, errors, toasts)
- User actions (send, save, duplicate)

## 🎨 UI Components

### Sidebar
- **Collections Tab**: Browse organized requests by collection
- **History Tab**: View recent requests with status indicators
- Expandable/collapsible sections
- Quick request loading

### Request Editor
- **Params Tab**: Query parameter management
- **Auth Tab**: Authentication configuration
- **Headers Tab**: Custom header management
- **Body Tab**: Request body editor with formatting

### Response Viewer
- **Body Tab**: Syntax-highlighted, formatted response
- **Headers Tab**: Response headers display
- **Raw Tab**: Unformatted response data
- Status code, response time, and size metrics

## 🔧 Advanced Features

### Custom Headers
Add any custom headers your API requires:
1. Go to the **Headers** tab
2. Click **Add Header**
3. Enter key-value pairs
4. Toggle headers on/off without deleting

### Query Parameters
Build complex URLs with query parameters:
1. Go to the **Params** tab
2. Add key-value pairs
3. Parameters are automatically URL-encoded
4. Toggle parameters to test different combinations

### Response Analysis
- **Syntax Highlighting**: JSON responses are color-coded
- **Pretty Print**: Automatic JSON formatting
- **Copy Response**: One-click copy to clipboard
- **Response Metrics**: Time, size, and status at a glance

## 🐛 Error Handling

The app provides detailed error messages for common issues:

- **Invalid URL**: Checks URL format before sending
- **Timeout**: Configurable 30-second timeout with clear messaging
- **SSL Errors**: Certificate validation failures
- **Connection Failed**: Network connectivity issues
- **401 Unauthorized**: Authentication failures
- **5xx Server Errors**: Backend issues

Each error includes:
- Clear description of the problem
- Recovery suggestions
- Option to retry the request

## 💡 Tips & Tricks

1. **Quick Testing**: Use the default example URL to test the app immediately
2. **JSON Validation**: The app will warn you if your JSON body is malformed
3. **Variable Nesting**: You can use variables in variable values for complex setups
4. **History Search**: Recent requests are saved automatically - no need to save everything
5. **Color Coding**: Use collection colors to visually organize your API projects
6. **Keyboard First**: Learn the shortcuts for a faster workflow

## 🚀 Future Enhancements

Potential features for future versions:
- Import/Export collections (Postman format)
- GraphQL support
- WebSocket testing
- Request chaining and scripting
- Response assertions and testing
- File upload support
- Cookie management
- Proxy configuration
- Request/Response logging
- Team collaboration features

## 📄 License

This project is available for personal and commercial use.

## 🤝 Contributing

Contributions are welcome! Feel free to:
- Report bugs
- Suggest new features
- Submit pull requests
- Improve documentation

## 📞 Support

For issues, questions, or feature requests, please open an issue on the project repository.

---

**Built with ❤️ using SwiftUI**
