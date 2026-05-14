import SwiftUI

@main
struct OmniApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

struct ContentView: View {
    var body: some View {
        Text("Hello, Omni!")
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
