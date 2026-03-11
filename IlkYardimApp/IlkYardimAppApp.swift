import SwiftUI

@main
struct IlkYardimAppApp: App {
    @StateObject private var dataManager = DataManager()
    @AppStorage("hasSeenDisclaimer") private var hasSeenDisclaimer = false

    var body: some Scene {
        WindowGroup {
            if hasSeenDisclaimer {
                ContentView()
                    .environmentObject(dataManager)
            } else {
                DisclaimerView(hasSeenDisclaimer: $hasSeenDisclaimer)
            }
        }
    }
}
