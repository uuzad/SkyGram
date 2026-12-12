import SwiftUI

@main
struct AppleTokApp: App {
    @StateObject private var auth = AuthManager()

    var body: some Scene {
        WindowGroup {
            Group {
                if auth.isAuthenticated {
                    ContentView()
                } else {
                    AuthView()
                }
            }
            .environmentObject(auth)
            .task {
                await auth.restoreSession()
            }
        }
    }
}
