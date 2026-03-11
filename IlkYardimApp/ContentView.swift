import SwiftUI

struct ContentView: View {
    init() {
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(red: 0.04, green: 0.04, blue: 0.1, alpha: 1)
        appearance.stackedLayoutAppearance.normal.iconColor = .gray
        appearance.stackedLayoutAppearance.normal.titleTextAttributes = [.foregroundColor: UIColor.gray]
        appearance.stackedLayoutAppearance.selected.iconColor = .white
        appearance.stackedLayoutAppearance.selected.titleTextAttributes = [.foregroundColor: UIColor.white]
        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }

    var body: some View {
        TabView {
            SummaryView()
                .tabItem {
                    Label("Konular", systemImage: "book.fill")
                }
            FlashcardView()
                .tabItem {
                    Label("Kartlar", systemImage: "rectangle.on.rectangle.angled")
                }
            QuizView()
                .tabItem {
                    Label("Sınav", systemImage: "questionmark.circle.fill")
                }
        }
        .tint(.white)
    }
}
