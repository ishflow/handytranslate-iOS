import SwiftUI
import Shared

@main
struct HandyTranslateiOSApp: App {
    @StateObject private var settings = AppSettings()

    var body: some Scene {
        WindowGroup {
            ContentView(settings: settings)
        }
    }
}
