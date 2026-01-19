import SwiftUI

@main
struct HttpClientApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .windowStyle(.hiddenTitleBar)
        .commands {
            CommandGroup(replacing: .newItem) {}
            
            CommandMenu("Request") {
                Button("Send Request") {
                    // Will be handled by keyboard shortcut in ContentView
                }
                .keyboardShortcut(.return, modifiers: .command)
                
                Divider()
                
                Button("Save Request") {
                    // Handled by ContentView
                }
                .keyboardShortcut("s", modifiers: .command)
                
                Button("Duplicate Request") {
                    // Handled by ContentView
                }
                .keyboardShortcut("d", modifiers: .command)
            }
            
            CommandMenu("Edit") {
                Button("Format JSON") {
                    // Handled by ContentView
                }
                .keyboardShortcut("f", modifiers: [.command, .shift])
            }
        }
    }
}
